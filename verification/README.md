# 有限域契约验证

- 实现提交 `f64fc9b1e40028f3e5b130823eb06d35ca4ecba5`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为HQC-128/192/256 纠错码密钥封装：F_2[X]/(X^56-1) 循环二进制多项式环运算、重复码大数译码纠错及 FO 重加密隐式拒绝。
- [独立判据及枚举](model.k) 生成 36 个观察值，期望为真的有 9 个，为假的有 27 个。
- 输入边界为安全级别 (64/128/192/256) x 信道噪声比特数 (0..2) x 密文篡改标记 (0..2) 共 36 组状态。
- 契约文件 SHA-256 为 `343cd18f2b7742409ac8f4b0f847888a066a17bf7c7686b40a6f0429eefec617`。

## 结果

```text
states: 71 generated, 36 distinct, 0 left on queue, depth 2
actions (times enabled): Done=35 Evaluate=35
VERDICT: PASS
states: 73 generated, 37 distinct, 0 left on queue, depth 2
actions (times enabled): Done=36 Evaluate=36
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !reenc_ok {` 改为 `    if reenc_ok {` 后，第 9 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
