namespace json_jq_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (_k_at(s[..], p) == 32 || _k_at(s[..], p) == 9 || _k_at(s[..], p) == 10 || _k_at(s[..], p) == 13) {
        p += 1;
    }
}

inline fn read_str(s: const u8[:], p: i64&) -> i64, i64, bool {
    if p >= s.len || _k_at(s[..], p) != 34 {
        return 0, 0, false;
    }
    p += 1;
    let st = p;
    while p < s.len && _k_at(s[..], p) != 34 {
        p += 1;
    }
    if p >= s.len {
        return 0, 0, false;
    }
    let en = p;
    p += 1;
    return st, en, true;
}

inline fn skip_value(s: const u8[:], p: i64&) -> i64, i64, bool {
    skip_ws(s, p);
    if p >= s.len {
        return 0, 0, false;
    }
    let st = p;
    if _k_at(s[..], p) == 34 {
        let _, _, ok = read_str(s, p);
        return st, p, ok;
    }
    if _k_at(s[..], p) == 123 || _k_at(s[..], p) == 91 {
        let open = _k_at(s[..], p);
        let close = if open == 123 { 125 } else { 93 };
        var d: i64 = 1;
        p += 1;
        while p < s.len && d > 0 {
            if _k_at(s[..], p) == open {
                d += 1;
            } else if _k_at(s[..], p) == close {
                d -= 1;
            }
            p += 1;
        }
        return st, p, d == 0;
    }
    while p < s.len && _k_at(s[..], p) != 44 && _k_at(s[..], p) != 125 && _k_at(s[..], p) != 93 && _k_at(s[..], p) != 32 && _k_at(s[..], p) != 10 {
        p += 1;
    }
    return st, p, p > st;
}

inline fn select_field(doc: const u8[:], key: const u8[:]) -> i64, i64, bool {
    var p: i64 = 0;
    skip_ws(doc, p);
    if p >= doc.len || _k_at(doc[..], p) != 123 {
        return 0, 0, false;
    }
    p += 1;
    while p < doc.len {
        skip_ws(doc, p);
        if p < doc.len && _k_at(doc[..], p) == 125 {
            return 0, 0, false;
        }
        let ks, ke, ok_k = read_str(doc, p);
        if !ok_k {
            return 0, 0, false;
        }
        skip_ws(doc, p);
        if p >= doc.len || _k_at(doc[..], p) != 58 {
            return 0, 0, false;
        }
        p += 1;
        let vs, ve, ok_v = skip_value(doc, p);
        if !ok_v {
            return 0, 0, false;
        }
        if _k_sub(doc[..], ks, ke) == key {
            return vs, ve, true;
        }
        skip_ws(doc, p);
        if p < doc.len && _k_at(doc[..], p) == 44 {
            p += 1;
        } else {
            break;
        }
    }
    return 0, 0, false;
}
