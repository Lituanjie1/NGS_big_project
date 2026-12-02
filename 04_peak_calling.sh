#!/bin/bash

# ==================== 路径与基础配置 ====================
PROJECT_DIR="$HOME/NGS_big_project"
BAM_DIR="$PROJECT_DIR/data/bam"
PEAK_DIR="$PROJECT_DIR/result/peaks"
LOG_DIR="$PROJECT_DIR/log"
LOG_FILE="$LOG_DIR/04_peak_calling.log"

mkdir -p "$PEAK_DIR" "$LOG_DIR"
> "$LOG_FILE"

format_time() {
    local total_sec=$1
    local mins=$(( total_sec / 60 ))
    local secs=$(( total_sec % 60 ))
    echo "${mins}分${secs}秒"
}

# ==================== 样本列表 ====================
SAMPLES=(
    SRR4004043
    SRR4004138
    SRR4004146
    SRR4004164
    SRR4004131
    SRR4004119
    SRR4004139
    SRR4004097
    SRR4004053
    SRR4004055
    SRR4004090
    SRR4004110
)

# ==================== MACS2 峰鉴定 ====================
echo "======================================"
echo "开始 MACS2 峰鉴定（H3K27ac 窄峰模式，无Input对照）"
echo "日志路径: $LOG_FILE"
echo "======================================"

step_start=$SECONDS

for sample in "${SAMPLES[@]}"; do
    chip_bam="$BAM_DIR/${sample}.final.bam"
    output_prefix="$PEAK_DIR/${sample}"

    if [ -f "${output_prefix}_peaks.narrowPeak" ]; then
        echo "✅ $sample 峰鉴定已完成，跳过"
        continue
    fi

    if [ ! -f "$chip_bam" ]; then
        echo "⚠️  警告: 未找到 $sample BAM文件，跳过"
        echo "[$sample] 文件不存在: $chip_bam" >> "$LOG_FILE"
        continue
    fi

    echo "  处理中: $sample"
    macs2 callpeak \
        -t "$chip_bam" \
        -f BAM \
        -g hs \
        -n "$sample" \
        -q 0.05 \
        --outdir "$PEAK_DIR" >> "$LOG_FILE" 2>&1

    if [ $? -eq 0 ]; then
        echo "✅ $sample 峰鉴定完成"
    else
        echo "❌ $sample 峰鉴定失败"
    fi
done

step_cost=$(( SECONDS - step_start ))
echo ""
echo "======================================"
echo "峰鉴定全部完成"
echo "总耗时: $(format_time $step_cost)"
echo "======================================"

# ==================== 结果统计 ====================
echo -e "\n--- 各样本 Peak 数量统计 ---"
for sample in "${SAMPLES[@]}"; do
    peak_file="$PEAK_DIR/${sample}_peaks.narrowPeak"
    if [ -f "$peak_file" ]; then
        count=$(wc -l < "$peak_file")
        echo "$sample: $count 个峰"
    fi
done

echo ""
echo "峰文件目录: $PEAK_DIR"
echo "详细日志: $LOG_FILE"
