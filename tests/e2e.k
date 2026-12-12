import std;
import pixels_resize from "..";
fn main() {
    var a = pixels_resize::Transform { .. }; var b = pixels_resize::Transform { .. };
    var out = str(""); let board = "\0\xff\xff\0";
    assert(pixels_resize::resample(board, 2, 2, 1, 3, 3, true, 9, a, out) == 0 && out[..] == "\0\x80\xff\x80\x80\x80\xff\x80\0");
    var color = str(""); assert(pixels_resize::resample("\x10\x20\x30", 1, 1, 3, 5, 3, true, 45, b, color) == 0);
    for i in 15 { assert(color[3 * i..3 * i + 3] == "\x10\x20\x30"); }
    var edge = str(""); assert(pixels_resize::resample("\xff\0\0\0\0\0\xff\xff", 2, 1, 4, 3, 1, true, 12, b, edge) == 0);
    assert(edge[..] == "\0\0\0\0\0\0\xff\x80\0\0\xff\xff");
    assert(pixels_resize::resize_diagnostic(pixels_resize::resample(board, 2, 2, 1, 8, 8, true, 63, a, out)) == "output limit" && a.dst_w == 3 && out.len == 9);
    assert(pixels_resize::resample(board, 2, 2, 1, 1, 1, false, 1, b, edge) == 0 && edge[12] == 0 && !b.linear);
    print("E2E OK");
}
