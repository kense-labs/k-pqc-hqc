import std;
import pqc_hqc from "..";

fn main() {
    // 01. Valid HQC-128 / 192 / 256 roundtrips with error-correcting noise
    let r128 = pqc_hqc::kem_roundtrip(128, 11, 0x5A, 1, 0);
    assert(r128.ok && r128.rc == 0 && !r128.implicit_rejected);
    assert(r128.encap_ss == r128.decap_ss && r128.decoded_msg == 0x5A && r128.syndrome_weight <= 3);

    let r192 = pqc_hqc::kem_roundtrip(192, 23, 0xC3, 1, 0);
    assert(r192.ok && r192.encap_ss == r192.decap_ss && r192.decoded_msg == 0xC3);
    let r256 = pqc_hqc::kem_roundtrip(256, 37, 0x99, 0, 0);
    assert(r256.ok && r256.encap_ss == r256.decap_ss);

    // 02. Tampered ciphertext fails FO check and returns implicit rejection key
    let bad_ct = pqc_hqc::kem_roundtrip(128, 11, 0x5A, 1, 1);
    assert(!bad_ct.ok && bad_ct.rc == 2 && bad_ct.implicit_rejected);
    assert(bad_ct.decap_ss != bad_ct.encap_ss && bad_ct.decoded_msg == 0);
    assert(pqc_hqc::hqc_diagnostic(bad_ct.rc) == "HQC ciphertext re-encryption failed: implicit rejection");

    // 03. Invalid security level rejected
    let bad_l = pqc_hqc::kem_roundtrip(64, 1, 1, 0, 0);
    assert(!bad_l.ok && bad_l.rc == 1);
    let bad_v = pqc_hqc::kem_roundtrip(128, 11, 0x5A, 1, 2);
    assert(!bad_v.ok && bad_v.rc == 2 && bad_v.implicit_rejected);
    assert(pqc_hqc::hqc_diagnostic(99) == "unknown hqc error");
    print("E2E OK");
}
