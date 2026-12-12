# 有限域契约验证

- 实现提交 `71005f68571c68fdd9320120d56d18d15529dbf1`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为W3C Trace Context 00 版单个 traceparent 与严格 tracestate 子集。校验小写非零 ID，注入时仅保留采样位。队列按值保存时间戳和上下文，包含正在投递项最多 16 条，失败保留首项，关闭后仅可排空。拒绝空列表成员和制表符，不合并多行，不支持未来版本、baggage 或跨线程同步。
- [独立判据及枚举](model.k) 生成 300 个观察值，期望为真的有 12 个，为假的有 288 个。
- 输入边界为四个 trace ID、三个 span ID、五个标志与五个状态串，检查解析、输出及错误隔离。端到端另测 4096 条慢接收、重试、关闭与独立队列。未穷举 HTTP 编码或并发调度。
- 契约文件 SHA-256 为 `7b07058199a179f65e00e1c6db9a16212ec6c3760aacb4750055fa599675aa93`。

## 结果

```text
states: 599 generated, 300 distinct, 0 left on queue, depth 2
actions (times enabled): Done=299 Evaluate=299
VERDICT: PASS
states: 601 generated, 301 distinct, 0 left on queue, depth 2
actions (times enabled): Done=300 Evaluate=300
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return nonzero;` 改为 `return true;` 后，第 25 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
