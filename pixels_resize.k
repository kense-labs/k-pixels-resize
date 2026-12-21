namespace pixels_resize;
import std;
struct Pair { a: i64 = 0, b: i64 = 0, weight: i64 = 0, }
struct Transform { src_w: i64 = 0, src_h: i64 = 0, dst_w: i64 = 0, dst_h: i64 = 0, linear: bool = false, }
inline fn resize_diagnostic(rc: i64) -> const u8[:] {
    if rc == 1 { return "invalid dimensions"; } if rc == 2 { return "invalid source"; } if rc == 3 { return "output limit"; } return "ok";
}
inline fn axis(i: i64, src: i64, dst: i64, linear: bool) -> Pair {
    let den = dst << 1; let center = ((i << 1) + 1) * src;
    if !linear { let k = center / den; return Pair { a: k, b: k, .. }; }
    let fixed = max(0, min((src - 1) * den, center - dst)); let lo = fixed / den;
    return Pair { a: lo, b: min(lo + 1, src - 1), weight: fixed - lo * den };
}
fn resample(data: const u8[:], w: i64, h: i64, c: i64, dw: i64, dh: i64, linear: bool, budget: i64, meta: Transform&, out: u8[>..]&) -> i64 {
    if w < 1 || h < 1 || dw < 1 || dh < 1 || max(max(w, h), max(dw, dh)) > 65535 { return 1; }
    if c < 1 || c > 4 || data.len != w * h * c { return 2; }
    let count = dw * dh * c; if count > budget || count > 67108864 { return 3; }
    let alpha = c == 2 || c == 4; let dx = dw << 1; let dy = dh << 1;
    var xs: Pair[>..] = []; xs.resize(dw, Pair { .. });
    for x in dw { xs[x] = axis(x, w, dw, linear); }
    var result = str(""); result.resize(count, 0);
    for y in dh {
        let v = axis(y, h, dh, linear);
        let row_a = v.a * w; let row_b = v.b * w;
        let wy0 = dy - v.weight; let wy1 = v.weight;
        let dst_row_base = y * dw * c;
        for x in dw {
            let u = xs[x];
            let wx0 = dx - u.weight; let wx1 = u.weight;
            let i0 = (row_a + u.a) * c; let i1 = (row_a + u.b) * c;
            let i2 = (row_b + u.a) * c; let i3 = (row_b + u.b) * c;
            let w0 = wx0 * wy0; let w1 = wx1 * wy0; let w2 = wx0 * wy1; let w3 = wx1 * wy1;
            let dest = dst_row_base + x * c;
            for channel in c {
                var f0 = w0; var f1 = w1; var f2 = w2; var f3 = w3;
                if linear && alpha && channel < c - 1 {
                    f0 *= data[i0 + c - 1] as i64; f1 *= data[i1 + c - 1] as i64;
                    f2 *= data[i2 + c - 1] as i64; f3 *= data[i3 + c - 1] as i64;
                }
                let num = f0 * (data[i0 + channel] as i64) + f1 * (data[i1 + channel] as i64) + f2 * (data[i2 + channel] as i64) + f3 * (data[i3 + channel] as i64);
                let den = f0 + f1 + f2 + f3;
                if den > 0 { result[dest + channel] = ((num + (den >> 1)) / den) as u8; }
            }
        }
    }
    out.append(result); meta = Transform { src_w: w, src_h: h, dst_w: dw, dst_h: dh, linear: linear }; return 0;
}
