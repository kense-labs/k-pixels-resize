# 重采样接口草案

建议导入名为 `pixels_resize`。以下为讨论用伪签名，未承诺 K ABI。

```text
resample(input, options) -> Result
resize_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 像素矩阵与算子配置，首个夹具使用「为重采样构造最小有效像素矩阵与算子配置，调用 resample。对照组覆盖纯色块、棋盘格和单像素边缘」 |
| 成功 | 返回结果图及变换信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。越界窗口按声明的边界策略处理 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
