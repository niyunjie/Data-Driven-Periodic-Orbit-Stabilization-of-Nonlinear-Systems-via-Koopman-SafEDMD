# Rich 主实验结果总结

> **原版资料**　本文对应旧版实验（代码 `6688efa`）。本轮结果见[中文导读](../overview_zh.md)和[配对实验](../method.md)。旧模型和配图仅在本地 `data/legacy/` 保存。新筛选结果写入 `output/v2/`。有限采样得到的小增益裕度只用于诊断。
>
> **目标点修正**　旧 `forced_vdp` 参考点的零输入返回偏差约为 2.443，旧表对应行不能用于评价稳定化。修正后的独立对照中，八种策略各为 0/120。

本文件是 `data/legacy/rich/` 主实验结果的中文总结。已根据 `data/legacy/rich/results_summary_all.csv` 检查各类别数量和关键指标，当前总表与已保存的 per-system `.mat` 结果口径一致。

## 运行入口

当前脚本按实验类别运行和重建新结果，配置与这份历史记录存在差异。

- `experiments/rich/run_rich_unstable_cycles.m`
- `experiments/rich/run_rich_classical.m`
- `experiments/rich/run_rich_forced.m`
- `experiments/rich/run_rich_chaotic.m`
- `experiments/rich/run_rich_chaotic_extra.m`
- `experiments/rich/run_rich_more.m`
- `experiments/rich/rebuild_rich_summary.m`

主要结果文件：

- `data/legacy/rich/results_summary_all.csv`
- `data/legacy/rich/*_result.mat`
- `data/legacy/rich/tables/radius_sweep_all.csv`
- `data/legacy/rich/figures/summary_success.png`
- `data/legacy/rich/figures/summary_success_by_category.png`

## 实验分类

当前 rich 主实验共有 28 个系统。

| 类别 | 系统数 | 作用 |
|---|---:|---|
| `unstable_cycles` | 11 | 主证据：开环不稳定周期轨道被 Poincare-SafEDMD 反馈稳定 |
| `classical_oscillators` | 5 | 标准自激振子适用性检查，目标极限环开环已稳定 |
| `forced_response` | 5 | 周期受迫系统的二维 stroboscopic 截面实验 |
| `chaotic_upo` | 7 | 混沌吸引子中的不稳定周期轨道实验，包括正例、边界例和失败例 |

## 总体结论

可以按三类理解当前结果。

闭环仿真成功且采样裕度为正的系统如下。

- 11 个 `unstable_cycles` 系统全部成功。
- 5 个 `classical_oscillators` 系统全部成功。
- 4 个 `forced_response` 系统成功：`forced_duffing`、`forced_duffing_hard`、`forced_duffing_soft`、`forced_pendulum`。
- 4 个 Rossler 系列混沌 UPO 成功：`rossler_upo`、`rossler_upo_c6`、`rossler_upo_c8`、`rossler_upo_a15`。

以下系统闭环仿真成功，采样裕度为负。

- `sprott_a_upo`：闭环仿真成功率为 1，但小增益裕度为负，因此未通过采样检查。

边界或失败诊断：

- `halvorsen_upo`：闭环成功率约 0.529，小增益裕度为负，是部分成功/挑战例。
- `lorenz_upo`：当前局部单输入模型不能稳定目标 UPO，是失败诊断例。
- `forced_vdp` 的参考点无效，旧谱半径不可用于分析目标轨道。

## 不稳定周期轨道主结果

`unstable_cycles` 是最强的主证据。全部 11 个系统满足开环成功率 0、闭环成功率 1、`rho(A_K) < 1`、小增益裕度为正。

| 系统名 | 开环成功率 | 闭环成功率 | `rho(A_K)` | 小增益裕度 |
|---|---:|---:|---:|---:|
| `unstable_hopf` | 0.00 | 1.00 | 0.3502 | 77.3660 |
| `unstable_hopf_shear` | 0.00 | 1.00 | 0.1651 | 54.7539 |
| `unstable_hopf_fast` | 0.00 | 1.00 | 0.2687 | 50.8780 |
| `unstable_hopf_slow` | 0.00 | 1.00 | 0.2978 | 70.9221 |
| `unstable_hopf_strong` | 0.00 | 1.00 | 0.0349 | 72.0507 |
| `unstable_hopf_reverse_shear` | 0.00 | 1.00 | 0.2174 | 56.5989 |
| `unstable_ellipse` | 0.00 | 1.00 | 0.1920 | 83.6731 |
| `unstable_ellipse_shear` | 0.00 | 1.00 | 0.2278 | 70.6189 |
| `unstable_ellipse_flat` | 0.00 | 1.00 | 0.2371 | 74.6476 |
| `unstable_ellipse_skew` | 0.00 | 1.00 | 0.1956 | 80.8399 |
| `unstable_ellipse_skew_shear` | 0.00 | 1.00 | 0.2387 | 77.2395 |

这一组可以作为论文第 5 章的核心表格。它直接说明：在一系列开环不稳定周期轨道上，反馈控制使 Poincare 截面误差收敛，并且满足采样诊断。

详细说明见 [unstable_cycles_notes.md](unstable_cycles_notes.md)。

## 经典自激振子结果

`classical_oscillators` 类不是主难例，因为目标极限环开环已稳定。它的作用是验证流程在标准非线性振子上表现一致。

| 系统名 | 开环成功率 | 闭环成功率 | `rho(A_K)` | 小增益裕度 |
|---|---:|---:|---:|---:|
| `van_der_pol` | 1.00 | 1.00 | 0.0010 | 44.9999 |
| `van_der_pol_mu05` | 1.00 | 1.00 | 0.0365 | 44.9302 |
| `van_der_pol_mu2` | 1.00 | 1.00 | 8.94e-09 | 45.0000 |
| `rayleigh` | 1.00 | 1.00 | 0.0008 | 45.0000 |
| `rayleigh_mu2` | 1.00 | 1.00 | 2.66e-08 | 45.0000 |

这组结果说明：控制器不会破坏已有稳定极限环，并且在不同非线性强度的 Van der Pol/Rayleigh 振子上保持稳定。

详细说明见 [classical_oscillators_notes.md](classical_oscillators_notes.md)。

## 受迫周期响应结果

`forced_response` 类检验二维 stroboscopic 截面的情况。前四个系统是正例，`forced_vdp` 是失败诊断。

| 系统名 | 开环成功率 | 闭环成功率 | `rho(A_K)` | 小增益裕度 | 解释 |
|---|---:|---:|---:|---:|---|
| `forced_duffing` | 1.00 | 1.00 | 0.2453 | 48.2502 | 正例 |
| `forced_duffing_hard` | 1.00 | 1.00 | 0.1737 | 27.3663 | 正例 |
| `forced_duffing_soft` | 1.00 | 1.00 | 0.2362 | 15.0443 | 正例 |
| `forced_pendulum` | 1.00 | 1.00 | 0.2367 | 62.7568 | 正例 |
| `forced_vdp` | 0.00 | 0.00 | 9.5503 | -Inf | 失败诊断 |

前四个系统说明方法可以用于周期受迫系统的固定相位截面；`forced_vdp` 的旧参考点并非固定点，旧指标仅留档。

详细说明见 [forced_response_notes.md](forced_response_notes.md)。

## 混沌 UPO 结果

`chaotic_upo` 类是高级测试。Rossler 参数族是推荐写入论文的混沌 UPO 正例。

| 系统名 | 开环成功率 | 闭环成功率 | `rho(A_K)` | 小增益裕度 | 解释 |
|---|---:|---:|---:|---:|---|
| `rossler_upo` | 0.0000 | 1.0000 | 0.2434 | 76.3242 | 采样裕度为正的仿真正例 |
| `rossler_upo_c6` | 0.0000 | 1.0000 | 0.2552 | 83.6463 | 采样裕度为正的仿真正例 |
| `rossler_upo_c8` | 0.0000 | 1.0000 | 0.0074 | 98.7023 | 采样裕度为正的仿真正例 |
| `rossler_upo_a15` | 0.0000 | 1.0000 | 0.1725 | 88.0414 | 采样裕度为正的仿真正例 |
| `sprott_a_upo` | 0.6875 | 1.0000 | 0.2570 | -416.7197 | 仿真成功但采样裕度为负 |
| `halvorsen_upo` | 0.0000 | 0.5292 | 0.0882 | -863.3846 | 部分成功/挑战例 |
| `lorenz_upo` | 0.0000 | 0.0000 | 0.2756 | -7.23e8 | 失败诊断 |

Rossler 系列支持“混沌吸引子中的局部 UPO 可以被稳定”这一论断。Lorenz、Halvorsen 和 Sprott 需要谨慎解释：它们不推翻理论，而是说明当前局部模型和残差界没有满足理论假设。

详细说明见 [chaotic_upo_notes.md](chaotic_upo_notes.md)。

## 图像说明

每个系统的主图位于：

- `data/legacy/rich/figures/<category>/`

每个系统通常有：

- `*_original.png`：原系统几何、目标周期轨道或 UPO、代表性开环行为。
- `*_convergence.png`：Poincare 截面误差中位数，开环与闭环对比。
- `*_phase.png`：目标轨道和代表性闭环轨迹或截面返回点。
- `*_control.png`：闭环控制输入中位数和四分位区间。
- `*_radius_sweep.png`：不同初始半径下的开环/闭环成功率。
- `*_dictionary.png`：不同字典的验证误差、筛选成功率和 `rho(A_K)`。

更详细的读图说明见 [figure_guide_zh.md](figure_guide_zh.md)。

## 论文写法建议

建议第 5 章按以下顺序组织：

1. 先用 `unstable_hopf` 展示最干净的从开环不稳定到闭环稳定。
2. 用 `unstable_hopf_shear`、`unstable_ellipse_skew`、`unstable_ellipse_skew_shear` 说明方法不依赖圆形轨道或简单返回几何。
3. 给出 11 个 `unstable_cycles` 系统总表，作为主统计证据。
4. 用 `forced_duffing_hard` 或 `forced_pendulum` 说明二维 stroboscopic 截面也可处理。
5. 用 Rossler 参数族作为混沌 UPO 正例。
6. 把 `sprott_a_upo` 写成仿真成功但采样裕度为负的边界例。
7. 把 `lorenz_upo`、`halvorsen_upo`、`forced_vdp` 放入局限性讨论。
8. 用字典消融图说明：选择字典不能只看预测 RMSE，还必须看 Schur 条件、闭环筛选和小增益裕度。

这样的结构能清楚区分采样裕度为正的仿真正例、仿真正例和失败诊断例，避免把所有系统混在一起造成结论过强。
