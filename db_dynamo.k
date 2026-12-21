namespace db_dynamo;

import std;
import .internal.db_dynamo_core;

struct DynamoTable {
    rcu_budget: i64      = 10, // stored in half-RCU units
    present:    bool[16] = [false; 16],
    size_kb:    i64[16]  = [0; 16],
    vals:       i64[16]  = [0; 16],
}

struct ItemReply {
    ok:                bool = false,
    rc:                i64  = 0,
    req_id:            i64  = 0,
    found:             bool = false,
    value:             i64  = 0,
    consumed_half_rcu: i64  = 0,
}

inline fn dynamo_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request or partition key"; }
    return "ProvisionedThroughputExceededException";
}

inline fn put_item(tbl: DynamoTable&, pk: i64, size_kb: i64, val: i64) -> bool {
    if pk < 0 || pk >= 16 || size_kb <= 0 || size_kb > 400 { return false; }
    tbl.present[pk] = true;
    tbl.size_kb[pk] = size_kb;
    tbl.vals[pk] = val;
    return true;
}

inline fn get_item(tbl: DynamoTable&, req_id: i64, pk: i64, strong: bool) -> ItemReply {
    if req_id <= 0 || pk < 0 || pk >= 16 {
        return ItemReply { ok: false, rc: 1, req_id: req_id, .. };
    }
    let sz = if tbl.present[pk] { tbl.size_kb[pk] } else { 1 };
    let cost = db_dynamo_core::calc_half_rcu(sz, strong);
    if tbl.rcu_budget < cost {
        return ItemReply { ok: false, rc: 2, req_id: req_id, .. };
    }
    tbl.rcu_budget -= cost;
    return ItemReply {
        ok:                true,
        rc:                0,
        req_id:            req_id,
        found:             tbl.present[pk],
        value:             if tbl.present[pk] { tbl.vals[pk] } else { 0 },
        consumed_half_rcu: cost,
    };
}
