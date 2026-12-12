import std;
import observe_context from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let traces = ["4bf92f3577b34da6a3ce929d0e0e4736", "00000000000000000000000000000000", "4BF92f3577b34da6a3ce929d0e0e4736", "ab"];
    let spans = ["00f067aa0ba902b7", "0000000000000000", "123"]; let flags = ["00", "01", "fe", "ff", "3X"]; let states = ["", "a=1", "a=1,a=2", "b=x\r\n", "1@a=v"];
    var k = 0; for a in 4 { for b in 3 { for d in 5 { for e in 5 {
        let raw = str("00-", traces[a], "-", spans[b], "-", flags[d]); var c = observe_context::Context { span: "keep", .. };
        let ok = observe_context::extract(raw, states[e], c) == 0; let want = a == 0 && b == 0 && d < 4 && (e < 2 || e == 4);
        var out = str("base"); let sent = observe_context::inject_context(c, out) == 0;
        let expected = str("base traceparent: 00-", traces[0], "-", spans[0], if d == 1 || d == 3 { "-01\r\n" } else { "-00\r\n" });
        law(k, want, ok, if ok { sent && starts_with(out[4..], expected[5..]) && c.state[..] == states[e] } else { !sent && out == "base" && c.span[..] == "keep" }); k += 1;
    } } } }
}
