# 当前数值实验系统目录

> **原版资料**　本文对应旧版实验（代码 `6688efa`）。本轮结果见[28 例达标表](../../results/followup.csv)和[配对实验汇总](../../results/comparison.csv)。旧模型和配图仅在本地 `data/legacy/` 保存。新筛选结果写入 `output/v2/`。有限采样得到的小增益裕度只用于诊断。
>
> **目标点修正**　旧 `forced_vdp` 参考点的零输入返回偏差约为 2.443，旧表对应行不能用于评价稳定化。修正后的独立对照中，八种策略各为 0/120。

本文档说明当前 MATLAB 仿真实验库中包含的全部系统、每类系统的设计目的、动力学特点、实验状态，以及它们在论文中的建议用途。

当前系统定义位置：

- `src/systems/makeSystem.m`

当前富实验总表：

- `data/legacy/rich/results_summary_all.csv`

当前图像输出目录：

- `data/legacy/rich/figures/`

## 1. 总体概况

当前富实验共包含 28 个系统，分为 4 类：

| 类别 | 数量 | 定位 | 当前结论 |
|---|---:|---|---|
| `unstable_cycles` | 11 | 主证据系统 | 全部开环不稳定、闭环稳定，采样诊断全部通过 |
| `classical_oscillators` | 5 | 经典振子补充实验 | 开环本身已有稳定周期解，闭环也稳定，适合作为适用性补充 |
| `forced_response` | 5 | 受迫系统 stroboscopic 截面实验 | 4 个成功，`forced_vdp` 作为诊断失败保留 |
| `chaotic_upo` | 7 | 混沌吸引子内不稳定周期轨道实验 | Rossler 系列 4 个通过，Sprott A 仿真成功但采样裕度为负，Halvorsen/Lorenz 为挑战或失败诊断 |

从论文叙述角度，最重要的是：

1. `unstable_cycles` 是主结果，因为这些系统的目标周期轨道开环不稳定，闭环之后被稳定。
2. Rossler 系列 UPO 是高级结果，因为它说明方法可以稳定混沌吸引子中的某些不稳定周期轨道，并且不是单一参数偶然成功。
3. `classical_oscillators` 和成功的 `forced_response` 是补充结果，用来说明方法在常见非线性振荡系统上也可运行。
4. `lorenz_upo`、`halvorsen_upo`、`forced_vdp` 不应放进正结果表，而应放在讨论或局限性部分；`sprott_a_upo` 可作为仿真补充，但不能作为采样诊断正例。

## 2. 实验判据说明

总表中的主要指标含义如下：

| 指标 | 含义 |
|---|---|
| `openSuccess` | 开环返回仿真是否收敛到目标周期轨道或截面不动点 |
| `closedSuccess` | 闭环返回仿真是否收敛到目标周期轨道或截面不动点 |
| `rhoAK` | 名义提升闭环矩阵 \(A_K=A+B_0K\) 的谱半径 |
| `schur` | `rhoAK < 1` 是否成立 |
| `smallGainMargin` | Lyapunov 小增益诊断裕度，正值表示在有限采样下得到正裕度 |
| `valXiRmse` | 截面坐标的一步验证误差 |

一个系统作为正结果时，至少应满足：

1. `closedSuccess = 1`。
2. `schur = 1`。
3. `smallGainMargin > 0`。

对于真正体现“控制把不稳定周期轨道稳定住”的主实验，还希望：

1. `openSuccess = 0`。
2. `closedSuccess = 1`。

## 3. 主证据系统：不稳定周期轨道类

类别名：`unstable_cycles`

数量：11

这些系统是论文第 5 章最应该重点展示的系统。它们都是人为构造但机理清楚的二维非线性系统，目标周期轨道开环不稳定。控制目标是在 Poincare 截面上把不稳定不动点稳定住，从而稳定原连续系统中的周期轨道。

### 3.1 Hopf 型不稳定周期轨道

这组系统基于极坐标径向动力学构造。其思想是：

\[
\dot x = \omega(r)
\begin{bmatrix}
-x_2\\
x_1
\end{bmatrix}
+
\left[
\alpha r(r-r_0)(r_{\rm out}-r)+u
\right]\frac{x}{r}.
\]

其中 \(r_0\) 对应目标周期轨道。由于径向扰动在 \(r_0\) 附近向外偏离，目标周期轨道是开环不稳定的。不同系统通过改变不稳定强度、角速度和剪切项得到。

| 系统名 | 中文说明 | 主要变化 | 当前状态 |
|---|---|---|---|
| `unstable_hopf` | 基础不稳定 Hopf 型周期轨道 | 标准圆形轨道，无剪切 | 主实验，成功 |
| `unstable_hopf_shear` | 带角速度剪切的不稳定 Hopf 轨道 | 半径变化会影响角速度 | 主实验，成功 |
| `unstable_hopf_fast` | 更快、更强的不稳定 Hopf 轨道 | 不稳定强度较大，训练半径更小 | 主实验，成功 |
| `unstable_hopf_slow` | 弱不稳定 Hopf 轨道 | 不稳定强度较弱，角速度较慢 | 扩展实验，成功 |
| `unstable_hopf_strong` | 强不稳定 Hopf 轨道 | 径向发散更强，开环部分初值直接逃逸 | 扩展实验，成功 |
| `unstable_hopf_reverse_shear` | 反向剪切 Hopf 轨道 | 剪切项符号与 `unstable_hopf_shear` 相反 | 扩展实验，成功 |

这组系统的优点是结构透明，适合用来解释 Poincare 截面、返回映射和闭环稳定的基本机制。建议把 `unstable_hopf` 作为第一个详细案例。

### 3.2 椭圆与偏斜椭圆不稳定周期轨道

这组系统在 Hopf 型径向结构上加入线性坐标变换，使目标周期轨道不再是圆，而是椭圆或偏斜椭圆。其目的是说明方法不是只对圆形周期轨道有效。

| 系统名 | 中文说明 | 主要变化 | 当前状态 |
|---|---|---|---|
| `unstable_ellipse` | 基础不稳定椭圆周期轨道 | 圆轨道经对角缩放变为椭圆 | 主实验，成功 |
| `unstable_ellipse_shear` | 带剪切的不稳定椭圆轨道 | 椭圆轨道加角速度剪切 | 主实验，成功 |
| `unstable_ellipse_flat` | 扁平不稳定椭圆轨道 | 长短轴比例更极端 | 扩展实验，成功 |
| `unstable_ellipse_skew` | 偏斜不稳定椭圆轨道 | 坐标变换含非对角 skew 项 | 扩展实验，成功 |
| `unstable_ellipse_skew_shear` | 偏斜并带剪切的不稳定椭圆轨道 | 几何偏斜和角速度剪切同时存在 | 扩展实验，成功 |

这组系统适合在论文中展示“轨道几何变复杂后仍然可稳定”。特别建议展示：

- `unstable_ellipse_skew_original.png`
- `unstable_ellipse_skew_convergence.png`
- `unstable_ellipse_skew_shear_phase.png`

### 3.3 不稳定周期轨道类结果表

| 系统名 | 开环成功率 | 闭环成功率 | `rhoAK` | 小增益裕度 |
|---|---:|---:|---:|---:|
| `unstable_hopf` | 0 | 1 | 0.3502 | 77.3660 |
| `unstable_hopf_shear` | 0 | 1 | 0.1651 | 54.7539 |
| `unstable_hopf_fast` | 0 | 1 | 0.2687 | 50.8780 |
| `unstable_hopf_slow` | 0 | 1 | 0.2978 | 70.9221 |
| `unstable_hopf_strong` | 0 | 1 | 0.0349 | 72.0507 |
| `unstable_hopf_reverse_shear` | 0 | 1 | 0.2174 | 56.5989 |
| `unstable_ellipse` | 0 | 1 | 0.1920 | 83.6731 |
| `unstable_ellipse_shear` | 0 | 1 | 0.2278 | 70.6189 |
| `unstable_ellipse_flat` | 0 | 1 | 0.2371 | 74.6476 |
| `unstable_ellipse_skew` | 0 | 1 | 0.1956 | 80.8399 |
| `unstable_ellipse_skew_shear` | 0 | 1 | 0.2387 | 77.2395 |

这张表可以直接作为论文主结果表的基础。

## 4. 经典自激振子类

类别名：`classical_oscillators`

数量：5

这些系统本身通常具有稳定极限环。因此它们不是“把开环不稳定轨道稳定住”的最强证据，而是用来说明方法可以应用到经典非线性振荡系统的周期响应附近。

### 4.1 Van der Pol 振子

Van der Pol 系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=\mu(1-x_1^2)x_2-x_1+u.
\]

当前包含三个版本：

| 系统名 | 中文说明 | 参数 | 当前状态 |
|---|---|---|---|
| `van_der_pol` | 标准 Van der Pol 振子 | \(\mu=1.0\) | 补充实验，成功 |
| `van_der_pol_mu05` | 弱非线性 Van der Pol 振子 | \(\mu=0.5\) | 补充实验，成功 |
| `van_der_pol_mu2` | 松弛型 Van der Pol 振子 | \(\mu=2.0\) | 补充实验，成功 |

### 4.2 Rayleigh 振子

Rayleigh 系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=-x_1+\mu(1-x_2^2)x_2+u.
\]

当前包含两个版本：

| 系统名 | 中文说明 | 参数 | 当前状态 |
|---|---|---|---|
| `rayleigh` | 标准 Rayleigh 振子 | \(\mu=1.0\) | 补充实验，成功 |
| `rayleigh_mu2` | 松弛型 Rayleigh 振子 | \(\mu=2.0\) | 补充实验，成功 |

### 4.3 经典振子类结果表

| 系统名 | 开环成功率 | 闭环成功率 | `rhoAK` | 小增益裕度 |
|---|---:|---:|---:|---:|
| `van_der_pol` | 1 | 1 | 0.0010 | 44.9999 |
| `van_der_pol_mu05` | 1 | 1 | 0.0365 | 44.9302 |
| `van_der_pol_mu2` | 1 | 1 | 0.0000 | 45.0000 |
| `rayleigh` | 1 | 1 | 0.0008 | 45.0000 |
| `rayleigh_mu2` | 1 | 1 | 0.0000 | 45.0000 |

这类系统的开环成功率本身就是 1，因此论文中应把它们称为“补充适用性实验”，不要作为“控制使不稳定轨道稳定”的主要证据。

## 5. 受迫响应类

类别名：`forced_response`

数量：5

这些系统是三维自治化系统，其中第三个状态是外部周期激励相位。仿真中采用固定周期的 stroboscopic Poincare 映射，也就是每经过一个外部激励周期采样一次。

这类系统的截面维数为 2，比二维平面极限环的一维截面更复杂。

### 5.1 受迫 Duffing 系统

受迫 Duffing 系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=-\delta x_2-\alpha x_1-\beta x_1^3+F\cos\theta+u,
\]

\[
\dot \theta=\omega.
\]

当前包含三个版本：

| 系统名 | 中文说明 | 主要参数特点 | 当前状态 |
|---|---|---|---|
| `forced_duffing` | 标准受迫 Duffing 响应 | 中等阻尼，中等立方非线性 | 补充实验，成功 |
| `forced_duffing_hard` | 硬弹簧 Duffing 响应 | 立方项更强，激励更强 | 补充实验，成功 |
| `forced_duffing_soft` | 软弹簧 Duffing 响应 | 立方项为负，局部半径更小 | 补充实验，成功 |

### 5.2 受迫摆系统

受迫阻尼摆系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=-d x_2-\sin(x_1)+F\cos\theta+u,
\]

\[
\dot \theta=\omega.
\]

| 系统名 | 中文说明 | 当前状态 |
|---|---|---|
| `forced_pendulum` | 阻尼受迫摆周期响应 | 补充实验，成功 |

### 5.3 受迫 Van der Pol 系统

受迫 Van der Pol 系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=\mu(1-x_1^2)x_2-x_1+F\cos\theta+u,
\]

\[
\dot \theta=\omega.
\]

| 系统名 | 中文说明 | 当前状态 |
|---|---|---|
| `forced_vdp` | 受迫 Van der Pol 响应 | 诊断失败，不作为正结果 |

旧版 `forced_vdp` 使用了无效参考点，下列数值仅供追溯。

- `closedSuccess = 0`
- `openSuccess = 0`
- `rhoAK = 9.5503`
- `schur = 0`
- `smallGainMargin = -Inf`

旧参考点不满足周期条件。更正后的实验见[配对实验汇总](../../results/comparison.csv)。

### 5.4 受迫响应类结果表

| 系统名 | 开环成功率 | 闭环成功率 | `rhoAK` | 小增益裕度 | 论文用途 |
|---|---:|---:|---:|---:|---|
| `forced_duffing` | 1 | 1 | 0.2453 | 48.2502 | 补充正结果 |
| `forced_duffing_hard` | 1 | 1 | 0.1737 | 27.3663 | 补充正结果 |
| `forced_duffing_soft` | 1 | 1 | 0.2362 | 15.0443 | 补充正结果 |
| `forced_pendulum` | 1 | 1 | 0.2367 | 62.7568 | 补充正结果 |
| `forced_vdp` | 0 | 0 | 9.5503 | -Inf | 诊断失败 |

## 6. 混沌吸引子 UPO 类

类别名：`chaotic_upo`

数量：7

UPO 指 unstable periodic orbit，即嵌入混沌吸引子中的不稳定周期轨道。这类系统最接近你提出的“能否把混沌系统限制到吸引子中的周期解”的问题。

当前包含 7 个系统：

1. Lorenz 系统。
2. Rossler 系统及三个参数变体。
3. Sprott A 系统。
4. Halvorsen 系统。

这些系统都使用 \(x_1=0\) 附近的 Poincare 截面，并通过截面 close-return 搜索加 shooting 修正自动寻找 UPO。

### 6.1 Rossler 系列 UPO

Rossler 系统形式为：

\[
\dot x_1=-x_2-x_3,
\]

\[
\dot x_2=x_1+a x_2+u,
\]

\[
\dot x_3=b+x_3(x_1-c).
\]

当前参数：

- \(a=0.2\)
- \(b=0.2\)
- \(c=5.7\)，以及参数变体 \(c=6.0\)、\(c=8.0\)、\(a=0.15\)

当前 Rossler 系列结果：

| 系统名 | 开环成功率 | 闭环成功率 | `rhoAK` | 小增益裕度 | 论文用途 |
|---|---:|---:|---:|---:|---|
| `rossler_upo` | 0.0000 | 1.0000 | 0.2434 | 76.3242 | 高级正结果 |
| `rossler_upo_c6` | 0.0000 | 1.0000 | 0.2552 | 83.6463 | 高级正结果 |
| `rossler_upo_c8` | 0.0000 | 1.0000 | 0.0074 | 98.7023 | 高级正结果 |
| `rossler_upo_a15` | 0.0000 | 1.0000 | 0.1725 | 88.0414 | 高级正结果 |

解释：

Rossler 系列是当前混沌 UPO 类最适合写进论文的正结果。它说明在局部返回分支比较清楚、标量输入有足够控制能力时，Poincare-SafEDMD 控制器可以把混沌吸引子中的不稳定周期轨道稳定住。

建议论文中把 `rossler_upo` 作为详细图示案例，再用 `rossler_upo_c6`、`rossler_upo_c8`、`rossler_upo_a15` 作为参数族表格，说明成功不是单一参数偶然现象。

### 6.2 Sprott A UPO

Sprott A 系统形式为：

\[
\dot x_1=x_2,
\]

\[
\dot x_2=-x_1+x_2x_3+u,
\]

\[
\dot x_3=1-x_2^2.
\]

当前结果：

| 指标 | 数值 |
|---|---:|
| 开环成功率 | 0.6875 |
| 闭环成功率 | 1.0000 |
| `rhoAK` | 0.2570 |
| 小增益裕度 | -416.7197 |
| 验证 RMSE | 0.0078 |

解释：

Sprott A 的闭环仿真是成功的，误差曲线也明显下降。但它的小增益裕度为负，因此不能作为“采样诊断通过”的正结果。它适合用来说明：闭环仿真成功并不等价于满足第 4 章的 Lyapunov 充分条件。

### 6.3 Halvorsen UPO

Halvorsen 系统形式为：

\[
\dot x_1=-a x_1-4x_2-4x_3-x_2^2,
\]

\[
\dot x_2=-a x_2-4x_3-4x_1-x_3^2+u,
\]

\[
\dot x_3=-a x_3-4x_1-4x_2-x_1^2.
\]

当前参数：

- \(a=1.4\)

当前结果：

| 指标 | 数值 |
|---|---:|
| 开环成功率 | 0.0000 |
| 闭环成功率 | 0.5292 |
| `rhoAK` | 0.0882 |
| 小增益裕度 | -863.3846 |
| 验证 RMSE | 0.0194 |

解释：

Halvorsen 的中位误差曲线会下降，但成功率不足，说明只有一部分初值能被拉回目标 UPO。这个系统适合放在混沌系统局限性里，用来说明某些混沌吸引子的局部返回结构对当前单输入局部控制比较困难。

### 6.4 Lorenz UPO

Lorenz 系统形式为：

\[
\dot x_1=\sigma(x_2-x_1),
\]

\[
\dot x_2=x_1(\rho-x_3)-x_2+u,
\]

\[
\dot x_3=x_1x_2-\beta x_3.
\]

当前参数：

- \(\sigma=10\)
- \(\rho=28\)
- \(\beta=8/3\)

当前结果：

| 指标 | 数值 |
|---|---:|
| 开环成功率 | 0 |
| 闭环成功率 | 0 |
| `rhoAK` | 0.2756 |
| 小增益裕度 | -7.2295e8 |
| 验证 RMSE | 3.8808 |

解释：

Lorenz 当前不是成功实验。虽然代码找到了一个 UPO，但局部模型误差很大，闭环非线性仿真没有收敛，小增益诊断也强烈失败。

这与 Lorenz 吸引子的结构有关。标准 Lorenz 吸引子通常表现为两个翼之间的切换。局部扰动可能改变轨道下一次绕哪一翼、绕几次、以何种路径返回截面。因此，Poincare 映射在目标 UPO 附近可能更难用单一光滑局部模型描述。

论文中建议这样写：

- Rossler UPO 是正结果。
- Lorenz UPO 是局限性或失败诊断。
- Lorenz 失败并不推翻理论，而是说明当前实验没有满足理论中的局部单分支 Poincare 映射、比例误差界和小增益条件。

### 6.5 混沌 UPO 类结果表

| 系统名 | 开环成功率 | 闭环成功率 | `rhoAK` | 小增益裕度 | 论文用途 |
|---|---:|---:|---:|---:|---|
| `rossler_upo` | 0.0000 | 1.0000 | 0.2434 | 76.3242 | 高级正结果 |
| `rossler_upo_c6` | 0.0000 | 1.0000 | 0.2552 | 83.6463 | 高级正结果 |
| `rossler_upo_c8` | 0.0000 | 1.0000 | 0.0074 | 98.7023 | 高级正结果 |
| `rossler_upo_a15` | 0.0000 | 1.0000 | 0.1725 | 88.0414 | 高级正结果 |
| `sprott_a_upo` | 0.6875 | 1.0000 | 0.2570 | -416.7197 | 仿真补充 |
| `halvorsen_upo` | 0.0000 | 0.5292 | 0.0882 | -863.3846 | 挑战/局限性 |
| `lorenz_upo` | 0.0000 | 0.0000 | 0.2756 | -7.2295e8 | 诊断失败 |

## 7. 全部系统汇总表

| 类别 | 系统名 | 中文定位 | 开环 | 闭环 | 采样诊断 | 建议用途 |
|---|---|---|---:|---:|---|---|
| `unstable_cycles` | `unstable_hopf` | 基础不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 主结果 |
| `unstable_cycles` | `unstable_hopf_shear` | 带剪切不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 主结果 |
| `unstable_cycles` | `unstable_hopf_fast` | 较强不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 主结果 |
| `unstable_cycles` | `unstable_hopf_slow` | 弱不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `unstable_cycles` | `unstable_hopf_strong` | 强不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `unstable_cycles` | `unstable_hopf_reverse_shear` | 反向剪切不稳定圆形周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `unstable_cycles` | `unstable_ellipse` | 基础不稳定椭圆周期轨道 | 失败 | 成功 | 通过 | 主结果 |
| `unstable_cycles` | `unstable_ellipse_shear` | 带剪切不稳定椭圆周期轨道 | 失败 | 成功 | 通过 | 主结果 |
| `unstable_cycles` | `unstable_ellipse_flat` | 扁平不稳定椭圆周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `unstable_cycles` | `unstable_ellipse_skew` | 偏斜不稳定椭圆周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `unstable_cycles` | `unstable_ellipse_skew_shear` | 偏斜并剪切的不稳定椭圆周期轨道 | 失败 | 成功 | 通过 | 扩展主结果 |
| `classical_oscillators` | `van_der_pol` | 标准 Van der Pol 极限环 | 成功 | 成功 | 通过 | 补充 |
| `classical_oscillators` | `van_der_pol_mu05` | 弱非线性 Van der Pol 极限环 | 成功 | 成功 | 通过 | 补充 |
| `classical_oscillators` | `van_der_pol_mu2` | 松弛型 Van der Pol 极限环 | 成功 | 成功 | 通过 | 补充 |
| `classical_oscillators` | `rayleigh` | 标准 Rayleigh 极限环 | 成功 | 成功 | 通过 | 补充 |
| `classical_oscillators` | `rayleigh_mu2` | 松弛型 Rayleigh 极限环 | 成功 | 成功 | 通过 | 补充 |
| `forced_response` | `forced_duffing` | 标准受迫 Duffing 周期响应 | 成功 | 成功 | 通过 | 补充 |
| `forced_response` | `forced_duffing_hard` | 硬弹簧受迫 Duffing 周期响应 | 成功 | 成功 | 通过 | 补充 |
| `forced_response` | `forced_duffing_soft` | 软弹簧受迫 Duffing 周期响应 | 成功 | 成功 | 通过 | 补充 |
| `forced_response` | `forced_pendulum` | 阻尼受迫摆周期响应 | 成功 | 成功 | 通过 | 补充 |
| `forced_response` | `forced_vdp` | 受迫 Van der Pol 响应 | 失败 | 失败 | 未通过 | 诊断失败 |
| `chaotic_upo` | `rossler_upo` | Rossler 混沌吸引子 UPO | 失败 | 成功 | 通过 | 高级正结果 |
| `chaotic_upo` | `rossler_upo_c6` | Rossler 参数变体 UPO，\(c=6.0\) | 失败 | 成功 | 通过 | 高级正结果 |
| `chaotic_upo` | `rossler_upo_c8` | Rossler 参数变体 UPO，\(c=8.0\) | 失败 | 成功 | 通过 | 高级正结果 |
| `chaotic_upo` | `rossler_upo_a15` | Rossler 参数变体 UPO，\(a=0.15\) | 失败 | 成功 | 通过 | 高级正结果 |
| `chaotic_upo` | `sprott_a_upo` | Sprott A 混沌吸引子 UPO | 部分成功 | 成功 | 未通过 | 仿真补充 |
| `chaotic_upo` | `halvorsen_upo` | Halvorsen 混沌吸引子 UPO | 失败 | 部分成功 | 未通过 | 挑战/局限性 |
| `chaotic_upo` | `lorenz_upo` | Lorenz 混沌吸引子 UPO | 失败 | 失败 | 未通过 | 诊断失败 |

## 8. 建议的论文展示顺序

建议第 5 章按以下顺序写：

1. 先介绍统一实验流程：Poincare 截面采样、字典构造、SafEDMD 拟合、反馈设计、采样诊断、非线性闭环验证。
2. 详细展示 `unstable_hopf`，作为最清楚的主例子。
3. 展示 `unstable_ellipse_skew` 或 `unstable_ellipse_skew_shear`，说明方法不依赖圆形轨道。
4. 给出 11 个 `unstable_cycles` 的总表，作为主要统计证据。
5. 展示 `rossler_upo`，作为混沌吸引子 UPO 的高级正结果。
6. 给出 Rossler 参数族表格：`rossler_upo_c6`、`rossler_upo_c8`、`rossler_upo_a15`。
7. 展示 Duffing、pendulum、Van der Pol、Rayleigh 作为补充适用性实验。
8. 在讨论中说明 `lorenz_upo`、`halvorsen_upo`、`forced_vdp` 的失败原因，并说明 `sprott_a_upo` 是仿真成功但采样裕度为负的中间案例。

## 9. 每个系统对应的图

每个系统通常有 6 张图，位于：

```text
data/legacy/rich/figures/<category>/
```

图名格式：

| 图名后缀 | 含义 |
|---|---|
| `*_original.png` | 原系统开环形状、目标周期轨道或 UPO、代表性开环轨迹 |
| `*_convergence.png` | 开环与闭环的 Poincare 截面误差收敛曲线 |
| `*_phase.png` | 相图、闭环轨迹或截面返回点 |
| `*_control.png` | 闭环控制输入大小随返回次数变化 |
| `*_radius_sweep.png` | 初值半径变化下的成功率 |
| `*_dictionary.png` | 不同字典的验证误差、筛选成功率和 `rhoAK` |

全局图：

```text
data/legacy/rich/figures/summary_success.png
data/legacy/rich/figures/summary_success_by_category.png
```

## 10. 结论性说明

当前实验库已经覆盖了以下情况：

1. 一维 Poincare 截面的二维不稳定周期轨道。
2. 非圆形、扁平、偏斜、剪切周期轨道。
3. 经典自激极限环。
4. 二维 stroboscopic 截面的受迫周期响应。
5. 混沌吸引子中的 UPO，包括 Rossler 参数族、Sprott A、Halvorsen 和 Lorenz。

最强结论是：

> 在 11 个开环不稳定周期轨道系统中，Poincare-SafEDMD 截面反馈均能把真实非线性系统稳定到目标周期轨道，且当前数值估计满足 Schur 条件和 Lyapunov 小增益诊断。

更谨慎的扩展结论是：

> 对混沌吸引子中的 UPO，方法在 Rossler 参数族上形成了 4 个采样诊断通过的正结果；Sprott A 在仿真上成功但采样裕度为负；Halvorsen 和 Lorenz 当前配置下失败或部分失败。这说明方法有潜力处理混沌 UPO，但需要目标 UPO 附近存在清楚的局部返回分支、足够好的模型误差界和足够的控制能力。
