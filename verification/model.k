import std;
import pqc_hqc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let levels: i64[4] = [64, 128, 192, 256];
    var idx: i64 = 0;
    for li in 0..4 {
        let lvl = levels[li];
        let valid_l = lvl == 128 || lvl == 192 || lvl == 256;
        for err in 0..3 {
            for tamper in 0..3 {
                let msg = ((idx * 37 + 13) & 0xFF) as u64;
                let res = pqc_hqc::kem_roundtrip(lvl, (idx + 5) as u64, msg, err, tamper);
                let exp = valid_l && tamper == 0;
                let post = if exp {
                    res.rc == 0 && !res.implicit_rejected && res.encap_ss == res.decap_ss && res.decoded_msg == msg
                } else if !valid_l {
                    res.rc == 1 && res.decap_ss == 0
                } else {
                    res.rc == 2 && res.implicit_rejected && res.decap_ss != res.encap_ss && res.decoded_msg == 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
