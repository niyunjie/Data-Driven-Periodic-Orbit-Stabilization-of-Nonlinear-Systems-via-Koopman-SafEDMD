# 项目文件结构说明

> **原版资料**　本文对应旧版实验（代码 `6688efa`）。本轮结果见[中文导读](overview_zh.md)和[配对实验](method.md)。旧路径仅用于查档，新筛选结果写入 `output/v2/`。有限采样得到的小增益裕度只用于诊断。

这个目录现在按“实验入口、核心源码、结果输出、论文说明”四层组织。旧的 `src/studies` 和 `experiments/studies` 已经删除；后续补充实验统一沿用 `src/analysis` 和 `experiments/run_supplement_*.m`。

## 顶层文件

- `dynamic.pdf`：你的论文原文。
- `run_quick.m`：快速验证入口，样本量和系统数量较小，适合检查代码是否能跑通。
- `run_rich.m`：主要 rich 实验入口，覆盖当前系统列表。
- `run_full.m`：更大规模入口，使用同一条主流程，但样本量更大。
- `README.md`：英文简要说明和入口索引。

## experiments

`experiments/` 只放可直接运行的 MATLAB 脚本，不放底层函数。

主实验脚本：

- `run_rich_unstable_cycles.m`：不稳定极限环/不稳定周期轨道类。
- `run_rich_classical.m`：Van der Pol、Rayleigh 等经典振子。
- `run_rich_forced.m`：受迫系统的周期响应。
- `run_rich_chaotic.m`：混沌吸引子中的不稳定周期轨道。
- `run_rich_chaotic_extra.m`：额外混沌例子。
- `run_rich_more.m`：补跑新增 rich 系统。
- `rebuild_rich_summary.m`：根据已保存的 `.mat` 结果重建 rich 总表。

补充实验脚本：

- `run_supplement_all.m`：补充实验总入口。
- `run_supplement_dictionary_ablation.m`：字典函数消融，比较不同字典的验证误差、闭环筛选结果和理论裕度。
- `run_supplement_saturation.m`：控制输入饱和阈值扫描。
- `run_supplement_basin_grid.m`：截面坐标上的吸引域网格扫描。
- `run_supplement_data_sensitivity.m`：训练数据量敏感性。
- `run_supplement_noise.m`：训练数据噪声和反馈测量噪声鲁棒性。

快速单系统脚本：

- `run_quick_hopf.m`
- `run_quick_duffing.m`
- `run_quick_vanderpol.m`

## src

`src/` 只放被实验脚本调用的函数。现在保留的目录如下。

- `src/config/`：统一配置，例如 quick/rich/full 的样本数、增益扫描、ODE 精度、控制饱和等。
- `src/systems/`：所有动力系统定义、目标周期轨道/UPO 搜索、Poincare 截面、坐标映射。
- `src/data/`：采样训练/验证数据，计算 Poincare return，ODE 积分和事件截面。
- `src/dictionaries/`：字典候选、字典构造、lift 函数、RBF 特征。
- `src/model/`：SafEDMD/Poincare return 模型拟合、预测和验证。
- `src/control/`：反馈控制器设计、增益筛选、Schur 与小增益理论检查、开闭环仿真。
- `src/analysis/`：补充实验工具，包括重拟合、子采样、加噪声、测量噪声闭环、吸引域扫描和补充图表。
- `src/plotting/`：主实验图像绘制。
- `src/utils/`：通用小工具，例如目录创建、谱半径、汇总表重建。

不再保留的目录：

- `src/studies/`：旧版补充实验函数，已由 `src/analysis/` 取代。
- `experiments/studies/`：旧版补充实验入口，已由 `experiments/run_supplement_*.m` 取代。

## output

`output/` 是自动生成结果目录，可以重复生成。

- `output/quick/`：快速实验结果。
- `output/rich/`：rich 主实验结果，包括每个系统的 `_result.mat`、总表和主图。
- `output/supplemental/`：补充实验结果。
- `output/supplemental/tables/`：补充实验 CSV 表。
- `output/supplemental/figures/`：补充实验图。

目前补充实验会生成这些核心表：

- `dictionary_ablation.csv`
- `control_saturation.csv`
- `basin_grid_summary.csv`
- `data_sensitivity.csv`
- `training_noise.csv`
- `feedback_measurement_noise.csv`

## docs

`docs/` 放中文说明、实验解读和论文可用结论。

- `system_catalog_zh.md`：当前包含的系统目录和每类系统说明。
- `rich_results_summary.md`：rich 主实验结果总结。
- `unstable_cycles_notes.md`：不稳定周期轨道类别说明，是主理论验证类别。
- `classical_oscillators_notes.md`：Van der Pol 和 Rayleigh 等经典振子类别说明。
- `forced_response_notes.md`：受迫 Duffing、受迫摆、受迫 VDP 等周期受迫系统说明。
- `supplemental_results_summary.md`：补充实验结果总结，包括数据量、噪声、字典、饱和、吸引域。
- `figure_guide_zh.md`：所有主实验图和补充实验图的读图方法、图像含义和论文使用建议。
- `chaotic_upo_notes.md`：混沌 UPO 实验说明和 Lorenz/Rossler 等现象解释。
- `quick_results_summary.md`：quick 实验结果总结。
- `file_structure_zh.md`：本文档。

## 推荐扩展规则

新增动力系统时，优先改 `src/systems/makeSystem.m`，然后在 `src/config/defaultConfig.m` 的 rich 列表中加入系统名。

新增主实验类别时，把可运行脚本放在 `experiments/run_rich_*.m`，底层函数仍放在 `src/` 的对应目录。

新增鲁棒性、敏感性、诊断类实验时，把入口脚本命名为 `experiments/run_supplement_*.m`，底层公共函数放在 `src/analysis/`。

不要再创建 `src/studies` 或 `experiments/studies`，避免两套补充实验接口并存。
