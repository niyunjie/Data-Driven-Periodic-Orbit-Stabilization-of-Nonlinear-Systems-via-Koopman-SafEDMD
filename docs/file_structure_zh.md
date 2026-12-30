# 怎么运行和查看结果

[中文导读](overview_zh.md) · [八种策略的推导](method.md) · [28 个系统清单](../results/catalog.csv) · [达标数](../results/followup.csv)

## 一个命令完成全部实验

在 MATLAB 中将当前文件夹设为含有 [run.m](../run.m) 的仓库根目录，输入

```matlab
run
```

入口没有实验模式参数。它会按下表依次执行，从源码和方程生成数据，无需历史模型。全量运行包含 672 次补充重训，可能持续数小时。现场演示可以直接打开[原始相图](figures/phase.png)、[逐次返回](../results/demo.csv)和[配对结果图](figures/followup.png)。

| 顺序 | 内容 | 输出 |
|---|---|---|
| 1 | 单元测试、Hopf 学习和八次返回演示 | `output/demo/` |
| 2 | 28 个目标的坐标、返回时间和方向检查，八策略同初值对照，Thomas 候选单列 | `output/comparison/` |
| 3 | 全部 28 个算例的字典、反馈增益和半径扫描 | `output/v2/rich/` |
| 4 | Hopf、Van der Pol、受迫 Duffing 在小预算和大预算下的复核 | `output/v2/quick/` 和 `output/v2/full/` |
| 5 | 28 例字典消融，10 例吸引域网格，4 例控制饱和，12 例反馈测量噪声 | `output/v2/supplemental/` |
| 6 | 12 例、6 档训练量、8 档训练噪声，每档 4 次重训 | `output/v2/supplemental/` |

## 中断和复核

- `output/status.txt` 记录本次入口到达的阶段。完成全部阶段才写入 `COMPLETE`。若中断，重新输入 `run`。测试、目标检查和汇总会重做，已完成的数值任务从 `output/checkpoints/` 恢复。改动相关数值代码、配置或 MATLAB 版本会使对应的缓存失效。
- 已在 MATLAB R2023b 验证。并行工具箱可用时，程序复用线程池或新建最多 8 个线程。没有并行工具箱时自动串行计算。程序只关闭自己创建的池，退出时恢复搜索路径和随机数状态。
- 当前目录中的 `run.m` 与 MATLAB 自带命令同名。常规 `run('脚本路径.m')` 调用仍在调用者工作区执行。切换项目时只加载需要的项目目录，尤其不要递归添加整个研究工作区。
- 补充实验采用[预设的系统和档位](../src/pipeline/supplementPlan.m)。数据不足 640 个样本时按每档实际可用量截取，表中同时写入 `samplePerControl` 和 `actualPerControl`。反馈测量噪声与训练快照噪声分别统计。

## 如何读表

| 数据 | 用途 |
|---|---|
| [系统参数](../results/catalog.csv) | 每个算例的截面维度、穿越方向上的速度或外部相位速度、实测返回时间、目标误差及实验范围 |
| [后续三组种子](../results/followup.csv) | 每个算例每种策略满分 120。无逃逸并同时满足绝对容差和相对误差条件 |
| [六组种子汇总](../results/comparison.csv) · [53,760 条轨迹](../results/trials.csv) | `system + seed + method` 定位一组，`trial` 定位初值。`reducedCount` 是严格达标数 |
| [168 个字典候选](../results/dictionaries.csv) · [140 组半径扫描](../results/radius.csv) | 每例六个字典、五档初始半径。`selected` 标记入选字典，`selectionSuccess` 来自筛选初值 |
| [28 例筛选](../results/rich.csv) · [小预算](../results/quick.csv) · [大预算](../results/full.csv) | 额外仿真选择字典和增益。这里的 `closedSuccess` 使用绝对阈值，参见[筛选说明](quick_results_summary.md) |

[源码](../src/) 中的 [pipeline](../src/pipeline/) 负责调度、检查点和输出。[系统方程](../src/systems/makeSystem.m)、[返回映射](../src/data/poincareReturn.m)、[主对照](../src/analysis/compareReturnModels.m)、[筛选](../src/analysis/screenSystem.m)和[原版绘图](../src/plotting/plotSystemResults.m)分别维护。[测试](../tests/)随入口自动执行。

随仓库保存的 [results](../results/) 为固定快照。新计算只写 `output/`。[中文论文原稿第 3、4 章](manuscript/dynamic.pdf)和[历史表](archive/rich_results_summary.md)保留原研究背景。`data/legacy/` 是本地历史模型与图表，独立于本版计算。

在仓库根目录用 Python 3.10 及以上的标准库可以另外核查已保存的轨迹、计数和 11 个固定增益的[解析界](../verification/README.md)。

```sh
python verification/check_results.py
python verification/verify_radial.py
```
