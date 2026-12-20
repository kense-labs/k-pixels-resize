# k-pixels-resize

K1421 · 重采样 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

1–4 通道 8 位紧密像素，像素中心投影，最近邻或整数双线性，越界邻点钳制到边缘。两或四通道以透明度加权，双线性完全透明时颜色归零。各轴至多 65535、输出至多 64 MiB。未做伽马转换或面积抗锯齿。

## 架构与安装

公开接口与实现位于 [`pixels_resize.k`](pixels_resize.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pixels_resize;`：

```sh
k add kense-labs/k-pixels-resize --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](pixels_resize.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：固定两像素灰度 0 和 240，输出宽度 0–8、预算 0–8，两种模式。按分段直线和阶跃独立判定每个像素及边缘，检查失败保留。二维棋盘、纯色和透明边缘见端到端。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
