#!/bin/bash

PROJECT_DIR="$HOME/NGS_big_project"
BAM_DIR="$PROJECT_DIR/data/bam"
TAG_DIR="$PROJECT_DIR/result/tag_dirs"
mkdir -p "$TAG_DIR"

SAMPLES=(
    SRR4004043 SRR4004138
    SRR4004146 SRR4004164
    SRR4004131 SRR4004119
    SRR4004139 SRR4004097
    SRR4004053 SRR4004055
    SRR4004090 SRR4004110
)

for sample in "${SAMPLES[@]}"; do
    echo "构建Tag目录: $sample"
    makeTagDirectory "$TAG_DIR/$sample" "$BAM_DIR/${sample}.final.bam" -genome hg19
done

echo "全部Tag目录构建完成，存放于: $TAG_DIR"
