"""Per-operation pagination metadata.

Glean pagination is non-uniform: the cursor lives in the request/response BODY (not query),
the stop signal is sometimes a `hasMoreResults` boolean and sometimes just an empty cursor,
and the item-collection field differs per endpoint (search responses carry several arrays).

An operation only gets the `-All` switch when BOTH the request and the 200-response body
carry a `cursor` field. The item-collection field is taken from a reviewed allowlist; for
ambiguous responses it is left null and `-All` yields the full page objects instead of a
single flattened collection.
"""
from __future__ import annotations
import schema as S

# operationId -> response array field that holds the page items (reviewed by hand).
ITEM_FIELD = {
    "listchats": "chatResults",
    "listentities": "results",
    "getdocumentsbyfacets": "documents",
    "search": "results",
    "adminsearch": "results",
}


def _props(spec, schema_node):
    node = S.merge_all_of(spec, schema_node or {})
    return (node.get("properties", {}) or {}) if isinstance(node, dict) else {}


def pagination_meta(spec, op):
    """Return pagination dict or None.

    {request_cursor, response_cursor, more_field, item_field}
    """
    media, bschema, is_obj, _ = S.body_schema(spec, op)
    req_props = _props(spec, bschema) if is_obj else {}
    if "cursor" not in req_props:
        return None

    resp = (op.get("responses", {}) or {}).get("200", {})
    rc = (resp.get("content", {}) or {})
    if "application/json" not in rc:
        return None
    resp_props = _props(spec, rc["application/json"].get("schema", {}))
    if "cursor" not in resp_props:
        return None

    more_field = "hasMoreResults" if "hasMoreResults" in resp_props else None
    return {
        "request_cursor": "cursor",
        "response_cursor": "cursor",
        "more_field": more_field,
        "item_field": ITEM_FIELD.get(op.get("operationId")),
    }
