namespace observe_context;
import std;
struct Context { trace: u8[..32] = "", span: u8[..16] = "", sampled: bool = false, state: u8[..512] = "", }
struct Record { at: i64 = 0, ctx: Context = Context { .. }, }
struct Buffer { items: Record[16] = [Record { .. }; 16], head: i64 = 0, n: i64 = 0, busy: bool = false, closed: bool = false, accepted: i64 = 0, rejected: i64 = 0, delivered: i64 = 0, retries: i64 = 0, }
inline fn context_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid traceparent"; } if rc == 2 { return "invalid tracestate"; } if rc == 3 { return "invalid timestamp"; } if rc == 4 { return "queue full"; } return "closed";
}
inline fn valid_id(s: const u8[:], n: i64) -> bool {
    if s.len != n { return false; } var nonzero = false;
    for c in s { if !(c >= 48 && c <= 57) && !(c >= 97 && c <= 102) { return false; } if c != 48 { nonzero = true; } }
    return nonzero;
}
inline fn keypart(s: const u8[:], limit: i64, tenant: bool) -> bool {
    if s.len == 0 || s.len > limit { return false; }
    for i in s.len { let c = s[i]; if c >= 97 && c <= 122 { continue; } if i == 0 && !tenant { return false; } if c >= 48 && c <= 57 { continue; } if i == 0 || !contains("_-*/", c) { return false; } }
    return true;
}
fn valid_state(state: const u8[:]) -> bool {
    if state.len == 0 { return true; } if state.len > 512 { return false; }
    for c in state { if c < 32 || c > 126 { return false; } }
    let parts = split(state, 44); if parts.len > 32 || state[0] == 44 || state[state.len - 1] == 44 { return false; }
    for i in parts.len {
        let key, value, ok = split_once(trim(parts[i]), 61); if !ok || value.len == 0 || value.len > 256 || contains(value, 61) { return false; }
        let a, b, tenant = split_once(key, 64);
        if tenant { if !keypart(a, 241, true) || !keypart(b, 14, false) { return false; } } else if !keypart(key, 256, false) { return false; }
        for j in i { let prev, v, has = split_once(trim(parts[j]), 61); if prev == key { return false; } }
    }
    return true;
}
inline fn extract(parent: const u8[:], state: const u8[:], out: Context&) -> i64 {
    if parent.len != 55 || !starts_with(parent, "00-") || parent[35] != 45 || parent[52] != 45 || !valid_id(parent[3..35], 32) || !valid_id(parent[36..52], 16) { return 1; }
    let flags = parent[53..]; if flags != "00" && !valid_id(flags, 2) { return 1; }
    if !valid_state(state) { return 2; }
    out = Context { parent[3..35], parent[36..52], contains("13579bdf", flags[1]), state }; return 0;
}
inline fn inject_context(ctx: const Context&, out: u8[>..]&) -> i64 {
    if !valid_id(ctx.trace, 32) || !valid_id(ctx.span, 16) { return 1; }
    if !valid_state(ctx.state) { return 2; }
    var headers = str("traceparent: 00-", ctx.trace, "-", ctx.span, if ctx.sampled { "-01\r\n" } else { "-00\r\n" });
    if ctx.state.len > 0 { headers.append(str("tracestate: ", ctx.state, "\r\n")); }
    out.append(headers); return 0;
}
inline fn submit(q: Buffer&, at: i64, ctx: const Context&) -> i64 {
    if q.closed { q.rejected += 1; return 5; } if at < 0 { q.rejected += 1; return 3; }
    var check = str(""); let rc = inject_context(ctx, check); if rc != 0 { q.rejected += 1; return rc; }
    if q.n == 16 { q.rejected += 1; return 4; }
    q.items[(q.head + q.n) % 16] = Record { at, ctx }; q.n += 1; q.accepted += 1; return 0;
}
fn start(q: Buffer&, record: Record&) -> bool {
    if q.busy || q.n == 0 { return false; } record = q.items[q.head]; q.busy = true; return true;
}
fn ack(q: Buffer&, ok: bool) -> bool {
    if !q.busy { return false; } q.busy = false; if !ok { q.retries += 1; return true; }
    q.items[q.head] = Record { .. }; q.head = (q.head + 1) % 16; q.n -= 1; q.delivered += 1; return true;
}
inline fn close(q: Buffer&) -> bool { q.closed = true; return q.n == 0; }
