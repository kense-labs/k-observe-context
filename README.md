# k-observe-context

K0826 · 追踪上下文传递 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

W3C Trace Context 00 版单个 traceparent 与严格 tracestate 子集。校验小写非零 ID，注入时仅保留采样位。队列按值保存时间戳和上下文，包含正在投递项最多 16 条，失败保留首项，关闭后仅可排空。拒绝空列表成员和制表符，不合并多行，不支持未来版本、baggage 或跨线程同步。

## 架构与安装

公开接口与实现位于 [`observe_context.k`](observe_context.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import observe_context;`：

```sh
k add kense-labs/k-observe-context --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](observe_context.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四个 trace ID、三个 span ID、五个标志与五个状态串，检查解析、输出及错误隔离。端到端另测 4096 条慢接收、重试、关闭与独立队列。未穷举 HTTP 编码或并发调度。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
