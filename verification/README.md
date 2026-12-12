# 有限域契约验证

- 实现提交 `e0ed18449fcaeccb98b6f482625dd3b5e77b203f`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为1–4 通道 8 位紧密像素，像素中心投影，最近邻或整数双线性，越界邻点钳制到边缘。两或四通道以透明度加权，双线性完全透明时颜色归零。各轴至多 65535、输出至多 64 MiB。未做伽马转换或面积抗锯齿。
- [独立判据及枚举](model.k) 生成 162 个观察值，期望为真的有 72 个，为假的有 90 个。
- 输入边界为固定两像素灰度 0 和 240，输出宽度 0–8、预算 0–8，两种模式。按分段直线和阶跃独立判定每个像素及边缘，检查失败保留。二维棋盘、纯色和透明边缘见端到端。
- 契约文件 SHA-256 为 `72415ee96a8372c3e6cdd59399566c1464943a3248ca47207775fbc119304d5d`。

## 结果

```text
states: 323 generated, 162 distinct, 0 left on queue, depth 2
actions (times enabled): Done=161 Evaluate=161
VERDICT: PASS
states: 325 generated, 163 distinct, 0 left on queue, depth 2
actions (times enabled): Done=162 Evaluate=162
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `count > budget` 改为 `count >= budget` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
