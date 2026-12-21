namespace pqc_hqc;

import std;
import .internal.pqc_hqc_core;

struct HqcParams {
    level:    i64  = 0,
    n_bits:   i64  = 0,
    weight_w: i64  = 0,
    ct_bytes: i64  = 0,
    valid:    bool = false,
}

struct HqcResult {
    ok:                bool = false,
    rc:                i64  = 0,
    implicit_rejected: bool = false,
    encap_ss:          u64  = 0,
    decap_ss:          u64  = 0,
    decoded_msg:       u64  = 0,
    syndrome_weight:   i64  = 0,
}

fn hqc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported HQC security level (must be 128, 192, or 256)"; }
    if rc == 2 { return "HQC ciphertext re-encryption failed: implicit rejection"; }
    return "unknown hqc error";
}

inline fn params_for(level: i64) -> HqcParams {
    if level == 128 {
        return HqcParams { level: 128, n_bits: 17669, weight_w: 66, ct_bytes: 4481, valid: true };
    }
    if level == 192 {
        return HqcParams { level: 192, n_bits: 35851, weight_w: 100, ct_bytes: 9026, valid: true };
    }
    if level == 256 {
        return HqcParams { level: 256, n_bits: 57637, weight_w: 131, ct_bytes: 14469, valid: true };
    }
    return HqcParams { .. };
}

// HQC algebraic KEM roundtrip: s = x + h*y; u = r1 + h*r2; v = Encode(m) + s*r2 + e; m' = Decode(v - u*y)
inline fn kem_roundtrip(level: i64, seed: u64, msg_byte: u64, extra_err: i64, tamper: i64) -> HqcResult {
    let prm = params_for(level);
    if !prm.valid {
        return HqcResult { ok: false, rc: 1, .. };
    }
    let m = msg_byte & 0xFF;

    // KeyGen: sparse x, y of weight 1; random h; public syndrome s = x ^ (h * y)
    let h = pqc_hqc_core::sample_sparse56(seed, 11, 23);
    let x = pqc_hqc_core::sample_sparse56(seed, 13, 1);
    let y = pqc_hqc_core::sample_sparse56(seed, 17, 1);
    let s_pub = x ^ pqc_hqc_core::cyclic_mul56(h, y);

    // Encaps: derive deterministic (r1, r2, e) from m
    let coin = m * 131 + seed * 17 + (level as u64);
    let r1 = pqc_hqc_core::sample_sparse56(coin, 29, 1);
    let r2 = pqc_hqc_core::sample_sparse56(coin, 31, 1);
    let e = pqc_hqc_core::sample_sparse56(coin, 37, if extra_err > 0 { 1 } else { 0 });
    let u_ct = r1 ^ pqc_hqc_core::cyclic_mul56(h, r2);
    let v_ct = pqc_hqc_core::encode_rep7(m) ^ pqc_hqc_core::cyclic_mul56(s_pub, r2) ^ e;
    let ss_enc = pqc_hqc_core::hash_ss(0x48514331, m, u_ct, v_ct);

    // Optional ciphertext tampering
    var u_rx = u_ct;
    var v_rx = v_ct;
    if tamper == 1 {
        u_rx ^= 1;
    } else if tamper != 0 {
        v_rx ^= 0x15;
    }

    // Decaps: v' ^ (u' * y) = Encode(m) ^ (x*r2 ^ y*r1 ^ e) -> weight <= 3 -> repetition decode recovers m!
    let noisy_cw = v_rx ^ pqc_hqc_core::cyclic_mul56(u_rx, y);
    let m_prime = pqc_hqc_core::decode_rep7(noisy_cw);
    let syn_wt = pqc_hqc_core::popcount64(noisy_cw ^ pqc_hqc_core::encode_rep7(m_prime));

    // FO re-encryption check
    let coin_re = m_prime * 131 + seed * 17 + (level as u64);
    let r1_re = pqc_hqc_core::sample_sparse56(coin_re, 29, 1);
    let r2_re = pqc_hqc_core::sample_sparse56(coin_re, 31, 1);
    let e_re = pqc_hqc_core::sample_sparse56(coin_re, 37, if extra_err > 0 { 1 } else { 0 });
    let u_re = r1_re ^ pqc_hqc_core::cyclic_mul56(h, r2_re);
    let v_re = pqc_hqc_core::encode_rep7(m_prime) ^ pqc_hqc_core::cyclic_mul56(s_pub, r2_re) ^ e_re;

    let reenc_ok = u_re == u_rx && v_re == v_rx;
    let ss_rej = pqc_hqc_core::hash_ss(0x52454a32, seed ^ 0xAA55, u_rx, v_rx);
    if !reenc_ok {
        return HqcResult { ok: false, rc: 2, implicit_rejected: true, encap_ss: ss_enc, decap_ss: ss_rej, decoded_msg: 0, syndrome_weight: syn_wt };
    }
    let ss_dec = pqc_hqc_core::hash_ss(0x48514331, m_prime, u_rx, v_rx);
    return HqcResult { ok: true, rc: 0, implicit_rejected: false, encap_ss: ss_enc, decap_ss: ss_dec, decoded_msg: m_prime, syndrome_weight: syn_wt };
}
