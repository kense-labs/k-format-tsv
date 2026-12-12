# k-format-tsv

K 语言的制表符表库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

带 CSV 引号规则的 TSV 等宽表，支持转义引号、换行、整数转换和写回。最多 256 个单元，每格 255 字节。坏引号仅定位行。

## 使用

```k
import format_tsv from "kense-labs/k-format-tsv@main";
```

[实际接口](format_tsv.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为列数 1 到 8 与声明列数笛卡尔积。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
