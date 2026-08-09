"""Map Speakeasy (group, method) + HTTP verb to a unique approved PowerShell Verb-Noun.

Uniqueness of function names AND aliases is a hard invariant: build_names() raises on any
collision it cannot deterministically resolve.
"""
from __future__ import annotations
import re

# Speakeasy method name -> approved PowerShell verb. HTTP verb is a fallback signal.
METHOD_VERB = {
    "create": "New",
    "add": "Add",
    "delete": "Remove",
    "remove": "Remove",
    "update": "Set",
    "edit": "Set",
    "patch": "Set",
    "upsert": "Set",
    "get": "Get",
    "retrieve": "Get",
    "list": "Get",
    "search": "Search",
    "query": "Search",
    "autocomplete": "Find",
    "recommendations": "Find",
    "upload": "Send",
    "index": "Add",
    "bulkindex": "Add",
    "process": "Submit",
    "report": "Submit",
    "feedback": "Submit",
    "run": "Invoke",
    "execute": "Invoke",
    "cancel": "Stop",
    "stop": "Stop",
    "rotate": "Update",
    "check": "Test",
    "verify": "Test",
    "count": "Measure",
    "summarize": "Get",
}

HTTP_VERB = {"get": "Get", "post": "New", "put": "Set", "patch": "Set", "delete": "Remove"}

# Mutating PS verbs -> these cmdlets get SupportsShouldProcess.
MUTATING_VERBS = {"New", "Set", "Remove", "Add", "Send", "Submit", "Invoke", "Stop", "Update"}

# Priority order for which member of a name collision keeps the bare noun.
COLLISION_PRIORITY = ["get", "retrieve", "query", "search", "list", "create", "new",
                      "update", "edit", "delete"]

_IRREGULAR = {
    "people": "Person", "entities": "Entity", "schemas": "Schema",
    "permissions": "Permission", "datasources": "Datasource",
    "verifications": "Verification",
}


def _pascal(s: str) -> str:
    parts = re.split(r"[^A-Za-z0-9]+", s)
    return "".join(w[:1].upper() + w[1:] for w in parts if w)


def singular_noun(group_segment: str) -> str:
    g = group_segment.lower()
    if g in _IRREGULAR:
        return _IRREGULAR[g]
    p = _pascal(group_segment)
    if p.endswith("ies"):
        return p[:-3] + "y"
    if p.endswith("ses") or p.endswith("xes") or p.endswith("ches") or p.endswith("shes"):
        return p[:-2]
    if p.endswith("s") and not p.endswith("ss"):
        return p[:-1]
    return p


def camel_split(s: str) -> list[str]:
    """Split a camelCase / snake / kebab identifier into word tokens."""
    s = re.sub(r"[^A-Za-z0-9]+", " ", s)
    s = re.sub(r"(?<=[a-z0-9])(?=[A-Z])", " ", s)
    return [w for w in s.split() if w]


def singularize(word: str) -> str:
    p = _pascal(word)
    if p.endswith("ies"):
        return p[:-3] + "y"
    if p.endswith(("ses", "xes", "ches", "shes")):
        return p[:-2]
    if p.endswith("s") and not p.endswith("ss"):
        return p[:-1]
    return p


def verb_for(method: str, http_method: str) -> str:
    """Verb from the leading word of a (possibly compound) Speakeasy method name."""
    words = camel_split(method)
    first = words[0].lower() if words else http_method.lower()
    return METHOD_VERB.get(first, HTTP_VERB.get(http_method.lower(), "Invoke"))


def _collision_suffix(method: str, base_noun: str) -> str:
    """Descriptive suffix for a name collision: the method's remainder words, dropping a
    leading word that just repeats the base noun (e.g. getChatFiles vs Chat -> 'Files')."""
    words = camel_split(method)
    remainder = words[1:] if len(words) > 1 else words
    if remainder and base_noun.lower().endswith(remainder[0].lower()):
        remainder = remainder[1:] or words[1:]
    return _pascal("".join(remainder)) or _pascal(method)


def build_names(ops: list[dict]) -> None:
    """Assign op['function'] and op['alias'] in place, guaranteeing global uniqueness.

    Each op dict must contain: group (e.g. 'client.search'), method (e.g. 'query'),
    http_method, operationId.
    """
    # 1. candidate (verb, base_noun) per op
    for op in ops:
        seg = op["group"].split(".")[-1]
        op["_verb"] = verb_for(op["method"], op["http_method"])
        op["_noun"] = "Glean" + singular_noun(seg)

    # 2. detect collisions on (verb, noun) and disambiguate deterministically
    buckets: dict[tuple, list] = {}
    for op in ops:
        buckets.setdefault((op["_verb"], op["_noun"]), []).append(op)

    for (verb, noun), members in buckets.items():
        if len(members) == 1:
            members[0]["function"] = f"{verb}-{noun}"
            continue

        def rank(o):
            m = o["method"].lower()
            pr = COLLISION_PRIORITY.index(m) if m in COLLISION_PRIORITY else len(COLLISION_PRIORITY)
            return (pr, o["operationId"])

        ordered = sorted(members, key=rank)
        primary = ordered[0]
        primary["function"] = f"{verb}-{noun}"
        used = {primary["function"].lower()}
        for o in ordered[1:]:
            suffix = _collision_suffix(o["method"], noun.replace("Glean", "", 1))
            cand = f"{verb}-{noun}{suffix}"
            n = 1
            while cand.lower() in used:
                n += 1
                cand = f"{verb}-{noun}{suffix}{n}"
            used.add(cand.lower())
            o["function"] = cand

    # 3. aliases mirror the fully-qualified Speakeasy name: Glean.<group>.<method>
    for op in ops:
        op["alias"] = f"Glean.{op['group']}.{op['method']}"
        op["should_process"] = op["_verb"] in MUTATING_VERBS

    # 4. hard uniqueness invariants
    _assert_unique([o["function"] for o in ops], "function name")
    _assert_unique([o["alias"] for o in ops], "alias")


def _assert_unique(names: list[str], label: str) -> None:
    seen = {}
    for n in names:
        key = n.lower()
        if key in seen:
            raise ValueError(f"duplicate {label}: {n!r} collides with {seen[key]!r}")
        seen[key] = n
