import std;
import db_dynamo from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for budget in 0..5 {
        for strong_i in 0..2 {
            for sz_i in 0..3 {
                var t = db_dynamo::DynamoTable { rcu_budget: budget, .. };
                let sz = if sz_i == 0 { 1 } else if sz_i == 1 { 4 } else { 5 };
                db_dynamo::put_item(t, 1, sz, 77);
                let blocks = if sz <= 4 { 1 } else { 2 };
                let cost = if strong_i == 1 { blocks * 2 } else { blocks };
                let exp = budget >= cost;
                let r = db_dynamo::get_item(t, 9, 1, strong_i == 1);
                let post = if exp {
                    r.rc == 0 && r.found && r.value == 77 && r.consumed_half_rcu == cost && t.rcu_budget == (budget - cost)
                } else {
                    r.rc > 0 && r.req_id == 9 && t.rcu_budget == budget
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
