#!/bin/bash

PROJECT_DIR="$HOME/NGS_big_project"
TAG_DIR="$PROJECT_DIR/result/tag_dirs"
DIFF_DIR="$PROJECT_DIR/result/diff_peaks"
MERGED_PEAK="$DIFF_DIR/merged_all_peaks.txt"

# ========== 1h 时间点：LPS(2个重复) vs RPMI(2个重复) ==========
echo "=== 1h 差异峰分析 ==="
getDifferentialPeaks "$MERGED_PEAK" \
    "$TAG_DIR/SRR4004043" "$TAG_DIR/SRR4004138" \
    "$TAG_DIR/SRR4004146" "$TAG_DIR/SRR4004164" \
    hg19 > "$DIFF_DIR/LPS_vs_RPMI_1h_diff.txt"

# ========== 4h 时间点：LPS vs RPMI ==========
echo "=== 4h 差异峰分析 ==="
getDifferentialPeaks "$MERGED_PEAK" \
    "$TAG_DIR/SRR4004131" "$TAG_DIR/SRR4004119" \
    "$TAG_DIR/SRR4004139" "$TAG_DIR/SRR4004097" \
    hg19 > "$DIFF_DIR/LPS_vs_RPMI_4h_diff.txt"

# ========== 24h 时间点：LPS vs RPMI ==========
echo "=== 24h 差异峰分析 ==="
getDifferentialPeaks "$MERGED_PEAK" \
    "$TAG_DIR/SRR4004053" "$TAG_DIR/SRR4004055" \
    "$TAG_DIR/SRR4004090" "$TAG_DIR/SRR4004110" \
    hg19 > "$DIFF_DIR/LPS_vs_RPMI_24h_diff.txt"

echo "全部差异峰分析完成"
echo "结果目录: $DIFF_DIR"
echo ""
echo "各时间点差异峰数量统计（FDR<0.05, |log2FC|>1）："
for time in 1h 4h 24h; do
    file="$DIFF_DIR/LPS_vs_RPMI_${time}_diff.txt"
    if [ ! -f "$file" ]; then continue; fi
    
    total=$(tail -n +2 "$file" | wc -l)
    # log2FC为第7列，FDR为第9列（Homer标准输出列号）
    up=$(tail -n +2 "$file" | awk '$7>1 && $9<0.05' | wc -l)
    down=$(tail -n +2 "$file" | awk '$7<-1 && $9<0.05' | wc -l)
    echo "$time: 总差异峰 $total 个，上调 $up 个，下调 $down 个"
done