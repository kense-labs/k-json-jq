import std;
import json_jq from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let doc = "{\"a\":{\"x\":10,\"y\":20},\"b\":30}";
    var idx: i64 = 0;
    for path_i in 6 {
        for dot_ok in 2 {
            for doc_ok in 2 {
                let raw_path = if path_i == 0 {
                    "a.x"
                } else if path_i == 1 {
                    "a.y"
                } else if path_i == 2 {
                    "b"
                } else if path_i == 3 {
                    "a.z"
                } else if path_i == 4 {
                    "c"
                } else {
                    "a..x"
                };
                var filt = str(if dot_ok == 1 { "." } else { "" });
                filt.append(raw_path);
                let src = if doc_ok == 1 { doc } else { "[]" };
                let expected = dot_ok == 1 && doc_ok == 1 && path_i <= 2;
                let want = if path_i == 0 { "10" } else if path_i == 1 { "20" } else { "30" };
                var res = json_jq::FilterResult { .. };
                let rc = json_jq::filter_values(src, filt[..], res);
                let actual = rc == 0;
                let post = if expected {
                    var iv: i64 = 0;
                    res.found && res.value[..] == want && json_jq::exists(src, filt[..]) && json_jq::filter_i64(src, filt[..], iv) == 0
                } else {
                    !res.found && rc != 0 && !json_jq::exists(src, filt[..])
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
