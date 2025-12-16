#!/bin/bash

#SBATCH --job-name=Samtools_index_fix_for_all_
#SBATCH --output=/storage/homefs/xd22m086/z_output/Samtools_index_fix_for_all_%j.log
#SBATCH --error=/storage/homefs/xd22m086/z_error/Samtools_index_fix_for_all_%j.err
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
module load BWA/0.7.17-GCC-10.3.0
module load SAMtools/1.13-GCC-10.3.0
module load picard/2.25.5-Java-13

REFERENCE="/storage/homefs/xd22m086/05_CK/References/refdata-gex-GRCh38-2024-A/fasta/genome.fa"
RAW_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/rawdata"
OUT_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/aligned_bam"
THREADS=$SLURM_CPUS_PER_TASK
PICARD_JAR="$EBROOTPICARD/picard.jar"

mkdir -p $OUT_DIR
cd $OUT_DIR

SRR_SAMPLES=$(ls $RAW_DIR/*_1.fastq.gz | xargs -n1 basename | sed 's/_1.fastq.gz//')
#for SAMPLE in SRR29666677 SRR29666678 SRR29666679; do
for SAMPLE in $SRR_SAMPLES; do
    
    R1="$RAW_DIR/${SAMPLE}_1.fastq.gz"
    R2="$RAW_DIR/${SAMPLE}_2.fastq.gz"
    BAM_PREFIX="$OUT_DIR/${SAMPLE}"

    echo "Processing $SAMPLE..."
    # 1. BWA 比对: 管道输出 SAM 到 Samtools view
#    bwa mem -t $THREADS $REFERENCE $R1 $R2 | \
#    samtools view -b -h -F 4 -q 20 - | \
#    samtools sort -T ${BAM_PREFIX}.tmp -o ${BAM_PREFIX}.sorted.bam 
    
#    if [ $? -eq 0 ]; then
#        echo "Finished Samtools sort for: $SAMPLE"
#    else
#        echo "ERROR: Samtools sort failed for $SAMPLE."
#    fi 

    # 2. 使用 Picard 标记重复
#    java -jar $PICARD_JAR MarkDuplicates \
#        I=${BAM_PREFIX}.sorted.bam \
#        O=${BAM_PREFIX}.dedup.bam \
#        M=${BAM_PREFIX}_dedup_metrics.txt \
#        REMOVE_DUPLICATES=true \
#        ASSUME_SORTED=true

    # Sort BAM for final prep
    samtools index ${BAM_PREFIX}.dedup.bam
    # Cleanup 
#    rm ${BAM_PREFIX}.sorted.bam
    
    # FINAL 
    echo "$SAMPLE done. Final BAM is ${BAM_PREFIX}.dedup.bam"
    
done

echo "All alignment tasks submitted/started."