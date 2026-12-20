namespace json_jq;

import std;
import .internal.json_jq_core;

struct FilterResult {
    value: u8[..127] = "",
    found: bool      = false,
}

fn jq_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_filter";
    }
    if rc == 2 {
        return "field_not_found";
    }
    return "value_too_large";
}

fn filter_values(doc: const u8[:], filter: const u8[:], out: FilterResult&) -> i64 {
    out = FilterResult { .. };
    if filter.len == 0 {
        return 1;
    }
    let has_dot = filter[0] == 46;
    if !has_dot {
        return 1;
    }
    if filter == "." {
        if doc.len > 127 {
            return 3;
        }
        out = FilterResult { value: doc, found: true };
        return 0;
    }
    var cur = doc;
    let rest = if has_dot { filter[1..] } else { filter };
    if rest.len == 0 {
        return 1;
    }
    for seg in split(rest, '.') {
        if seg.len == 0 {
            return 1;
        }
        let vs, ve, ok = json_jq_core::select_field(cur, seg);
        if !ok {
            return 2;
        }
        cur = cur[vs..ve];
    }
    if cur.len > 127 {
        return 3;
    }
    out = FilterResult { value: cur, found: true };
    return 0;
}
