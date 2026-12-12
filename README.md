# k-pixels-resize

K1421 · 重采样 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

1–4 通道 8 位紧密像素，像素中心投影，最近邻或整数双线性，越界邻点钳制到边缘。两或四通道以透明度加权，双线性完全透明时颜色归零。各轴至多 65535、输出至多 64 MiB。未做伽马转换或面积抗锯齿。

## 使用与验证

在消费项目运行 `k add kense-labs/k-pixels-resize` 和 `k lock`，然后在源码中使用 `import pixels_resize;`。

[实现](pixels_resize.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

固定两像素灰度 0 和 240，输出宽度 0–8、预算 0–8，两种模式。按分段直线和阶跃独立判定每个像素及边缘，检查失败保留。二维棋盘、纯色和透明边缘见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
