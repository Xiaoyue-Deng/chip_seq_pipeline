#!/bin/bash

#SBATCH --job-name=MACS2_Job_
#SBATCH --output=/storage/homefs/xd22m086/z_output/MACS2_Job_%j.log
#SBATCH --error=/storage/homefs/xd22m086/z_error/MACS2_Job_%j.err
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
module load MACS2/2.2.7.1-foss-2021a

BAM_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/aligned_bam"
PEAK_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/peaks_macs2"
mkdir -p $PEAK_DIR

# ----------------- 样本映射, removing one paired samples -----------------
# Removed: SRR29666677(RPMI, failed Samtools) , and paired SRR29666676(C1q)
# C1q (Treatment) - MACS2 参数 -t
declare -A TREAT_MAP
TREAT_MAP[D1]="SRR29666672"
TREAT_MAP[D2]="SRR29666674"
TREAT_MAP[D4]="SRR29666678"

# RPMI (Control) - MACS2 参数 -c
declare -A CONTROL_MAP
CONTROL_MAP[D1]="SRR29666673"
CONTROL_MAP[D2]="SRR29666675"
CONTROL_MAP[D4]="SRR29666679"

# ----------------- Peak calling loop -----------------
# 只循环 D1, D2, D4 (D3 的 RPMI 样本 SRR29666677 缺失)
for DONOR in D1 D2 D4; do
    TREATMENT_ID=${TREAT_MAP[$DONOR]}
    CONTROL_ID=${CONTROL_MAP[$DONOR]}

    # 文件名后缀现在是 .dedup.bam
    TREATMENT_BAM="$BAM_DIR/${TREATMENT_ID}.dedup.bam"
    CONTROL_BAM="$BAM_DIR/${CONTROL_ID}.dedup.bam"
    OUTPUT_PREFIX="$PEAK_DIR/${DONOR}_C1q_vs_RPMI"
    
    echo "Calling peaks for Donor $DONOR: Treatment $TREATMENT_ID vs Control $CONTROL_ID"

    # MACS2 command
    macs2 callpeak \
        -t $TREATMENT_BAM \
        -c $CONTROL_BAM \
        -f BAMPE \
        -g hs \
        -n $OUTPUT_PREFIX \
        --call-summits \
        --qval 0.01
        
    echo "MACS2 finished for Donor $DONOR."
                                                    #BAMPE: paired-end BAM format
done

echo "MACS2 Peak Calling started for 3/4 Donors."