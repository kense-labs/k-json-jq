# 过滤表达式接口草案

建议导入名为 `json_jq`。以下为讨论用伪签名，未承诺 K ABI。

```text
filter_values(doc, filter, out) -> i64
exists(doc, filter) -> bool
filter_i64(doc, filter, out) -> i64
filter_or_default(doc, filter, fallback, out) -> bool
is_valid_filter(filter) -> bool
jq_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文档节点与选项，首个夹具使用「为过滤表达式构造最小有效文档节点与选项，调用 filter_values。对照组覆盖对象、数组、空值和 Unicode 键」 |
| 成功 | 返回节点或结构化错误，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。嵌套超限时终止并报告路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
