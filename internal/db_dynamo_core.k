namespace db_dynamo_core;

import std;

// Returns half-RCU units (1 RCU = 2 half-units) so exact integer math holds
inline fn calc_half_rcu(size_kb: i64, strong: bool) -> i64 {
    let blocks = (size_kb + 3) / 4;
    let b = if blocks < 1 { 1 } else { blocks };
    return if strong { b * 2 } else { b };
}
