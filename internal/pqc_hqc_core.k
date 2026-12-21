namespace pqc_hqc_core;

import std;

// Operations in F_2[X]/(X^56 - 1) packed into lower 56 bits of u64
let MASK56: u64 = 0x00FFFFFFFFFFFFFF;

let CTZ_LUT: u8[64] = [
    0, 1, 48, 2, 57, 49, 28, 3, 61, 58, 50, 42, 38, 29, 17, 4,
    62, 55, 59, 36, 53, 51, 43, 22, 45, 39, 33, 30, 24, 18, 12, 5,
    63, 47, 56, 27, 60, 41, 37, 16, 54, 35, 52, 21, 44, 32, 23, 11,
    46, 26, 40, 15, 34, 20, 31, 10, 25, 14, 19, 9, 13, 8, 7, 6,
];

// Branchless SWAR 64-bit popcount
inline fn popcount64(v: u64) -> i64 {
    var x = v - ((v >> 1) & 0x5555555555555555);
    x = (x & 0x3333333333333333) + ((x >> 2) & 0x3333333333333333);
    return ((((x + (x >> 4)) & 0x0f0f0f0f0f0f0f0f) * 0x0101010101010101) >> 56) as i64;
}

// Sparse CTZ cyclic multiply in F_2[X]/(X^56 - 1): O(popcount(b)) iterations (1 iter for weight-1 keys!)
inline fn cyclic_mul56(a: u64, b: u64) -> u64 {
    var r: u64 = 0;
    let aa = a & MASK56;
    var bb = b & MASK56;
    while bb != 0 {
        let lsb = bb & (0 - bb);
        let i = CTZ_LUT[(((lsb * 0x03f79d71b4cb0a89) >> 58) & 63) as i64] as i64;
        r ^= (aa << i) | (aa >> (56 - i));
        bb &= bb - 1;
    }
    return r & MASK56;
}

// Branchless 8-bit -> 56-bit 7x repetition encoder
inline fn encode_rep7(msg: u64) -> u64 {
    return ((msg & 1) * 0x7F)
        | (((msg >> 1) & 1) * (0x7F << 7))
        | (((msg >> 2) & 1) * (0x7F << 14))
        | (((msg >> 3) & 1) * (0x7F << 21))
        | (((msg >> 4) & 1) * (0x7F << 28))
        | (((msg >> 5) & 1) * (0x7F << 35))
        | (((msg >> 6) & 1) * (0x7F << 42))
        | (((msg >> 7) & 1) * (0x7F << 49));
}

// Branchless SWAR parallel 8 x 7-bit repetition majority decoder (0 loops, 0 branches)
inline fn decode_rep7(cw: u64) -> u64 {
    let m1: u64 = 0x0002040810204081;
    let s = (cw & m1) + ((cw >> 1) & m1) + ((cw >> 2) & m1) + ((cw >> 3) & m1)
        + ((cw >> 4) & m1) + ((cw >> 5) & m1) + ((cw >> 6) & m1);
    let bits = (s >> 2) & m1;
    var p = (bits | (bits >> 6)) & 0x00000c003000c003;
    p = (p | (p >> 12)) & 0x00000000f000000f;
    return (p | (p >> 24)) & 0xFF;
}

// Generate deterministic low-weight binary vector of exact weight w in [0, 56) (0 divisions)
inline fn sample_sparse56(seed: u64, dom: u64, weight: i64) -> u64 {
    var v: u64 = 0;
    var st = (seed * 6364136223846793005) ^ (dom * 0x9e3779b97f4a7c15) ^ 0x243f6a8885a308d3;
    var placed: i64 = 0;
    for step in 0..256 {
        if placed >= weight { break; }
        st = st * 6364136223846793005 + 1442695040888963407;
        let x = st >> 32;
        let q = (x * 76695844) >> 32;
        var bit = (x - q * 56) as i64;
        bit -= if bit >= 56 { 56 } else { 0 };
        let mask = (1 as u64) << bit;
        let is_new: i64 = if (v & mask) == 0 { 1 } else { 0 };
        v |= mask;
        placed += is_new;
    }
    return v & MASK56;
}

inline fn hash_ss(tag: u64, msg: u64, u: u64, v: u64) -> u64 {
    var h: u64 = 0xcbf29ce484222325 ^ tag;
    h = (h ^ msg) * 0x100000001b3;
    h = (h ^ u) * 0x100000001b3;
    h = (h ^ v) * 0x100000001b3;
    h ^= h >> 33;
    h *= 0xff51afd7ed558ccd;
    h ^= h >> 33;
    return h;
}
