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
    print("E2E OK");
}
