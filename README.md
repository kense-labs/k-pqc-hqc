# k-pqc-hqc

K2005 · 纠错码密钥封装 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

HQC-128/192/256 纠错码密钥封装：F_2[X]/(X^56-1) 循环二进制多项式环运算、重复码大数译码纠错及 FO 重加密隐式拒绝。

## 架构与安装

根门面 [`pqc_hqc.k`](pqc_hqc.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import pqc_hqc;`：

```sh
k add kense-labs/k-pqc-hqc --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](pqc_hqc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：安全级别 (64/128/192/256) x 信道噪声比特数 (0..2) x 密文篡改标记 (0..2) 共 36 组状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
