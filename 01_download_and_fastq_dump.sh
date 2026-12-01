#!/bin/bash

# ==================== 基础路径配置 ====================
PROJECT_DIR="$HOME/NGS_big_project"
SRA_DIR="$PROJECT_DIR/data/raw_sra"
RAW_FQ_DIR="$PROJECT_DIR/data/raw_fastq"
mkdir -p "$SRA_DIR" "$RAW_FQ_DIR"

# ==================== 待下载样本列表 ====================
SAMPLES=(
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

# ==================== 第一步：批量下载 SRA 文件 ====================
echo "======================================"
echo "[步骤 1/2] 开始下载 SRA 原始文件，共 ${#SAMPLES[@]} 个样本"
echo "存放目录: $SRA_DIR"
echo "======================================"

total=${#SAMPLES[@]}
count=0

cd "$SRA_DIR"
for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 正在下载: $sample"
    
    prefetch "$sample"

    if [ -d "$sample" ] || [ -f "${sample}.sra" ]; then
        echo "✅ $sample 下载完成"
    else
        echo "❌ $sample 下载失败"
    fi
done

echo ""
echo "======================================"
echo "[步骤 1/2] SRA 下载完成"
echo "======================================"

# ==================== 第二步：批量转换为 fastq.gz ====================
echo ""
echo "======================================"
echo "[步骤 2/2] 开始将 SRA 转换为 fastq.gz"
echo "输出目录: $RAW_FQ_DIR"
echo "======================================"

count=0
for sample in "${SAMPLES[@]}"; do
    count=$(( count + 1 ))
    echo ""
    echo "[$count/$total] 正在转换: $sample"

    # 已存在压缩文件则跳过
    if [ -f "$RAW_FQ_DIR/${sample}.fastq.gz" ]; then
        echo "✅ $sample 已存在，跳过转换"
        continue
    fi

    # 自动查找sra文件位置
    sra_file=""
    if [ -f "$SRA_DIR/$sample/${sample}.sra" ]; then
        sra_file="$SRA_DIR/$sample/${sample}.sra"
    elif [ -f "$SRA_DIR/${sample}.sra" ]; then
        sra_file="$SRA_DIR/${sample}.sra"
    fi

    if [ -z "$sra_file" ]; then
        echo "⚠️  未找到 $sample 的 SRA 文件，跳过转换"
        continue
    fi

    # 第一步：转换为纯文本fastq
    fasterq-dump --outdir "$RAW_FQ_DIR" "$sra_file"

    if [ -f "$RAW_FQ_DIR/${sample}.fastq" ]; then
        # 第二步：压缩为gz格式
        gzip "$RAW_FQ_DIR/${sample}.fastq"
        echo "✅ $sample 转换并压缩完成"
    else
        echo "❌ $sample 转换失败"
    fi
done

echo ""
echo "======================================"
echo "[步骤 2/2] 全部转换完成"
echo "最终 fastq 目录: $RAW_FQ_DIR"
echo "======================================"