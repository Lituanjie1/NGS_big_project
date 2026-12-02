#!/bin/bash

# ==================== 路径配置 ====================
PROJECT_DIR="$HOME/NGS_big_project"
PEAK_DIR="$PROJECT_DIR/result/peaks"
OUT_DIR="$PROJECT_DIR/result/peak_annotation"
mkdir -p "$OUT_DIR"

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

total=${#SAMPLES[@]}
count=0

# ==================== 批量注释 ====================
echo "======================================"
echo "开始 Homer 峰功能注释，共 $total 个样本"
echo "输出目录: $OUT_DIR"
echo "======================================"

for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 正在注释: $sample"

    peak_file="$PEAK_DIR/${sample}_peaks.narrowPeak"
    out_file="$OUT_DIR/${sample}_annotation_detail.txt"

    if [ -f "$out_file" ]; then
        echo "✅ $sample 注释已完成，跳过"
        continue
    fi

    # Homer 峰注释，基于 hg19 参考基因组
    annotatePeaks.pl "$peak_file" hg19 > "$out_file"

    if [ -f "$out_file" ]; then
        echo "✅ $sample 注释完成"
    else
        echo "❌ $sample 注释失败"
    fi
done

# ==================== 基因组分布汇总 ====================
echo ""
echo "======================================"
echo "汇总各样本基因组功能区域分布"
echo "======================================"

summary_file="$OUT_DIR/genomic_distribution_summary.txt"
echo -e "Sample\tPromoter\tExon\tIntron\tIntergenic\t3'UTR\t5'UTR" > "$summary_file"

for sample in "${SAMPLES[@]}"; do
    anno_file="$OUT_DIR/${sample}_annotation_detail.txt"
    if [ ! -f "$anno_file" ]; then continue; fi

    promoter=$(grep -c "promoter" "$anno_file")
    exon=$(grep -c "exon" "$anno_file")
    intron=$(grep -c "intron" "$anno_file")
    intergenic=$(grep -c "Intergenic" "$anno_file")
    utr3=$(grep -c "3' UTR" "$anno_file")
    utr5=$(grep -c "5' UTR" "$anno_file")

    echo -e "$sample\t$promoter\t$exon\t$intron\t$intergenic\t$utr3\t$utr5" >> "$summary_file"
done

echo ""
echo "======================================"
echo "全部注释完成"
echo "详细注释目录: $OUT_DIR"
echo "分布汇总表: $summary_file"
echo "======================================"
