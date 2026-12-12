import std;
import pixels_resize from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for mode in 2 { for n in 9 { for budget in 9 {
        var out = str("!"); var t = pixels_resize::Transform { dst_w: 99, .. };
        let rc = pixels_resize::resample("\0\xf0", 2, 1, 1, n, 1, mode == 1, budget, t, out);
        let want = n > 0 && budget >= n;
        var ok = out.len == (if want { n + 1 } else { 1 }) && out[0] == 33 && t.dst_w == (if want { n } else { 99 });
        if want && ok {
            for i in n {
                let center = 4 * i + 2;
                var expected = if center >= 2 * n { 240 } else { 0 };
                if mode == 1 {
                    if center <= n { expected = 0; } else if center >= 3 * n { expected = 240; }
                    else { expected = ((center - n) * 120 + n / 2) / n; }
                }
                ok = ok && out[1 + i] == expected;
            }
        }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
