#!/bin/bash

# ==================== 路径与基础配置 ====================
PROJECT_DIR="$HOME/NGS_big_project"
TRIMMED_DIR="$PROJECT_DIR/data/trimmed_fastq"
BAM_DIR="$PROJECT_DIR/data/bam"
LOG_DIR="$PROJECT_DIR/log"
LOG_FILE="$LOG_DIR/03_alignment_and_bam_process.log"

BOWTIE2_INDEX="$PROJECT_DIR/data/reference/hg19"
THREADS=8

mkdir -p "$BAM_DIR" "$LOG_DIR"
> "$LOG_FILE"

format_time() {
    local total_sec=$1
    local mins=$(( total_sec / 60 ))
    local secs=$(( total_sec % 60 ))
    echo "${mins}分${secs}秒"
}

# ==================== 样本列表（全部为单端测序） ====================
SE_SAMPLES=(
    # LPS 1h 组
    SRR4004043
    SRR4004138
    # RPMI 1h 对照组
    SRR4004146
    SRR4004164
    # LPS 4h 组
    SRR4004131
    SRR4004119
    # RPMI 4h 对照组
    SRR4004139
    SRR4004097
    # LPS 24h 组
    SRR4004053
    SRR4004055
    # RPMI 24h 对照组
    SRR4004090
    SRR4004110
)

# ==================== 步骤1：基因组比对 + 排序BAM ====================
echo "======================================"
echo "[步骤 1/4] 基因组比对并生成排序BAM"
echo "日志路径: $LOG_FILE"
echo "======================================"

step1_start=$SECONDS

for sample in "${SE_SAMPLES[@]}"; do
    echo ""
    echo "正在比对: $sample"

    sorted_bam="$BAM_DIR/${sample}.sorted.bam"
    if [ -f "$sorted_bam" ]; then
        echo "✅ $sample 排序BAM已存在，跳过"
        continue
    fi

    bowtie2 -p $THREADS -x "$BOWTIE2_INDEX" \
        -U "$TRIMMED_DIR/${sample}_clean.fastq.gz" \
        2>> "$LOG_FILE" \
        | samtools sort -@ $THREADS -o "$sorted_bam" -

    if [ -f "$sorted_bam" ]; then
        echo "✅ $sample 比对排序完成"
    else
        echo "❌ $sample 比对失败"
    fi
done

step1_cost=$(( SECONDS - step1_start ))
echo ""
echo "======================================"
echo "[步骤 1/4] 比对排序完成"
echo "总耗时: $(format_time $step1_cost)"
echo "======================================"

# ==================== 步骤2：去除PCR重复 ====================
echo ""
echo "======================================"
echo "[步骤 2/4] 去除PCR重复"
echo "======================================"

step2_start=$SECONDS

for sample in "${SE_SAMPLES[@]}"; do
    echo ""
    echo "正在去重: $sample"

    dedup_bam="$BAM_DIR/${sample}.dedup.bam"
    sorted_bam="$BAM_DIR/${sample}.sorted.bam"

    if [ -f "$dedup_bam" ]; then
        echo "✅ $sample 去重BAM已存在，跳过"
        continue
    fi

    if [ ! -f "$sorted_bam" ]; then
        echo "⚠️  未找到排序BAM，跳过"
        continue
    fi

    samtools sort -n -@ $THREADS "$sorted_bam" \
        | samtools fixmate -m - - \
        | samtools sort -@ $THREADS - \
        | samtools markdup -r - "$dedup_bam" >> "$LOG_FILE" 2>&1

    if [ -f "$dedup_bam" ]; then
        rm -f "$sorted_bam"
        echo "✅ $sample 去重完成"
    else
        echo "❌ $sample 去重失败"
    fi
done

step2_cost=$(( SECONDS - step2_start ))
echo ""
echo "======================================"
echo "[步骤 2/4] PCR去重完成"
echo "总耗时: $(format_time $step2_cost)"
echo "======================================"

# ==================== 步骤3：质量过滤 + 去除线粒体 ====================
echo ""
echo "======================================"
echo "[步骤 3/4] 质量过滤(q30) + 去除线粒体序列"
echo "======================================"

step3_start=$SECONDS

for sample in "${SE_SAMPLES[@]}"; do
    echo ""
    echo "正在过滤: $sample"

    final_bam="$BAM_DIR/${sample}.final.bam"
    dedup_bam="$BAM_DIR/${sample}.dedup.bam"

    if [ -f "$final_bam" ]; then
        echo "✅ $sample 最终BAM已存在，跳过"
        continue
    fi

    if [ ! -f "$dedup_bam" ]; then
        echo "⚠️  未找到去重BAM，跳过"
        continue
    fi

    # 过滤mapping quality ≥ 30，排除chrM线粒体
    samtools index "$dedup_bam" >> "$LOG_FILE" 2>&1
    samtools idxstats "$dedup_bam" 2>/dev/null \
        | cut -f1 \
        | grep -v chrM \
        | grep -v '*' \
        | xargs samtools view -@ $THREADS -b -q 30 "$dedup_bam" > "$final_bam"

    if [ -f "$final_bam" ]; then
        rm -f "$dedup_bam" "${dedup_bam}.bai"
        echo "✅ $sample 过滤完成"
    else
        echo "❌ $sample 过滤失败"
    fi
done

step3_cost=$(( SECONDS - step3_start ))
echo ""
echo "======================================"
echo "[步骤 3/4] 过滤完成"
echo "总耗时: $(format_time $step3_cost)"
echo "======================================"

# ==================== 步骤4：最终BAM建索引 ====================
echo ""
echo "======================================"
echo "[步骤 4/4] 为最终BAM建立索引"
echo "======================================"

step4_start=$SECONDS

for sample in "${SE_SAMPLES[@]}"; do
    final_bam="$BAM_DIR/${sample}.final.bam"
    if [ -f "$final_bam" ] && [ ! -f "${final_bam}.bai" ]; then
        samtools index "$final_bam"
    fi
done

step4_cost=$(( SECONDS - step4_start ))
echo ""
echo "======================================"
echo "[步骤 4/4] 索引建立完成"
echo "总耗时: $(format_time $step4_cost)"
echo "======================================"

# ==================== 结果统计 ====================
echo ""
echo "======================================"
echo "全部流程执行完毕"
echo "最终BAM目录: $BAM_DIR"
echo "详细日志: $LOG_FILE"
echo ""
echo "--- 各样本比对率统计 ---"
grep "overall alignment rate" "$LOG_FILE"
echo "======================================"