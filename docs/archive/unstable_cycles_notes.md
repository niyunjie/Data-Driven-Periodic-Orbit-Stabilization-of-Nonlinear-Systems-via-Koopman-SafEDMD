# 不稳定周期轨道实验说明

> **原版资料**　本文对应旧版实验（代码 `6688efa`）。本轮结果见[28 例达标表](../../results/followup.csv)和[配对实验汇总](../../results/comparison.csv)。旧模型和配图仅在本地 `data/legacy/` 保存。新筛选结果写入 `output/v2/`。有限采样得到的小增益裕度只用于诊断。

本文件说明 `unstable_cycles` 类实验。这个类别是当前数值实验中最重要的主证据，因为这些系统的目标周期轨道在开环下不是吸引的；如果闭环能把截面误差稳定到 0，就直接说明 SafEDMD/Poincare return 反馈能够把一个不稳定周期解变成局部稳定周期解。

## 系统列表

当前 `unstable_cycles` 类共有 11 个系统：

| 系统名 | 轨道类型 | 设计目的 |
|---|---|---|
| `unstable_hopf` | 标准不稳定 Hopf 型圆轨道 | 最干净的主例子 |
| `unstable_hopf_shear` | 带角向剪切的 Hopf 型轨道 | 检验非平凡返回几何 |
| `unstable_hopf_fast` | 较强径向不稳定性 | 检验更快发散情形 |
| `unstable_hopf_slow` | 较弱径向不稳定性 | 检验弱不稳定情形 |
| `unstable_hopf_strong` | 强不稳定 Hopf 型轨道 | 检验控制幅值和饱和敏感性 |
| `unstable_hopf_reverse_shear` | 反向剪切 Hopf 型轨道 | 检验剪切方向变化 |
| `unstable_ellipse` | 不稳定椭圆周期轨道 | 排除“只适合圆轨道”的可能 |
| `unstable_ellipse_shear` | 带剪切椭圆轨道 | 检验形状和返回剪切叠加 |
| `unstable_ellipse_flat` | 扁平椭圆轨道 | 检验强非圆形几何 |
| `unstable_ellipse_skew` | 斜切椭圆轨道 | 检验坐标耦合 |
| `unstable_ellipse_skew_shear` | 斜切且带剪切椭圆轨道 | 最复杂的二维几何变体之一 |

这些系统都是二维自治系统，目标周期轨道对应 Poincare 截面上的一维固定点。控制器在截面上作用，连续系统在两次截面返回之间按原 ODE 积分。

## Rich 结果表

全部 11 个系统均满足：

- 开环成功率为 0。
- 闭环成功率为 1。
- 闭环逃逸率为 0。
- 选中字典均为 `linear`。
- `rho(A_K) < 1`。
- 小增益裕度为正。

| 系统名 | 开环成功率 | 闭环成功率 | 开环逃逸率 | 闭环中位最终误差 | `rho(A_K)` | 小增益裕度 |
|---|---:|---:|---:|---:|---:|---:|
| `unstable_hopf` | 0.000 | 1.000 | 1.000 | 6.968e-07 | 0.3502 | 77.3660 |
| `unstable_hopf_shear` | 0.000 | 1.000 | 1.000 | 1.517e-07 | 0.1651 | 54.7539 |
| `unstable_hopf_fast` | 0.000 | 1.000 | 1.000 | 4.699e-07 | 0.2687 | 50.8780 |
| `unstable_hopf_slow` | 0.000 | 1.000 | 1.000 | 9.448e-07 | 0.2978 | 70.9221 |
| `unstable_hopf_strong` | 0.000 | 1.000 | 0.518 | 5.307e-07 | 0.0349 | 72.0507 |
| `unstable_hopf_reverse_shear` | 0.000 | 1.000 | 1.000 | 3.225e-06 | 0.2174 | 56.5989 |
| `unstable_ellipse` | 0.000 | 1.000 | 1.000 | 1.068e-06 | 0.1920 | 83.6731 |
| `unstable_ellipse_shear` | 0.000 | 1.000 | 1.000 | 2.960e-07 | 0.2278 | 70.6189 |
| `unstable_ellipse_flat` | 0.000 | 1.000 | 1.000 | 8.068e-07 | 0.2371 | 74.6476 |
| `unstable_ellipse_skew` | 0.000 | 1.000 | 1.000 | 8.043e-07 | 0.1956 | 80.8399 |
| `unstable_ellipse_skew_shear` | 0.000 | 1.000 | 1.000 | 2.820e-06 | 0.2387 | 77.2395 |

`unstable_hopf_strong` 的开环逃逸率不是 1，而是约 0.518，是因为一部分开环轨道没有在测试步数内触发逃逸判据，但最终仍不能收敛到目标周期轨道；其开环成功率仍然为 0。

## 结果含义

这个类别给出的结论最清楚：目标周期轨道在开环下不稳定，但闭环反馈把截面误差压到接近 0，并且采样诊断也通过。

这些系统的结果支持以下论断：

1. 方法不是只在天然稳定极限环上工作，而是能稳定本来不稳定的周期解。
2. 方法不依赖圆形轨道几何；椭圆、扁平椭圆、斜切椭圆均成功。
3. 方法不依赖简单径向返回；带剪切和反向剪切的返回几何也成功。
4. 低维局部 Poincare return 中，线性字典已经足够捕捉主要闭环行为。
5. 原表的采样小增益裕度均为正。对这 11 组固定线性增益，另有基于已知方程的[统一收缩证明](../../verification/README.md)。

## 和补充实验的关系

补充实验进一步支持这个类别：

- 数据量敏感性：代表系统 `unstable_hopf`、`unstable_hopf_strong`、`unstable_ellipse_skew_shear` 在每个控制输入 20 条样本时已经达到平均闭环成功率 1。
- 训练噪声：上述代表系统在 `0.12 * radius` 训练快照噪声下仍保持闭环成功率 1。
- 反馈测量噪声：一维不稳定轨道对实时测量噪声较敏感，通常在 `0.02 * radius` 附近仍可靠，噪声更大时成功率下降。
- 控制饱和：`unstable_hopf` 需要 `vClip >= 0.4` 才稳定覆盖测试集，`unstable_hopf_strong` 需要约 `vClip >= 0.2`。
- 吸引域网格：`unstable_hopf`、`unstable_hopf_strong`、`unstable_ellipse_skew_shear` 闭环网格成功率均为 1，开环成功率为 0。

这些补充结果说明：主结论对训练数据量和训练噪声相当稳健，但对实时反馈测量噪声和控制输入饱和有明确限制。这一点在论文中应写清楚。

## 推荐论文写法

建议把 `unstable_cycles` 放在数值章节最前面，作为主结果。

推荐正文图：

- `unstable_hopf_original.png`：展示原系统周期轨道和开环流场。
- `unstable_hopf_convergence.png`：展示开环发散、闭环收敛。
- `unstable_hopf_phase.png`：展示闭环轨迹回到目标周期轨道。
- `unstable_ellipse_skew_shear_convergence.png`：展示复杂几何变体也成功。
- `basin_grid_unstable_hopf.png` 或 `basin_grid_unstable_ellipse_skew_shear.png`：展示局部吸引域扩大。

建议正文表：

- 保留 11 个系统的 open/closed success、`rho(A_K)`、small-gain margin。
- 把字典列也保留，因为所有系统选择 `linear` 本身就是重要信息：局部 return 的主导项足以完成控制。

论文表述可以写为：在 11 个不稳定周期轨道变体中，开环成功率均为 0，而闭环成功率均为 1；所有闭环 lifted 线性部分均满足 Schur 条件，并且小增益裕度为正。因此，这组实验是理论结果最直接的数值验证。
