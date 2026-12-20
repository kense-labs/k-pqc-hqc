namespace pqc_hqc_core;

import std;

// Operations in F_2[X]/(X^56 - 1) packed into lower 56 bits of u64
let MASK56: u64 = 0x00FFFFFFFFFFFFFF;

fn popcount64(v: u64) -> i64 {
    var x = v;
    var c: i64 = 0;
    while x != 0 {
        x &= x - 1;
        c += 1;
    }
    return c;
}

fn cyclic_mul56(a: u64, b: u64) -> u64 {
    var r: u64 = 0;
    let aa = a & MASK56;
    for i in 0..56 {
        if ((b >> i) & 1) != 0 {
            let shifted = ((aa << i) | (aa >> (56 - i))) & MASK56;
            r ^= shifted;
        }
    }
    return r & MASK56;
}

// 8-bit message encoded with 7x repetition code into 56 bits (corrects up to 3 bit errors per block)
fn encode_rep7(msg: u64) -> u64 {
    var cw: u64 = 0;
    for b in 0..8 {
        if ((msg >> b) & 1) != 0 {
            cw |= (0x7F as u64) << (b * 7);
        }
    }
    return cw & MASK56;
}

fn decode_rep7(cw: u64) -> u64 {
    var msg: u64 = 0;
    for b in 0..8 {
        let blk = (cw >> (b * 7)) & 0x7F;
        if popcount64(blk) >= 4 {
            msg |= (1 as u64) << b;
        }
    }
    return msg;
}

// Generate deterministic low-weight binary vector of exact weight w in [0, 56)
fn sample_sparse56(seed: u64, dom: u64, weight: i64) -> u64 {
    var v: u64 = 0;
    var st = (seed * 6364136223846793005) ^ (dom * 0x9e3779b97f4a7c15) ^ 0x243f6a8885a308d3;
    var placed: i64 = 0;
    for step in 0..256 {
        if placed >= weight { break; }
        st = st * 6364136223846793005 + 1442695040888963407;
        let bit = ((st >> 32) % 56) as i64;
        if ((v >> bit) & 1) == 0 {
            v |= (1 as u64) << bit;
            placed += 1;
        }
    }
    return v & MASK56;
}

fn hash_ss(tag: u64, msg: u64, u: u64, v: u64) -> u64 {
    var h: u64 = 0xcbf29ce484222325 ^ tag;
    h = (h ^ msg) * 0x100000001b3;
    h = (h ^ u) * 0x100000001b3;
    h = (h ^ v) * 0x100000001b3;
    h ^= h >> 33;
    h *= 0xff51afd7ed558ccd;
    h ^= h >> 33;
    return h;
}
