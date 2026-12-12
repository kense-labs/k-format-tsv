# 有限域契约验证

- 实现提交 `44035828060fc4b88782139dd5b5f78f91b3f6e4`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为带 CSV 引号规则的 TSV 等宽表，支持转义引号、换行、整数转换和写回。最多 256 个单元，每格 255 字节。坏引号仅定位行。
- [独立判据及枚举](model.k) 生成 64 个观察值，期望为真的有 8 个，为假的有 56 个。
- 输入边界为列数 1 到 8 与声明列数笛卡尔积。
- 契约文件 SHA-256 为 `223d2c15780af2775b4b584ffb5e7357c35cbea39f39b2550eb39d5c324a0e7b`。

## 结果

```text
states: 127 generated, 64 distinct, 0 left on queue, depth 2
actions (times enabled): Done=63 Evaluate=63
VERDICT: PASS
states: 129 generated, 65 distinct, 0 left on queue, depth 2
actions (times enabled): Done=64 Evaluate=64
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            if fields.len != columns || (tmp.rows + 1) * columns > 256 { good = false; err.col = min(fields.len, columns) + 1; }` 改为 `            if fields.len < columns || (tmp.rows + 1) * columns > 256 { good = false; err.col = min(fields.len, columns) + 1; }` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
