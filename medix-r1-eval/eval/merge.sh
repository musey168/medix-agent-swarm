#!/bin/bash
# merge.sh - 合并 FSDP 分片 checkpoint 为 HuggingFace 格式
#
# 将 <MEDIX_R1_ROOT>/training/checkpoints/medix-r1_2b_dapo/global_step_600/actor/
# 下的分片权重合并到 huggingface/ 子目录，供 vLLM 加载推理。
#
# 权重与合并脚本来自上游 mbzuai-oryx/MediX-R1，本仓库不携带权重，
# 因此需先把上游仓库 clone 到本地并通过 MEDIX_R1_ROOT 指明位置：
#   git clone https://github.com/mbzuai-oryx/MediX-R1.git
#   MEDIX_R1_ROOT=/path/to/MediX-R1 bash merge.sh
#
# 使用方式: bash merge.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MEDIX_R1_ROOT="${MEDIX_R1_ROOT:-/path/to/MediX-R1}"

if [ ! -d "${MEDIX_R1_ROOT}/training" ]; then
    echo "错误: 找不到上游训练目录 ${MEDIX_R1_ROOT}/training"
    echo "请先 clone https://github.com/mbzuai-oryx/MediX-R1 并设置 MEDIX_R1_ROOT。"
    exit 1
fi

ACTOR_DIR="${MEDIX_R1_ROOT}/training/checkpoints/medix-r1_2b_dapo/global_step_600/actor"
HF_DIR="${ACTOR_DIR}/huggingface"

# 检查是否已经合并过
if ls "$HF_DIR"/*.safetensors 1>/dev/null 2>&1; then
    echo "模型权重已存在于 $HF_DIR，跳过合并。"
    echo "如需重新合并，请先删除 $HF_DIR 下的 .safetensors 文件。"
    exit 0
fi

echo "开始合并模型权重..."
echo "  checkpoint 路径: $ACTOR_DIR"
echo "  输出路径: $HF_DIR"

cd "${MEDIX_R1_ROOT}/training"
python3 scripts/model_merger.py --local_dir "$ACTOR_DIR"

echo ""
echo "合并完成！模型已保存至: $HF_DIR"
