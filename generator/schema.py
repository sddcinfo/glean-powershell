"""Spec loading, $ref resolution, schema composition, and OpenAPI->PowerShell type mapping."""
from __future__ import annotations
import os
import yaml

HTTP_METHODS = ("get", "post", "put", "patch", "delete")

# Each published spec and the server sub-path its operations live under.
SPECS = {
    "client": {"file": "client_rest.yaml", "base": "/rest/api/v1"},
    "indexing": {"file": "indexing.yaml", "base": "/api/index/v1"},
}


def specs_dir() -> str:
    return os.path.join(os.path.dirname(os.path.abspath(__file__)), "specs")


def load_yaml(path: str) -> dict:
    with open(path, "r", encoding="utf-8") as fh:
        return yaml.safe_load(fh)


def load_spec(api: str) -> dict:
    return load_yaml(os.path.join(specs_dir(), SPECS[api]["file"]))


def resolve_ref(spec: dict, ref: str) -> dict:
    """Resolve a local '#/...' JSON pointer against the spec document."""
    assert ref.startswith("#/"), f"non-local $ref unsupported: {ref}"
    node = spec
    for part in ref[2:].split("/"):
        part = part.replace("~1", "/").replace("~0", "~")
        node = node[part]
    return node


def deref(spec: dict, node: dict, _seen=None):
    """Return node with a top-level $ref resolved (one hop, cycle-guarded)."""
    _seen = _seen or set()
    while isinstance(node, dict) and "$ref" in node:
        ref = node["$ref"]
        if ref in _seen:
            return {"type": "object", "x-cyclic": True}
        _seen.add(ref)
        node = resolve_ref(spec, ref)
    return node


def merge_all_of(spec: dict, schema: dict, _seen=None):
    """Flatten allOf into a single object schema (properties + required unioned).

    oneOf/anyOf are left intact on the returned schema (recorded as opaque by callers).
    """
    _seen = _seen or set()
    schema = deref(spec, schema, _seen)
    if not isinstance(schema, dict):
        return {"type": "object"}
    if "allOf" not in schema:
        return schema
    merged = {k: v for k, v in schema.items() if k != "allOf"}
    props = dict(merged.get("properties", {}))
    required = list(merged.get("required", []))
    for part in schema["allOf"]:
        part = merge_all_of(spec, part, _seen)
        props.update(part.get("properties", {}))
        for r in part.get("required", []):
            if r not in required:
                required.append(r)
        if merged.get("type") is None and part.get("type"):
            merged["type"] = part["type"]
    if props:
        merged["properties"] = props
    if required:
        merged["required"] = required
    merged.setdefault("type", "object")
    return merged


def ps_type(spec: dict, schema: dict) -> str:
    """Map an OpenAPI schema to a PowerShell type literal string."""
    schema = deref(spec, schema or {})
    if not isinstance(schema, dict):
        return "[object]"
    if any(k in schema for k in ("oneOf", "anyOf")):
        return "[object]"
    t = schema.get("type")
    fmt = schema.get("format")
    if t == "array":
        item = ps_type(spec, schema.get("items", {}))
        # [string[]], [int[]] -> strip the leading '[' / trailing ']' to build array form
        inner = item[1:-1]
        return f"[{inner}[]]"
    if t == "object" or t is None and "properties" in schema:
        return "[hashtable]"
    if t == "integer":
        return "[long]" if fmt in ("int64",) else "[int]"
    if t == "number":
        return "[double]"
    if t == "boolean":
        return "[bool]"
    if t == "string":
        return "[string]"
    return "[object]"


def body_schema(spec: dict, op: dict):
    """Return (media_type, resolved_schema, is_object, required_flag) for an op's requestBody.

    Prefers application/json; falls back to first content type. is_object is False for
    multipart/octet-stream or non-object json bodies (handled via -Body / -InFile).
    """
    rb = op.get("requestBody") or {}
    content = rb.get("content") or {}
    required = bool(rb.get("required"))
    if not content:
        return (None, None, False, required)
    media = "application/json" if "application/json" in content else next(iter(content))
    schema = content[media].get("schema") or {}
    resolved = merge_all_of(spec, schema)
    is_object = (
        media == "application/json"
        and isinstance(resolved, dict)
        and (resolved.get("type") == "object" or "properties" in resolved)
        and not any(k in resolved for k in ("oneOf", "anyOf"))
    )
    return (media, resolved, is_object, required)


def resolve_parameters(spec: dict, op: dict, path_item: dict):
    """Return a flat list of resolved parameter dicts (op-level + path-item-level)."""
    out = []
    # OpenAPI 3.0: an operation-level parameter overrides a path-item-level parameter with the
    # same (name, in). Operation params come first so the first-wins dedup keeps the override.
    raw = (op.get("parameters") or []) + (path_item.get("parameters") or [])
    seen = set()
    for p in raw:
        p = deref(spec, p)
        key = (p.get("name"), p.get("in"))
        if key in seen:
            continue
        seen.add(key)
        out.append(p)
    return out
