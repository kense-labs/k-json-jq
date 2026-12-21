namespace json_jq;

import std;
import .internal.json_jq_core;

struct FilterResult {
    value: u8[..127] = "",
    found: bool      = false,
}

inline fn jq_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_filter";
    }
    if rc == 2 {
        return "field_not_found";
    }
    if rc == 3 {
        return "value_too_large";
    }
    return "type_mismatch";
}

fn is_valid_filter(filter: const u8[:]) -> bool {
    let flen = filter.len;
    if flen == 0 || filter[0] != 46 {
        return false;
    }
    if flen == 1 {
        return true;
    }
    var pos: i64 = 1;
    while pos <= flen {
        var end = pos;
        while end < flen && filter[end] != 46 {
            end += 1;
        }
        if end == pos {
            return false;
        }
        if end >= flen {
            break;
        }
        pos = end + 1;
    }
    return true;
}

inline fn resolve_span(doc: const u8[:], filter: const u8[:]) -> const u8[:], i64 {
    let flen = filter.len;
    if flen == 0 || filter[0] != 46 {
        return "", 1;
    }
    if flen == 1 {
        return doc, 0;
    }
    var cur = doc;
    var pos: i64 = 1;
    while pos <= flen {
        var end = pos;
        while end < flen && filter[end] != 46 {
            end += 1;
        }
        if end == pos {
            return "", 1;
        }
        let seg = filter[pos..end];
        let vs, ve, ok = json_jq_core::select_field(cur, seg);
        if !ok {
            return "", 2;
        }
        cur = cur[vs..ve];
        if end >= flen {
            break;
        }
        pos = end + 1;
    }
    return cur, 0;
}

fn filter_values(doc: const u8[:], filter: const u8[:], out: FilterResult&) -> i64 {
    out.found = false;
    let cur, rc = resolve_span(doc, filter);
    if rc != 0 {
        return rc;
    }
    if cur.len > 127 {
        return 3;
    }
    out = FilterResult { value: cur, found: true };
    return 0;
}

inline fn exists(doc: const u8[:], filter: const u8[:]) -> bool {
    let _, rc = resolve_span(doc, filter);
    return rc == 0;
}

fn filter_i64(doc: const u8[:], filter: const u8[:], out: i64&) -> i64 {
    let cur, rc = resolve_span(doc, filter);
    if rc != 0 {
        return rc;
    }
    if cur.len == 0 {
        return 4;
    }
    var i: i64 = 0;
    var neg = false;
    if cur[0] == 45 {
        neg = true;
        i = 1;
    }
    if i >= cur.len {
        return 4;
    }
    let limit: u64 = if neg { 9223372036854775808 } else { 9223372036854775807 };
    var acc: u64 = 0;
    while i < cur.len {
        let c = cur[i];
        if c < 48 || c > 57 {
            return 4;
        }
        let d: u64 = c - 48;
        if acc > (limit - d) / 10 {
            return 4;
        }
        acc = acc * 10 + d;
        i += 1;
    }
    if neg {
        if acc == 9223372036854775808 { out = -9223372036854775807 - 1; } else { out = -(acc as i64); }
    } else {
        out = acc as i64;
    }
    return 0;
}

fn filter_or_default(doc: const u8[:], filter: const u8[:], fallback: const u8[:], out: u8[>..]&) -> bool {
    let cur, rc = resolve_span(doc, filter);
    if rc == 0 {
        out.append(cur);
        return true;
    }
    out.append(fallback);
    return false;
}
