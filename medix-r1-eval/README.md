# MediX-R1 训练与评测产出

本目录是 [mbzuai-oryx/MediX-R1](https://github.com/mbzuai-oryx/MediX-R1) 训练实战中**本仓库作者自己的产出**，
不含上游代码与模型权重。上游 `training/`（含 `verl`）与 `eval/` 原样保留在其仓库，本目录只收录改过的东西。

## 目录

| 路径 | 内容 |
|---|---|
| `eval/` | 上游 `eval/` 的改造版：把 LLM 裁判从本地 vLLM / OpenRouter 换成本项目 `config.py` 里的 API 模型 |
| `training_report/` | `medix-r1_2b_dapo` 约 600 步训练的指标分析报告与配图 |

## 相对上游 eval/ 改了什么

1. **新增 `--judge_server configapi`**，裁判模型直接读仓库根 `config.py` 的 `LLM_CONFIG`（OpenAI 兼容端点），
   不再需要起第二个 vLLM 实例，也不用 OpenRouter key。
   `--eval_model` 默认改为 `None`，仅在非 `configapi` 模式下生效。
2. **`tasks.yaml` 的 `rad_vqa` 改走本地数据集**：`flaviagiammarino/vqa-rad` → `./datasets_local/vqa-rad`。
   该目录不入库，需自行下载后放到 `eval/datasets_local/vqa-rad`。
3. **`merge.sh` 新增**：把 FSDP 分片 checkpoint 合并成 HF 格式供 vLLM 加载（上游只在文档里描述了流程）。
4. **`eval.sh` 改为跑本地合并后的权重**，只评 `rad_vqa` 单任务、`num_workers 1`、去掉上游的打包提交链路。

## 用法

上游仓库（含权重与 `model_merger.py`）需自行 clone，路径通过环境变量传入：

```bash
git clone https://github.com/mbzuai-oryx/MediX-R1.git

export MEDIX_R1_ROOT=/path/to/MediX-R1

# 仓库根准备好评分模型的 API 配置
cp ../../config.example.py ../../config.py   # 从本目录算起即仓库根

bash merge.sh   # 合并 global_step_600 的 FSDP 分片
bash eval.sh    # 生成 + 评分 + 汇总，结果落在 eval/results/
```

依赖见 `eval/requirements.txt`（需 CUDA 环境跑 vLLM）。`CUDA_VISIBLE_DEVICES` 默认 `4`，按本机实际情况覆盖：

```bash
CUDA_VISIBLE_DEVICES=0 bash eval.sh
```

## 训练分析要点

详见 [`training_report/training_report.md`](training_report/training_report.md)。摘要：

- 2B / DAPO / Qwen3-VL-2B-Instruct，约 600 步，训练稳定，`pg_loss` 收敛到 0 附近未发散。
- **step 200~400 出现策略坍缩趋势**：熵从 ~1.4 跌到 ~0.6，同时响应长度缩短；step 400 后靠 online filtering 与 clip ratio 约束回升到 ~1.4。
  报告指出这个 V 形值得监控——若继续训练需确认坍缩不会重演。