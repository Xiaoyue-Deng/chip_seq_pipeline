#!/bin/bash

#SBATCH --job-name=Peak_Counting_
#SBATCH --output=/storage/homefs/xd22m086/z_output/Peak_Counting_%j.log
#SBATCH --error=/storage/homefs/xd22m086/z_error/Peak_Counting_%j.err
#SBATCH --time=10:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=60GB
#SBATCH --mail-user=xiaoyue.deng@students.unibe.ch
#SBATCH --mail-type=end
#SBATCH --nodes=1
#SBATCH --account=gratis


module load Anaconda3
eval "$(conda shell.bash hook)"
conda activate dbmr

module load BEDTools/2.30.0-GCC-10.3.0
module load SAMtools/1.13-GCC-10.3.0
module load Subread/2.0.3-GCC-10.3.0

PEAK_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/peaks_macs2"
BAM_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/aligned_bam"
OUTPUT_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/counts"
UNION_PEAKS="$OUTPUT_DIR/union_peaks.bed"
COUNT_MATRIX="$OUTPUT_DIR/H3K4me3_counts.txt"

mkdir -p $OUTPUT_DIR

# 1. 生成 Union Peaks
echo "-> Generating Union Peak Set..."
# 收集 D1, D2, D4 的 narrowPeak 文件
PEAK_FILES=$(ls $PEAK_DIR/*_C1q_vs_RPMI_peaks.narrowPeak)

# 合并所有 peak，仅保留 chrom, start, end，然后排序并合并重叠区域
cat $PEAK_FILES | awk 'BEGIN {OFS="\t"} {print $1, $2, $3}' | sort -k1,1 -k2,2n | bedtools merge -i stdin > $UNION_PEAKS

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to create union peak set."
    exit 1
fi

# 2. 准备 BAM 文件列表 (只包含 D1, D2, D4 的已就绪样本)
# BEDTools multicov 接受空格分隔的 BAM 文件路径
BAM_LIST_STRING="$BAM_DIR/SRR29666672.dedup.bam $BAM_DIR/SRR29666673.dedup.bam $BAM_DIR/SRR29666674.dedup.bam $BAM_DIR/SRR29666675.dedup.bam $BAM_DIR/SRR29666678.dedup.bam $BAM_DIR/SRR29666679.dedup.bam"

# 3. 使用 BEDTools multicov 统计 reads
echo "-> Counting reads using BEDTools multicov..."
# -bed: Union Peak 文件
# -bams: BAM 文件列表
# -p: Paired-end 模式 (计数片段而非 reads)
bedtools multicov -p -bams $BAM_LIST_STRING -bed $UNION_PEAKS > $COUNT_MATRIX

echo "-> Read counting finished. Results are in $COUNT_MATRIX"