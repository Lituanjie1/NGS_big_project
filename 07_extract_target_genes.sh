#!/bin/bash

# 路径配置
PROJECT_DIR="$HOME/NGS_big_project"
ENRICH_DIR="$PROJECT_DIR/result/enrichment"
ANNO_DIR="$PROJECT_DIR/result/diff_peaks_anno"
mkdir -p "$ANNO_DIR"

echo "======================================"
echo "开始提取差异峰靶基因列表"
echo "======================================"

# 循环处理三个时间点
for time in 1h 4h 24h; do
    echo ""
    echo "=== 处理 ${time} 时间点 ==="
    
    peak_file="$ENRICH_DIR/${time}_up_peaks.txt"
    anno_out="$ANNO_DIR/${time}_up_peaks_annotation.txt"
    gene_out="$ENRICH_DIR/${time}_up_target_genes.txt"
    
    # 提取峰的核心位置信息，简化输入文件
    cut -f1-4 "$peak_file" > "$ANNO_DIR/${time}_up_peaks_simple.txt"
    
    # Homer注释，关联靶基因
    annotatePeaks.pl "$ANNO_DIR/${time}_up_peaks_simple.txt" hg19 > "$anno_out"
    
    # 提取第7列基因Symbol，去重、去除空值，保存最终基因列表
    awk 'NR>1 && $16!="" && $16!="NA" {print $16}' "$anno_out" | sort -u > "$gene_out"
    
    gene_num=$(wc -l < "$gene_out")
    echo "✅ ${time} 提取完成，共 ${gene_num} 个靶基因"
    echo "基因列表文件：$gene_out"
done

echo ""
echo "======================================"
echo "全部靶基因提取完成"
echo "结果目录：$ENRICH_DIR"
echo "======================================"
