#!/usr/bin/env python3
"""Generate the Glean PowerShell module from the vendored OpenAPI specs + Speakeasy overlays.

Outputs (all under ../Glean and ./):
  - Glean/Public/Client/*.ps1, Glean/Public/Indexing/*.ps1   (one cmdlet per operation)
  - Glean/Glean.psd1                                          (manifest: exports + aliases)
  - generator/contract.json                                  (machine-readable contract for tests)

Deterministic and offline. Re-run any time the vendored specs change.
"""
from __future__ import annotations
import glob
import json
import os
import re
import sys

import yaml
from jinja2 import Environment, FileSystemLoader

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import schema as S        # noqa: E402
import naming            # noqa: E402
import params as P       # noqa: E402
import pagination as PG   # noqa: E402

MODULE_DIR = os.path.normpath(os.path.join(HERE, "..", "Glean"))
PUBLIC = os.path.join(MODULE_DIR, "Public")
MODULE_VERSION = "1.0.0"
MODULE_GUID = "8f2a1c4e-9b30-4d67-bf12-7a5e6c0d3e91"  # stable across regenerations
IDEMPOTENT_HTTP = {"get", "put", "delete"}

_TARGET_RE = re.compile(r'\["paths"\]\["(?P<path>[^"]+)"\]\["(?P<method>[^"]+)"\]')


def ps_literal(value) -> str:
    """Render a Python str/bool/None as a PowerShell literal."""
    if value is None:
        return "$null"
    if value is True:
        return "$true"
    if value is False:
        return "$false"
    return "'" + str(value).replace("'", "''") + "'"


# Known base prefixes overlay target paths are written against, per api. Order longest-first
# so the most specific prefix is stripped.
BASE_PREFIXES = {
    "client": ["/rest/api/v1"],
    "indexing": ["/rest/api/index/v1", "/api/index/v1", "/rest/api/index"],
}


def _infer_api(full_path: str) -> str:
    return "indexing" if ("/api/index" in full_path or "/rest/api/index" in full_path) else "client"


def _strip_base(api: str, full_path: str) -> str:
    for base in BASE_PREFIXES.get(api, []):
        if full_path.startswith(base):
            return full_path[len(base):]
    return full_path


def build_overlay_entries() -> list[dict]:
    """Flat list of overlay naming entries across every overlay file.

    Overlay target paths carry inconsistent base prefixes (client overlays use
    /rest/api/v1, indexing custom-metadata uses /rest/api/index, others /api/index/v1), so
    matching is done by path SUFFIX scoped to the inferred api rather than exact equality.
    """
    out = []
    for f in glob.glob(os.path.join(S.specs_dir(), "overlays", "*.yaml")):
        doc = S.load_yaml(f) or {}
        for action in doc.get("actions", []) or []:
            target = action.get("target", "")
            m = _TARGET_RE.search(target)
            upd = action.get("update") or {}
            if not m or not isinstance(upd, dict):
                continue
            name = upd.get("x-speakeasy-name-override")
            group = upd.get("x-speakeasy-group")
            if name or group:
                full = m.group("path")
                api = _infer_api(full)
                out.append({
                    "api": api,
                    "full": full,
                    "stripped": _strip_base(api, full),
                    "method": m.group("method").lower(),
                    "name": name,
                    "group": group,
                })
    return out


def build_overlay_removals() -> set:
    """Set of (api, stripped_path, method) for operation-level `remove: true` overlay actions.

    The overlay author uses these to drop an endpoint from the generated SDK (for example a
    deprecated alias). Only operation targets (paths -> method) are honored here; component- and
    parameter-level JSONPath removals are out of scope for this name/group-driven generator.
    """
    removals = set()
    for f in glob.glob(os.path.join(S.specs_dir(), "overlays", "*.yaml")):
        doc = S.load_yaml(f) or {}
        for action in doc.get("actions", []) or []:
            if action.get("remove") is not True:
                continue
            m = _TARGET_RE.search(action.get("target", ""))
            if not m:
                continue
            full = m.group("path")
            api = _infer_api(full)
            removals.add((api, _strip_base(api, full), m.group("method").lower()))
    return removals


def match_overlay(entries: list[dict], api: str, op_path: str, method: str) -> dict:
    """Overlay whose api+method match and whose base-stripped path EXACTLY equals op_path."""
    for e in entries:
        if e["api"] == api and e["method"] == method and e["stripped"] == op_path:
            return e
    return {}


def _fallback_method(path: str, hm: str) -> str:
    """Derive a readable method name from the last non-templated path segment."""
    segs = [s for s in path.strip("/").split("/") if s and not s.startswith("{")]
    return segs[-1] if segs else hm


def collect_ops(overlay_entries: list[dict], removals: set = None) -> list[dict]:
    removals = removals or set()
    ops = []
    for api, meta in S.SPECS.items():
        spec = S.load_spec(api)
        for path, item in spec["paths"].items():
            for hm in S.HTTP_METHODS:
                if hm not in item:
                    continue
                if (api, path, hm) in removals:
                    continue  # overlay marked this operation `remove: true`
                op = item[hm]
                ov = match_overlay(overlay_entries, api, path, hm)
                tag = (op.get("tags") or ["Default"])[0]
                group = ov.get("group") or f"{api}.{re.sub(r'[^A-Za-z0-9]+', '', tag).lower()}"
                method = ov.get("name") or op.get("operationId") or _fallback_method(path, hm)
                operation_id = op.get("operationId") or f"{api}:{hm}:{path}"
                ops.append({
                    "api": api,
                    "spec": spec,
                    "path": path,
                    "http_method": hm,
                    "http_method_upper": hm.upper(),
                    "operationId": operation_id,
                    "group": group,
                    "method": method,
                    "op": op,
                    "path_item": item,
                    "summary": (op.get("summary") or "").strip(),
                    "description": (op.get("description") or "").strip(),
                })
    return ops


def render_op(env, op) -> dict:
    """Build the render context for one op, write its .ps1, and return its contract record."""
    spec = op["spec"]
    parameters = S.resolve_parameters(spec, op["op"], op["path_item"])
    media, bschema, is_obj, body_required = S.body_schema(spec, op["op"])
    body_props = bschema.get("properties", {}) if is_obj else {}
    body_required_fields = bschema.get("required", []) if is_obj else []

    ps_params = P.build_parameters(spec, op["op"], parameters, body_props, body_required_fields)

    multipart = bool(media) and ("multipart" in media or "octet-stream" in media)
    has_object_body = is_obj
    has_raw_body = bool(media) and not is_obj and not multipart

    pag = PG.pagination_meta(spec, op["op"])
    idempotent = op["http_method"] in IDEMPOTENT_HTTP

    # decorate params with rendering literals
    rparams = []
    for p in ps_params:
        help_txt = (p["description"] or p["wire"]).splitlines()[0][:160]
        rparams.append({
            **p,
            "required": p["mandatory"],
            "help": help_txt,
            "help_literal": ps_literal(help_txt),
            "style_literal": ps_literal(p.get("style")),
            "explode_literal": ps_literal(p.get("explode")),
        })

    # synthesize a runnable example
    mand = [p["ps_name"] for p in rparams if p["mandatory"]]
    ex_args = " ".join(f"-{n} <{n}>" for n in mand[:2])
    example = f"{op['function']} {ex_args}".strip()

    ctx = {
        "function": op["function"],
        "api": op["api"],
        "method": op["method"],
        "path": op["path"],
        "http_method_upper": op["http_method_upper"],
        "synopsis": op["summary"] or op["function"],
        "description": op["description"],
        "params": rparams,
        "has_object_body": has_object_body,
        "has_raw_body": has_raw_body,
        "body_required": body_required,
        "multipart": multipart,
        "idempotent": idempotent,
        "should_process": op["should_process"],
        "example": example,
        "paginate": None,
    }
    if pag:
        ctx["paginate"] = {
            **pag,
            "more_literal": ps_literal(pag["more_field"]),
            "item_literal": ps_literal(pag["item_field"]),
        }

    text = env.get_template("cmdlet.ps1.j2").render(**ctx)
    sub = "Client" if op["api"] == "client" else "Indexing"
    out_path = os.path.join(PUBLIC, sub, f"{op['function']}.ps1")
    with open(out_path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(text)

    # contract record (consumed by Contract.Tests.ps1)
    return {
        "operationId": op["operationId"],
        "api": op["api"],
        "function": op["function"],
        "alias": op["alias"],
        "httpMethod": op["http_method_upper"],
        "path": op["path"],
        "group": op["group"],
        "method": op["method"],
        "shouldProcess": op["should_process"],
        "idempotent": idempotent,
        "hasObjectBody": has_object_body,
        "hasRawBody": has_raw_body,
        "multipart": multipart,
        "mediaType": media,
        "bodyRequired": body_required,
        "paginate": ctx["paginate"] is not None,
        "pagination": pag,
        "parameters": [
            {
                "psName": p["ps_name"],
                "wire": p["wire"],
                "location": p["location"],
                "mandatory": p["mandatory"],
                "paramSet": p["param_set"],
                "psType": p["ps_type"],
                "style": p.get("style"),
                "explode": p.get("explode"),
            }
            for p in ps_params
        ],
    }


def clean_public():
    for sub in ("Client", "Indexing"):
        d = os.path.join(PUBLIC, sub)
        os.makedirs(d, exist_ok=True)
        for f in glob.glob(os.path.join(d, "*.ps1")):
            os.remove(f)


def main():
    # autoescape is intentionally off: this renders PowerShell source, not HTML, so HTML
    # escaping would corrupt the generated .ps1 output.
    env = Environment(  # noqa: S701
        loader=FileSystemLoader(os.path.join(HERE, "templates")),
        trim_blocks=True,
        lstrip_blocks=True,
        keep_trailing_newline=True,
    )
    overlay_entries = build_overlay_entries()
    removals = build_overlay_removals()
    ops = collect_ops(overlay_entries, removals)
    naming.build_names(ops)

    clean_public()
    contract = [render_op(env, op) for op in sorted(ops, key=lambda o: o["function"])]

    # hand-written cmdlets in Public/ that are not derived from the spec
    CORE_FUNCTIONS = [
        "Connect-Glean", "Disconnect-Glean", "Get-GleanConnection",
        "Test-GleanConnection", "Update-GleanAuth", "Invoke-GleanWebRequest",
        # friendly, provider-agnostic convenience cmdlets for common tasks
        "Invoke-GleanChat", "Search-Glean",
    ]
    functions = sorted([o["function"] for o in ops] + CORE_FUNCTIONS)
    aliases = sorted(o["alias"] for o in ops)

    manifest = env.get_template("manifest.psd1.j2").render(
        version=MODULE_VERSION, guid=MODULE_GUID, op_count=len(ops),
        functions=functions, aliases=aliases,
    )
    with open(os.path.join(MODULE_DIR, "Glean.psd1"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(manifest)

    # compact function->alias map the module loads at import time to register aliases
    with open(os.path.join(MODULE_DIR, "aliases.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(
            [{"function": o["function"], "alias": o["alias"]} for o in sorted(ops, key=lambda o: o["function"])],
            fh, indent=2,
        )

    with open(os.path.join(HERE, "contract.json"), "w", encoding="utf-8") as fh:
        json.dump({
            "version": MODULE_VERSION,
            "operationCount": len(ops),
            "operations": sorted(contract, key=lambda c: c["function"]),
        }, fh, indent=2, sort_keys=True)

    by_api = {}
    for o in ops:
        by_api[o["api"]] = by_api.get(o["api"], 0) + 1
    print(f"Generated {len(ops)} cmdlets: " + ", ".join(f"{k}={v}" for k, v in sorted(by_api.items())))
    print(f"  aliases: {len(aliases)}  manifest: Glean.psd1  contract: contract.json")


if __name__ == "__main__":
    main()
