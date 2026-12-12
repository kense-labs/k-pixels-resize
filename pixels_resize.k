namespace pixels_resize;
import std;
struct Pair { a: i64 = 0, b: i64 = 0, weight: i64 = 0, }
struct Transform { src_w: i64 = 0, src_h: i64 = 0, dst_w: i64 = 0, dst_h: i64 = 0, linear: bool = false, }
fn resize_diagnostic(rc: i64) -> const u8[:] {
    if rc == 1 { return "invalid dimensions"; } if rc == 2 { return "invalid source"; } if rc == 3 { return "output limit"; } return "ok";
}
fn axis(i: i64, src: i64, dst: i64, linear: bool) -> Pair {
    let den = 2 * dst; let center = (2 * i + 1) * src;
    if !linear { let k = center / den; return Pair { a: k, b: k, .. }; }
    let fixed = max(0, min((src - 1) * den, center - dst)); let lo = fixed / den;
    return Pair { a: lo, b: min(lo + 1, src - 1), weight: fixed % den };
}
fn resample(data: const u8[:], w: i64, h: i64, c: i64, dw: i64, dh: i64, linear: bool, budget: i64, meta: Transform&, out: u8[>..]&) -> i64 {
    if w < 1 || h < 1 || dw < 1 || dh < 1 || max(max(w, h), max(dw, dh)) > 65535 { return 1; }
    if c < 1 || c > 4 || data.len != w * h * c { return 2; }
    let count = dw * dh * c; if count > budget || count > 67108864 { return 3; }
    let alpha = c == 2 || c == 4; let dx = 2 * dw; let dy = 2 * dh;
    var result = str(""); result.resize(count, 0);
    for y in dh {
        let v = axis(y, h, dh, linear);
        for x in dw {
            let u = axis(x, w, dw, linear);
            let indices = [(v.a * w + u.a) * c, (v.a * w + u.b) * c, (v.b * w + u.a) * c, (v.b * w + u.b) * c];
            let weights = [(dx - u.weight) * (dy - v.weight), u.weight * (dy - v.weight), (dx - u.weight) * v.weight, u.weight * v.weight];
            let dest = (y * dw + x) * c;
            for channel in c {
                var num = 0; var den = 0;
                for j in 4 {
                    var factor = weights[j];
                    if linear && alpha && channel < c - 1 { factor *= data[indices[j] + c - 1]; }
                    num += factor * data[indices[j] + channel]; den += factor;
                }
                if den > 0 { result[dest + channel] = ((num + den / 2) / den) as u8; }
            }
        }
    }
    out.append(result); meta = Transform { src_w: w, src_h: h, dst_w: dw, dst_h: dh, linear: linear }; return 0;
}
