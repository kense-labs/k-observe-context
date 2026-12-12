# k-observe-context

K0826 · 追踪上下文传递 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

W3C Trace Context 00 版单个 traceparent 与严格 tracestate 子集。校验小写非零 ID，注入时仅保留采样位。队列按值保存时间戳和上下文，包含正在投递项最多 16 条，失败保留首项，关闭后仅可排空。拒绝空列表成员和制表符，不合并多行，不支持未来版本、baggage 或跨线程同步。

## 使用与验证

在消费项目运行 `k add kense-labs/k-observe-context` 和 `k lock`，然后在源码中使用 `import observe_context;`。

[实现](observe_context.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四个 trace ID、三个 span ID、五个标志与五个状态串，检查解析、输出及错误隔离。端到端另测 4096 条慢接收、重试、关闭与独立队列。未穷举 HTTP 编码或并发调度。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
