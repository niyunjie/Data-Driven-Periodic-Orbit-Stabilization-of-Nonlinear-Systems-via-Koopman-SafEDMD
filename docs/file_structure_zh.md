# 项目结构与运行入口

[项目首页](../README.md) · [中文导读](overview_zh.md) · [研究简介](research_brief.pdf) · [方法与结果](method.md)

所有路径均以仓库根目录为起点。MATLAB 会在运行时定位 `src/`。在多个研究项目共用的工作区，直接进入本仓库运行即可，避免将其他项目的同名函数一起加入 MATLAB 路径。

## 运行和复核

| 目的 | 入口 | 产物 |
|---|---|---|
| 验证安装与数值行为 | [run_tests](../run_tests.m) | MATLAB 运行 [tests](../tests/) 中的六项测试 |
| 观察 Hopf 的反馈效果 | [run_demo](../run_demo.m) | `output/demo/` 下的原版风格相图、误差图和逐次返回值 |
| 重跑五系统配对实验 | [run_comparison](../run_comparison.m) | `output/comparison/summary.csv` 和 `trials.csv` |
| 运行三个系统的快速筛选 | [run_quick](../run_quick.m) | `output/v2/quick/`，见[快速实验结果](quick_results_summary.md) |
| 提高三个默认系统的采样预算 | [run_full](../run_full.m) | `output/v2/full/` |
| 运行全部 28 个系统的筛选 | [run_rich](../run_rich.m) | `output/v2/rich/`，供补充实验读取 |

筛选脚本可能清空 MATLAB 工作区。配对实验与筛选实验的训练预算、增益选择和成功标准不同，比较时应分别引用。

## 代码

- [src/config](../src/config/) 和 [src/systems](../src/systems/) 定义实验参数、微分方程、目标点和截面。
- [src/data](../src/data/) 检查目标点并采集返回数据。[src/dictionaries](../src/dictionaries/) 和 [src/model](../src/model/) 构造特征、拟合并验证模型。
- [src/control](../src/control/) 设计控制器，执行开闭环仿真与采样诊断。[src/analysis](../src/analysis/) 进行配对比较、数值线性化和补充研究。
- [src/plotting](../src/plotting/) 保留原始 MATLAB 绘图方式。[src/utils](../src/utils/) 提供汇总、统计和文件操作函数。

[experiments/quick](../experiments/quick/) 提供单系统快速入口。[experiments/rich](../experiments/rich/) 按系统族分组，也可以[根据单系统结果重建汇总](../experiments/rich/rebuild_rich_summary.m)。补充实验依赖当前版本的 `run_rich` 输出。

```matlab
run('experiments/quick/run_quick_hopf.m')
% 运行完整筛选后再做字典、输入限幅、吸引域、样本量和噪声实验
run_rich
run('experiments/supplemental/run_supplement_all.m')
```

## 数据和文档

| 位置 | 内容 | 是否随仓库提供 |
|---|---|---|
| [results](../results/) | 本版基准 CSV，含 9,600 条逐次试验记录 | 是 |
| [verification](../verification/) | 核查脚本、径向系统固定增益、界和证明 | 是 |
| [docs/figures](figures/) | 首页与英文简介引用的四张图 | 是 |
| [docs/manuscript](manuscript/) | [中文原稿第 3、4 章](manuscript/dynamic.pdf)与[配套讲解](manuscript/chapter3_4_talk_guide.md) | 是 |
| [docs/archive](archive/) | [历史筛选表](archive/rich_results_summary.md)、[补充实验](archive/supplemental_results_summary.md)和[旧版图解](archive/figure_guide_zh.md) | 是 |
| `data/legacy/` | 原始 28 个模型、图表及补充实验，保留用于历史复核 | 本地归档 |
| `output/` | MATLAB 新运行产生的图像、表格和模型，可重新生成 | 本地生成 |

任何新检出都可以从 [results](../results/) 和 [verification](../verification/) 直接复核。只在对照旧版 MAT 文件时需要本地归档和 `h5py`。执行下列命令使用 Python 3.10 及以上版本的标准库。

```sh
python verification/check_results.py
python verification/verify_radial.py
```
