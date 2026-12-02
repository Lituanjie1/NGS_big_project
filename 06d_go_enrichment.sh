#!/bin/bash

PROJECT_DIR="$HOME/NGS_big_project"
DIFF_DIR="$PROJECT_DIR/result/diff_peaks"
ENRICH_DIR="$PROJECT_DIR/result/enrichment"
mkdir -p "$ENRICH_DIR"

# 列号定义（匹配Homer实际输出）
FC_COL=10       # 线性倍数变化 LPS/RPMI
PVAL_COL=11     # 原始显著性p值
FC_THRESHOLD=2  # 等价于log2FC=1
P_THRESHOLD=0.05

for time in 1h 4h 24h; do
    diff_file="$DIFF_DIR/LPS_vs_RPMI_${time}_diff.txt"
    echo "=== 处理 ${time} 时间点 ==="

    # 筛选显著上调峰 (FC≥2 且 p<0.05)，跳过注释行
    awk -v fc="$FC_COL" -v pval="$PVAL_COL" -v fc_cut="$FC_THRESHOLD" -v p_cut="$P_THRESHOLD" \
        '$1 !~ /^#/ && $fc >= fc_cut && $pval < p_cut' \
        "$diff_file" > "$ENRICH_DIR/${time}_up_peaks.txt"

    peak_num=$(wc -l < "$ENRICH_DIR/${time}_up_peaks.txt")
    echo "显著上调峰数量：$peak_num"

    # 峰数量大于20则运行GO富集
    if [ "$peak_num" -gt 20 ]; then
        echo "运行上调峰 GO 功能富集..."
        findGO.pl "$ENRICH_DIR/${time}_up_peaks.txt" human "$ENRICH_DIR/${time}_up_GO" -cpu 4
        echo "✅ ${time} 富集完成"
    else
        echo "⚠️  峰数量过少，跳过富集"
    fi
done

echo ""
echo "全部分析完成，结果目录：$ENRICH_DIR"