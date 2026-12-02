#!/bin/bash

PROJECT_DIR="$HOME/NGS_big_project"
PEAK_DIR="$PROJECT_DIR/result/peaks"
DIFF_DIR="$PROJECT_DIR/result/diff_peaks"
mkdir -p "$DIFF_DIR"

echo "开始合并所有样本的峰..."

# 直接传入全部12个峰文件，重叠区域自动合并
mergePeaks \
  "$PEAK_DIR/SRR4004043_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004138_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004146_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004164_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004131_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004119_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004139_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004097_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004053_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004055_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004090_peaks.narrowPeak" \
  "$PEAK_DIR/SRR4004110_peaks.narrowPeak" \
  > "$DIFF_DIR/merged_all_peaks.txt"

echo "合并完成，合并后总峰数："
wc -l "$DIFF_DIR/merged_all_peaks.txt"