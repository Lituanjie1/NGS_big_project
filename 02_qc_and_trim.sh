#!/bin/bash

# ==================== 路径配置 ====================
PROJECT_DIR="$HOME/NGS_big_project"
RAW_FQ_DIR="$PROJECT_DIR/data/raw_fastq"
CLEAN_FQ_DIR="$PROJECT_DIR/data/trimmed_fastq"
QC_RAW_DIR="$PROJECT_DIR/result/qc/raw"
QC_CLEAN_DIR="$PROJECT_DIR/result/qc/clean"

mkdir -p "$CLEAN_FQ_DIR" "$QC_RAW_DIR" "$QC_CLEAN_DIR"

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

# ==================== 第一步：原始数据质控 ====================
echo "======================================"
echo "[步骤 1/3] 原始数据 FastQC 质控"
echo "输出目录: $QC_RAW_DIR"
echo "======================================"

count=0
for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 原始质控: $sample"

    if [ -f "$QC_RAW_DIR/${sample}_fastqc.html" ]; then
        echo "✅ $sample 原始质控已完成，跳过"
        continue
    fi

    fastqc --outdir "$QC_RAW_DIR" "$RAW_FQ_DIR/${sample}.fastq.gz"
done

echo ""
echo "======================================"
echo "[步骤 1/3] 原始质控完成"
echo "======================================"

# ==================== 第二步：Trimmomatic 质量修剪 ====================
echo ""
echo "======================================"
echo "[步骤 2/3] Trimmomatic 质量修剪"
echo "输出目录: $CLEAN_FQ_DIR"
echo "======================================"

count=0
for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 正在修剪: $sample"

    if [ -f "$CLEAN_FQ_DIR/${sample}_clean.fastq.gz" ]; then
        echo "✅ $sample 修剪文件已存在，跳过"
        continue
    fi

    trimmomatic SE -threads 8 \
        "$RAW_FQ_DIR/${sample}.fastq.gz" \
        "$CLEAN_FQ_DIR/${sample}_clean.fastq.gz" \
        SLIDINGWINDOW:4:20 \
        LEADING:3 \
        TRAILING:3 \
        MINLEN:30


    if [ -f "$CLEAN_FQ_DIR/${sample}_clean.fastq.gz" ]; then
        echo "✅ $sample 修剪完成"
    else
        echo "❌ $sample 修剪失败"
    fi
done

echo ""
echo "======================================"
echo "[步骤 2/3] 全部修剪完成"
echo "======================================"

# ==================== 第三步：修剪后质控复检 ====================
echo ""
echo "======================================"
echo "[步骤 3/3] 修剪后数据 FastQC 复检"
echo "输出目录: $QC_CLEAN_DIR"
echo "======================================"

count=0
for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 修剪后质控: $sample"

    if [ -f "$QC_CLEAN_DIR/${sample}_clean_fastqc.html" ]; then
        echo "✅ $sample 修剪后质控已完成，跳过"
        continue
    fi

    fastqc --outdir "$QC_CLEAN_DIR" "$CLEAN_FQ_DIR/${sample}_clean.fastq.gz"
done

echo ""
echo "======================================"
echo "全部质控与修剪流程执行完毕"
echo "原始质控报告: $QC_RAW_DIR"
echo "清洁数据目录: $CLEAN_FQ_DIR"
echo "修剪后质控报告: $QC_CLEAN_DIR"
echo "======================================"