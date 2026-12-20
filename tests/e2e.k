import std;
import json_jq from "..";

fn main() {
    let doc = "{\"svc\":{\"port\":9090,\"name\":\"edge\"}}";
    var res = json_jq::FilterResult { .. };
    assert(json_jq::filter_values(doc, ".svc.port", res) == 0 && res.found && res.value[..] == "9090");
    assert(json_jq::filter_values(doc, ".svc.name", res) == 0 && res.value[..] == "\"edge\"");

    let rc_miss = json_jq::filter_values(doc, ".svc.missing", res);
    assert(rc_miss == 2 && json_jq::jq_diagnostic(rc_miss) == "field_not_found" && !res.found);

    let rc_syn = json_jq::filter_values(doc, "svc.port", res);
    assert(rc_syn == 1 && json_jq::jq_diagnostic(rc_syn) == "invalid_filter");

    // Root identity, empty/malformed filters, oversized values, malformed JSON & diagnostics
    assert(json_jq::filter_values(doc, ".", res) == 0 && res.found && res.value[..] == doc);
    assert(json_jq::filter_values("", "", res) == 1);
    assert(json_jq::filter_values(doc, "..a", res) == 1);
    let long130 = "0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789";
    assert(json_jq::filter_values(long130, ".", res) == 3);
    assert(json_jq::filter_values("{\"a\":\"0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\"}", ".a", res) == 3);
    assert(json_jq::filter_values(" [1] ", ".a", res) == 2);
    assert(json_jq::filter_values("{}", ".a", res) == 2);
    assert(json_jq::filter_values("{1:2}", ".a", res) == 2);
    assert(json_jq::filter_values("{\"unterm", ".a", res) == 2);
    assert(json_jq::filter_values("{\"a\" 1}", ".a", res) == 2);
    assert(json_jq::filter_values("{\"a\":", ".a", res) == 2);
    assert(json_jq::jq_diagnostic(0) == "ok");
    assert(json_jq::jq_diagnostic(3) == "value_too_large");
    print("E2E OK");
}
