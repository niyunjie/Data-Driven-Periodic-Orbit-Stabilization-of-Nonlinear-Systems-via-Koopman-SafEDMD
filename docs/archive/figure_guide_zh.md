# 图像说明与论文含义

> **原版资料**　本文对应旧版实验（代码 `6688efa`）。本轮结果见[28 例达标表](../../results/followup.csv)和[配对实验汇总](../../results/comparison.csv)。旧模型和配图仅在本地 `data/legacy/` 保存。新筛选结果写入 `output/v2/`。有限采样得到的小增益裕度只用于诊断。
>
> **目标点修正**　旧 `forced_vdp` 参考点的零输入返回偏差约为 2.443，旧表对应行不能用于评价稳定化。修正后的独立对照中，八种策略各为 0/120。

本文档解释当前数值实验生成的各类图像。图像分为两层：

- `data/legacy/rich/figures/`：主实验图。每个系统一组固定图，用于展示原系统、目标周期轨道、闭环收敛、控制输入、吸引半径和字典选择。
- `data/legacy/supplemental/figures/`：补充实验图。跨系统展示数据量、噪声、饱和、吸引域和字典消融。

阅读这些图时，核心问题是：原非线性系统在没有控制时是否偏离目标周期解；加入基于 SafEDMD/Poincare return 的反馈后，截面误差 `||xi_k||` 是否收敛到 0；理论指标和仿真结果是否一致。

## 主实验总览图

### `summary_success.png`

路径：`data/legacy/rich/figures/summary_success.png`

这张图比较每个系统的开环成功率和闭环成功率。

- 横轴：系统名称。
- 纵轴：成功率，范围为 0 到 1。
- `open loop`：没有控制时，从测试半径内随机初值出发，经过若干次 Poincare return 后是否落入目标邻域。
- `closed loop`：加入反馈控制后，同样测试条件下的成功率。

这张图的意义是最直接的：如果闭环柱子明显高于开环柱子，说明控制器确实扩大了目标周期解的吸引效果。对于 `unstable_cycles` 和 Rossler UPO 这类本来开环不稳定的系统，理想现象是开环接近 0、闭环接近 1。

如果某个系统开环和闭环都高，例如 `forced_duffing_hard` 或 `forced_pendulum`，它表示原周期响应已经稳定，闭环控制主要起到保持或加速收敛的作用，而不是把一个完全不稳定的轨道变稳定。

如果开环和闭环都低，例如 `lorenz_upo` 或 `forced_vdp`，这说明当前局部模型、目标截面、字典或控制结构不足以完成稳定化。这类图不能作为正例，但可以作为进一步排查的线索。

### `summary_success_by_category.png`

路径：`data/legacy/rich/figures/summary_success_by_category.png`

这张图按类别汇总平均成功率。

- 横轴：系统类别，例如 `unstable_cycles`、`classical_oscillators`、`forced_response`、`chaotic_upo`。
- 纵轴：该类别下所有系统的平均成功率。

它适合放在论文中作为“总体实验规模”的图。它不展示单个系统细节，而是说明方法在多类动力系统上总体有效。需要注意，`chaotic_upo` 类别包含正例、边界例和失败例，所以类别平均值会低于 Rossler 子类的实际表现。

## 单系统主实验图

每个 rich 系统通常生成六张图：

- `<system>_original.png`
- `<system>_phase.png`
- `<system>_convergence.png`
- `<system>_control.png`
- `<system>_radius_sweep.png`
- `<system>_dictionary.png`

其中 `<system>` 是系统名，例如 `unstable_hopf`、`forced_duffing_hard`、`rossler_upo_c8`。

这些图按类别放在：

- `data/legacy/rich/figures/unstable_cycles/`
- `data/legacy/rich/figures/classical_oscillators/`
- `data/legacy/rich/figures/forced_response/`
- `data/legacy/rich/figures/chaotic_upo/`

### `_original.png`

这张图展示原系统的开环几何结构。

对于二维自治系统，例如 Hopf、椭圆周期轨道、Van der Pol、Rayleigh：

- 黑色曲线通常是目标周期轨道。
- 灰色箭头是归一化向量场，表示开环动力学方向。
- 彩色曲线是若干开环轨道。
- 黑点是目标 Poincare 截面点。

它回答的问题是：目标周期轨道在原系统中处于什么位置，周围开环流场是什么样。

对于受迫系统，例如 Duffing、受迫摆、受迫 Van der Pol：

- 图中通常展示一个 forcing period 内的状态变化。
- 因为系统含相位变量，真正的 Poincare 截面是固定相位下的 stroboscopic map。
- 这张图的意义是说明目标是周期响应，而不是自治系统中的普通闭合轨道。

对于混沌系统，例如 Lorenz、Rossler、Halvorsen、Sprott：

- 浅色轨迹是开环混沌吸引子上的长轨道。
- 黑色曲线是选出的不稳定周期轨道 UPO。
- 红点是目标 Poincare 截面点。

这类图非常重要。它说明目标周期轨道不是人为画出来的，而是嵌在混沌吸引子中的局部周期结构。对 Rossler 来说，目标 UPO 通常位于单涡卷吸引子附近；对 Lorenz 来说，双翼切换会导致局部 return 结构更复杂，这也是 Lorenz 结果差的原因之一。

### `_phase.png`

这张图展示加入控制后的相空间轨迹或截面轨迹。

对于二维自治系统：

- 黑色曲线是目标周期轨道。
- 彩色曲线是不同初值下的闭环连续轨迹。
- 彩色点通常是每次 Poincare return 的截面交点。

如果控制成功，彩色轨迹应逐渐贴近黑色目标周期轨道，截面点应向目标点收缩。它比 `_convergence.png` 更直观，因为它展示的是原状态空间中的运动，而不是抽象的截面误差。

对于受迫系统：

- 图中展示的是固定相位截面上的闭环 return 点。
- 点列向目标点收敛，表示受迫系统的周期响应被稳定。

对于混沌 UPO：

- 黑色曲线是目标 UPO。
- 彩色曲线是闭环轨迹。
- 如果闭环有效，彩色轨迹应被拉回目标 UPO 附近，而不是继续在整个混沌吸引子上游走。

对 Lorenz 类图要特别谨慎。如果轨迹跨越两个翼或不能留在目标 UPO 附近，说明单个局部 Poincare return 模型不能覆盖真实闭环运动，不能当作成功例。

### `_convergence.png`

这张图是最核心的稳定性验证图。

- 横轴：Poincare return 次数 `k`。
- 纵轴：截面误差的中位数 `median ||xi_k||`，使用对数坐标。
- 虚线：开环误差。
- 实线：闭环误差。

成功图的典型形态是：闭环实线快速下降，并最终接近 0；开环虚线不下降、上升、发散或停在较大误差。

这张图和论文理论最直接对应。理论中分析的是 Poincare return 映射在目标截面点附近的稳定性；`||xi_k||` 下降就是离散 return 系统向固定点收敛。由于原连续周期轨道对应 Poincare 截面上的固定点，所以 `xi_k -> 0` 表示连续系统稳定到目标周期解。

如果闭环下降但最后停在非零误差，可能有三种解释：

- 控制输入饱和，无法继续压低误差。
- 模型误差或噪声造成稳态残差。
- 成功阈值设置较严格，但轨迹已经进入可接受邻域。

如果闭环曲线出现 NaN、断裂或中位数很大，通常表示部分轨道逃逸或 Poincare return 积分失败。

### `_control.png`

这张图展示闭环控制输入。

- 横轴：Poincare return 次数 `k`。
- 纵轴：归一化控制 `v_k`。
- 实线：控制输入中位数。
- 点线：25% 和 75% 分位数。

这张图回答两个问题：

1. 控制是否主要在初期起作用，然后随误差收敛而减小。
2. 控制输入是否过大或长期维持高幅值。

理想情况是控制量在前几次 return 较大，随后逐渐趋近于 0。这说明反馈不是强行持续驱动系统，而是在把轨道拉回周期解后自然减弱。

如果控制长期接近饱和值，说明控制器可能依赖过强输入；这时要结合 `control_saturation_*.png` 判断输入约束是否合理。

### `_radius_sweep.png`

这张图展示初始半径变化时的成功率。

- 横轴：初始截面半径。
- 纵轴：成功率。
- 虚线：开环。
- 实线：闭环。

它衡量的是局部吸引域大小，而不是单个固定测试半径下的成功率。

如果闭环曲线在多个半径下都接近 1，而开环曲线低，说明反馈不仅在极小邻域内有效，还能把较大局部范围内的初值拉回目标周期轨道。

如果随着半径增大闭环成功率下降，说明理论和模型只在局部有效。这并不是问题，因为论文理论本来就是局部稳定性理论；但需要在论文中说明稳定区域是局部的。

### `_dictionary.png`

这张图比较不同字典函数的建模和闭环效果。

上半部分：

- 横轴：字典候选，例如 `linear`、`poly3`、`poly5_rbf15`。
- 纵轴：验证集上的截面 RMSE。

下半部分：

- 左纵轴：闭环筛选成功率。
- 右纵轴：闭环 lifted 矩阵的谱半径 `rho(A_K)`。
- 绿色标记表示是否满足 Schur 条件。

这张图的核心含义是：拟合误差小不一定代表闭环理论好。高阶多项式或 RBF 可能降低一步预测误差，但同时让闭环矩阵谱半径变大，或者让小增益残差变差。

因此论文中应强调：字典选择不是单纯追求最小验证误差，而是联合考虑：

- Poincare return 验证误差。
- 闭环筛选成功率。
- `rho(A_K) < 1`。
- 小增益裕度是否为正。

这也是为什么很多系统最终选择 `linear` 字典。局部周期轨道附近，低维线性 return 已经足够稳定；盲目增加字典复杂度反而可能破坏采样诊断。

## 补充实验图

补充实验图在 `data/legacy/supplemental/figures/` 中。它们不是展示单条轨迹，而是从统计角度回答“结果是否稳健”。

### 吸引域网格图：`basin_grid_*.png`

已有图：

- `basin_grid_unstable_hopf.png`
- `basin_grid_unstable_hopf_strong.png`
- `basin_grid_unstable_ellipse_skew_shear.png`
- `basin_grid_forced_duffing_hard.png`
- `basin_grid_forced_pendulum.png`
- `basin_grid_rossler_upo.png`
- `basin_grid_rossler_upo_c8.png`
- `basin_grid_sprott_a_upo.png`
- `basin_grid_halvorsen_upo.png`
- `basin_grid_lorenz_upo.png`

对于一维截面系统，图中左边是不同 `xi_1` 初值下的成功/失败线，右边是最终误差。

对于二维截面系统，图中左边是开环成功区域，右边是闭环成功区域：

- 横轴：`xi_1`。
- 纵轴：`xi_2`。
- 颜色 1 表示成功，颜色 0 表示失败。

这类图的意义是展示吸引域。若右图大面积为 1，而左图大面积为 0，说明反馈显著扩大了目标周期轨道的吸引区域。

典型结论：

- `unstable_hopf`、`unstable_hopf_strong`、`unstable_ellipse_skew_shear`：闭环成功区域基本覆盖扫描区，开环失败，说明控制把不稳定周期轨道稳定住了。
- `rossler_upo`、`rossler_upo_c8`：闭环成功区域覆盖扫描区，说明混沌吸引子中的 UPO 可以被局部稳定。
- `sprott_a_upo`：闭环网格成功，但理论小增益采样检查不过，应作为仿真有效例。
- `halvorsen_upo`：只有部分区域成功，是边界例。
- `lorenz_upo`：闭环网格几乎不成功，是失败诊断例。

### 控制饱和图：`control_saturation_*.png`

已有图：

- `control_saturation_closedSuccess.png`
- `control_saturation_closedMedianFinal.png`
- `control_saturation_saturation.png`

这些图的横轴是控制饱和值 `vClip`，纵轴分别是闭环成功率、最终误差中位数、饱和比例。

`control_saturation_closedSuccess.png` 表示控制幅值限制对稳定化成功率的影响。若曲线随着 `vClip` 增大从低成功率上升到 1，说明该系统需要足够控制幅值才能被稳定。

`control_saturation_closedMedianFinal.png` 表示最终截面误差。如果 `vClip` 太小，最终误差可能降不下来；当 `vClip` 足够大后，误差会接近 0。

`control_saturation_saturation.png` 表示控制输入触碰饱和边界的比例。理想情况是：低 `vClip` 时饱和比例较高，随着 `vClip` 增大，饱和比例下降，同时成功率上升。

论文含义：稳定性结论应在给定控制约束下陈述。对强不稳定轨道或混沌 UPO，输入幅值是吸引域大小的重要因素。

### 数据量敏感性图：`data_sensitivity_*.png`

已有图：

- `data_sensitivity_closedSuccess.png`
- `data_sensitivity_valXiRmse.png`
- `data_sensitivity_smallGainMargin.png`
- `data_sensitivity_rhoAK.png`

横轴是每个控制输入下的训练样本数，例如 20、40、80、160、320、640。每条曲线对应一个系统。

`data_sensitivity_closedSuccess.png` 展示数据量对闭环成功率的影响。如果少量数据下成功率已经接近 1，说明局部 Poincare return 模型易于学习。

`data_sensitivity_valXiRmse.png` 展示验证误差随数据量变化。一般来说数据量增加后 RMSE 应更稳定，但不一定严格单调，因为字典选择和控制器选择也会变化。

`data_sensitivity_smallGainMargin.png` 展示有限样本下的小增益诊断值。正值只表示采样检查通过，负值也不能单独判定系统失稳。

`data_sensitivity_rhoAK.png` 展示闭环 lifted 线性部分的谱半径。`rho(A_K) < 1` 是 Schur 稳定的必要核心指标，但不是完整小增益条件；还要看残差项。

典型含义：

- 多数正例在每个控制输入 20 条样本时就成功，并且小增益裕度为正。
- 旧版 `forced_vdp` 的目标点有误。`lorenz_upo` 在已测数据量下仍失败。
- `sprott_a_upo` 闭环成功但小增益裕度为负，说明采样诊断可能较保守，或残差估计过大。

### 训练噪声图：`training_noise_*.png`

已有图：

- `training_noise_closedSuccess.png`
- `training_noise_valXiRmse.png`
- `training_noise_smallGainMargin.png`

横轴是训练数据中的快照噪声强度。这里噪声按局部半径归一化，例如 `0.12` 表示噪声标准差约为 `0.12 * radius`。

`training_noise_closedSuccess.png` 展示带噪声数据重新训练后，闭环是否仍成功。

`training_noise_valXiRmse.png` 展示训练噪声对验证误差的影响。

`training_noise_smallGainMargin.png` 展示噪声对理论裕度的影响。

这类图说明模型识别对数据污染的鲁棒性。当前正例在较高训练噪声下仍保持闭环成功，说明方法不是依赖完全干净的数据。

注意：训练噪声和反馈测量噪声不同。训练噪声影响的是模型拟合；反馈噪声影响的是闭环实时控制输入。后者通常更严格。

### 反馈测量噪声图：`feedback_measurement_noise_*.png`

已有图：

- `feedback_measurement_noise_closedSuccess.png`
- `feedback_measurement_noise_closedMedianFinal.png`
- `feedback_measurement_noise_saturation.png`

横轴是闭环反馈中测量到的截面坐标噪声强度。真实系统仍按真实状态演化，但控制器看到的是带噪声的 `xi`。

`feedback_measurement_noise_closedSuccess.png` 展示测量噪声下闭环成功率。成功率下降表示控制器对截面测量误差敏感。

`feedback_measurement_noise_closedMedianFinal.png` 展示最终误差。即使成功率下降，最终误差曲线也能显示轨迹是轻微偏离还是严重失稳。

`feedback_measurement_noise_saturation.png` 展示噪声是否导致控制输入更频繁触碰饱和边界。

当前结果的含义：

- `forced_duffing_hard`、`forced_pendulum`、`van_der_pol_mu2` 对反馈测量噪声很稳健。
- `rossler_upo`、`rossler_upo_c8` 在中等反馈噪声下仍保持较高成功率。
- 一维不稳定轨道在反馈噪声较大时成功率下降明显，说明局部截面反馈对测量误差比较敏感。
- `forced_vdp` 和 `lorenz_upo` 在零噪声下已经失败，因此噪声图只是确认失败稳定存在。

### 字典消融图：`dictionary_ablation_*.png`

已有图：

- `dictionary_ablation_unstable_hopf.png`
- `dictionary_ablation_unstable_hopf_strong.png`
- `dictionary_ablation_unstable_ellipse_skew_shear.png`
- `dictionary_ablation_forced_duffing_hard.png`
- `dictionary_ablation_forced_vdp.png`
- `dictionary_ablation_rossler_upo_c8.png`
- `dictionary_ablation_sprott_a_upo.png`
- `dictionary_ablation_halvorsen_upo.png`
- `dictionary_ablation_lorenz_upo.png`

每张图有三部分：

1. 验证误差：比较不同字典的一步预测误差。
2. 闭环筛选表现：比较不同字典下短仿真的成功率、逃逸率和饱和率。
3. 理论指标：比较 `rho(A_K)` 和小增益裕度。

这类图用于证明字典选择不是拍脑袋。一个字典如果验证误差小但闭环谱半径大、逃逸多或小增益裕度为负，就不适合作为最终控制器。

论文中可以用这类图支持一个重要观点：SafEDMD 拟合精度、闭环控制效果和采样诊断必须联合评价。单纯追求更复杂字典或更低 RMSE 可能导致闭环不稳定。

## 论文正文建议选图

正文不建议放所有图。推荐正文放 6 到 8 张代表图，其余放附录或补充材料。

建议正文图组：

1. `summary_success.png`：总体成功率。
2. `unstable_hopf_convergence.png` 或 `unstable_ellipse_skew_shear_convergence.png`：不稳定周期轨道被稳定。
3. `forced_duffing_hard_phase.png` 或 `forced_pendulum_phase.png`：二维截面受迫系统周期响应。
4. `rossler_upo_c8_original.png` + `rossler_upo_c8_phase.png`：混沌吸引子中 UPO 的选取和稳定。
5. `lorenz_upo_original.png` + `lorenz_upo_convergence.png`：失败诊断。
6. `data_sensitivity_closedSuccess.png`：数据量鲁棒性。
7. `feedback_measurement_noise_closedSuccess.png`：反馈测量噪声鲁棒性。
8. `basin_grid_rossler_upo_c8.png` 或 `basin_grid_unstable_hopf.png`：吸引域扩大。

如果篇幅有限，正文保留正例图和总图，失败例放附录。但最好至少保留一个失败例，因为它能说明理论条件不是形式化摆设。

## 成功、边界和失败图的判断标准

可以按下面规则解读图像。

成功例通常同时满足：

- `_convergence.png` 中闭环误差下降到接近 0。
- `_phase.png` 中闭环轨迹贴近目标周期轨道。
- `_radius_sweep.png` 中闭环成功率显著高于开环。
- `_dictionary.png` 中最终选择的字典满足 Schur，并且小增益裕度为正。
- 补充实验中数据量、训练噪声、吸引域或饱和扫描表现稳定。

仿真成功但采样裕度为负通常表现为：

- 闭环仿真成功率高。
- `_convergence.png` 和 `_phase.png` 看起来有效。
- 但 `smallGainMargin < 0`。

`sprott_a_upo` 属于这一类。Sprott A 的采样裕度为负，Rossler 的为正。两者都缺少整个邻域上的统一证明。

失败例通常表现为：

- 闭环成功率低或为 0。
- `_convergence.png` 中误差不下降或轨迹逃逸。
- `_phase.png` 中轨迹不能停留在目标轨道附近。
- 小增益裕度为负或残差极大。

`lorenz_upo` 和 `forced_vdp` 属于这一类。它们的意义不是削弱论文，而是说明理论条件有实际筛选作用。

## 和理论章节的对应关系

图像和理论量可以这样对应：

- Poincare 截面误差 `xi_k`：对应 `_convergence.png` 中的 `||xi_k||`。
- 闭环 lifted 线性部分 `A_K`：对应 `_dictionary.png` 和 `data_sensitivity_rhoAK.png` 中的 `rho(A_K)`。
- Schur 条件：对应 `rho(A_K) < 1`。
- 非线性残差和小增益条件：对应 `smallGainMargin`，见 `data_sensitivity_smallGainMargin.png`、`training_noise_smallGainMargin.png` 和结果表。
- 控制输入约束：对应 `_control.png` 和 `control_saturation_*.png`。
- 局部稳定域：对应 `_radius_sweep.png` 和 `basin_grid_*.png`。

因此，论文中的逻辑应是：

1. 通过 SafEDMD 拟合局部 Poincare return。
2. 设计 lifted feedback，使线性闭环部分 Schur。
3. 检查残差小增益条件。
4. 在原非线性系统上仿真验证 `xi_k -> 0`。
5. 用吸引域、噪声、饱和、数据量实验说明结果不是偶然。

这个图像体系已经能支持上述完整证据链。
