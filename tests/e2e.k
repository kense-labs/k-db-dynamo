import std;
import db_dynamo from "..";

fn main() {
    var t = db_dynamo::DynamoTable { rcu_budget: 6, .. };
    assert(db_dynamo::put_item(t, 1, 7, 42));
    let r1 = db_dynamo::get_item(t, 10, 1, true);
    assert(r1.ok && r1.found && r1.value == 42 && r1.consumed_half_rcu == 4 && t.rcu_budget == 2);

    let r2 = db_dynamo::get_item(t, 11, 1, false);
    assert(r2.ok && r2.consumed_half_rcu == 2 && t.rcu_budget == 0);

    let th = db_dynamo::get_item(t, 12, 1, false);
    assert(!th.ok && th.rc == 2 && th.req_id == 12);
    assert(db_dynamo::dynamo_diagnostic(th.rc) == "ProvisionedThroughputExceededException");
    // edge coverage
    let inv = db_dynamo::get_item(t, 0, 1, false);
    assert(!inv.ok && inv.rc == 1 && db_dynamo::dynamo_diagnostic(inv.rc) == "invalid request or partition key");
    print("E2E OK");
}
