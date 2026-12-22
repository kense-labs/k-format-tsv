# 有限域契约验证

- 实现提交 `959958a6bb621d815710f9bccf86ba2c2806f429`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为带 CSV 引号规则的 TSV 等宽表，支持转义引号、换行、整数转换和写回。最多 256 个单元，每格 255 字节。坏引号仅定位行。
- [独立判据及枚举](model.k) 生成 65 个观察值，期望为真的有 9 个，为假的有 56 个。
- 输入边界为列数 1 到 8 与声明列数笛卡尔积。
- 契约文件 SHA-256 为 `c56bad86a6aeb3f42fee8455c369a8f8e6075afb2c37f3bd2c90352d60288e07`。

## 结果

```text
states: 129 generated, 65 distinct, 0 left on queue, depth 2
actions (times enabled): Done=64 Evaluate=64
VERDICT: PASS
states: 131 generated, 66 distinct, 0 left on queue, depth 2
actions (times enabled): Done=65 Evaluate=65
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if fields.len != columns || (dst.rows + 1) * columns > 256 {` 改为 `if fields.len < columns || (dst.rows + 1) * columns > 256 {` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
