# k-format-tsv

K0342 · 制表符表 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

带 CSV 引号规则的 TSV 等宽表，支持转义引号、换行、整数转换和写回。最多 256 个单元，每格 255 字节。坏引号仅定位行。

## 架构与安装

公开接口与实现位于 [`format_tsv.k`](format_tsv.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_tsv;`：

```sh
k add kense-labs/k-format-tsv --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_tsv.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：列数 1 到 8 与声明列数笛卡尔积。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
