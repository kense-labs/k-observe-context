import std;
import observe_context from "..";
fn main() {
    let parent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-03";
    var c = observe_context::Context { .. }; assert(observe_context::extract(parent, "1@k3s=node,edge=a", c) == 0 && c.sampled);
    assert(observe_context::extract(parent, "a=x,a=y", c) == 2 && c.state[..] == "1@k3s=node,edge=a");
    c.span = "1234567890abcdef"; var headers = str(""); assert(observe_context::inject_context(c, headers) == 0 && headers == "traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-1234567890abcdef-01\r\ntracestate: 1@k3s=node,edge=a\r\n");
    var a = observe_context::Buffer { .. }; var b = observe_context::Buffer { .. }; var r = observe_context::Record { .. };
    for i in 4096 { let rc = observe_context::submit(a, i, c); assert(rc == (if i < 16 { 0 } else { 4 })); if i == 0 { assert(observe_context::start(a, r)); } }
    assert(a.rejected == 4080 && a.accepted == 16 && !observe_context::close(a) && !observe_context::start(a, r) && observe_context::ack(a, false));
    assert(observe_context::submit(b, 9, c) == 0 && observe_context::submit(a, 9, c) == 5); c.state = "";
    for i in 16 { assert(observe_context::start(a, r) && r.at == i && r.ctx.state.len > 0 && observe_context::ack(a, true)); }
    assert(observe_context::close(a) && a.delivered == 16 && a.retries == 1 && b.n == 1 && observe_context::start(b, r) && r.at == 9 && observe_context::ack(b, true) && observe_context::close(b));
    assert(observe_context::context_diagnostic(4) == "queue full"); print("E2E OK");
}
