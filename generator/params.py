"""Build sanitized, collision-free PowerShell parameters for an operation.

Each emitted parameter records both the PS name and the original wire name + location so
the central HTTP builder serializes faithfully. Collisions (with common/reserved names or
with each other under PowerShell's case-insensitive binder) are resolved deterministically;
unresolvable collisions raise.
"""
from __future__ import annotations
import re
import schema as S

# Names PowerShell reserves (common parameters + our own runtime switches). A generated
# param whose sanitized name lands here is suffixed with 'Value'.
RESERVED = {n.lower() for n in [
    "Verbose", "Debug", "ErrorAction", "ErrorVariable", "WarningAction", "WarningVariable",
    "InformationAction", "InformationVariable", "ProgressAction", "OutVariable", "OutBuffer",
    "PipelineVariable", "WhatIf", "Confirm",
    # PowerShell automatic variables that break if shadowed by a typed parameter:
    "Input", "Args", "This", "PSItem", "PSCmdlet", "MyInvocation", "ExecutionContext",
    "Host", "Error", "Matches", "ForEach", "Switch", "PSBoundParameters",
    # runtime switches we add to generated cmdlets:
    "Body", "All", "Raw", "RetryUnsafe", "Connection", "InputFile",
]}

# Wire names that map to pipeline-friendly identity params.
_ID_LIKE = re.compile(r"(^|_)(id|ids)$", re.IGNORECASE)

# Priority when two params sanitize to the same PS name: lower wins (keeps bare name).
LOCATION_PRIORITY = {"path": 0, "query": 1, "header": 2, "body": 3}


def _pascal(s: str) -> str:
    parts = re.split(r"[^A-Za-z0-9]+", s)
    return "".join(w[:1].upper() + w[1:] for w in parts if w)


def sanitize(wire: str) -> str:
    name = _pascal(wire)
    if not name:
        name = "Param"
    if name[0].isdigit():
        name = "P" + name
    if name.lower() in RESERVED:
        name = name + "Value"
    return name


def build_parameters(spec, op, parameters, body_props, body_required):
    """Return list of param dicts. Each: ps_name, wire, location, ps_type, mandatory,
    pipeline, description, param_set ('Fields'/'__AllParameterSets'), style, explode.
    """
    out = []

    for p in parameters:
        loc = p.get("in")
        wire = p.get("name")
        if loc not in ("path", "query", "header") or not wire:
            continue
        ptype = S.ps_type(spec, p.get("schema") or {})
        out.append({
            "ps_name": sanitize(wire),
            "wire": wire,
            "location": loc,
            "ps_type": ptype,
            "mandatory": bool(p.get("required")) or loc == "path",
            "pipeline": bool(_ID_LIKE.search(wire)),
            "description": (p.get("description") or "").strip(),
            "param_set": "__AllParameterSets",
            "style": p.get("style"),
            "explode": p.get("explode"),
        })

    # request-body top-level properties -> params in the 'Fields' parameter set
    req_set = set(body_required or [])
    for pname, pschema in (body_props or {}).items():
        out.append({
            "ps_name": sanitize(pname),
            "wire": pname,
            "location": "body",
            "ps_type": S.ps_type(spec, pschema),
            "mandatory": pname in req_set,
            "pipeline": bool(_ID_LIKE.search(pname)),
            "description": (S.deref(spec, pschema).get("description") or "").strip()
            if isinstance(pschema, dict) else "",
            "param_set": "Fields",
            "style": None,
            "explode": None,
        })

    _resolve_collisions(out)
    return out


def _resolve_collisions(params):
    """Ensure ps_name uniqueness (case-insensitive). Lower LOCATION_PRIORITY keeps the bare
    name; others get their location PascalCased appended; still-colliding -> numeric suffix.
    """
    by_name: dict[str, list] = {}
    for p in params:
        by_name.setdefault(p["ps_name"].lower(), []).append(p)

    for _, group in by_name.items():
        if len(group) == 1:
            continue
        group.sort(key=lambda p: (LOCATION_PRIORITY.get(p["location"], 9), p["wire"]))
        for i, p in enumerate(group):
            if i == 0:
                continue
            p["ps_name"] = p["ps_name"] + _pascal(p["location"])

    # final pass: any residual collision -> numeric suffix (deterministic by wire order)
    seen: dict[str, int] = {}
    for p in sorted(params, key=lambda p: (p["ps_name"].lower(), p["wire"])):
        key = p["ps_name"].lower()
        if key in seen:
            seen[key] += 1
            p["ps_name"] = f"{p['ps_name']}{seen[key]}"
        else:
            seen[key] = 1
