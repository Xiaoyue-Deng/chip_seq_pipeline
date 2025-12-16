#!/bin/bash

#SBATCH --job-name=BigWigCompare_Average_
#SBATCH --output=/storage/homefs/xd22m086/z_output/BigWigCompare_Average_%j.log
#SBATCH --error=/storage/homefs/xd22m086/z_error/BigWigCompare_Average_%j.err
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=20GB
#SBATCH --mail-user=xiaoyue.deng@students.unibe.ch
#SBATCH --mail-type=end
#SBATCH --nodes=1
#SBATCH --account=gratis


module load Anaconda3
eval "$(conda shell.bash hook)"
conda activate dbmr

WORK_DIR="/storage/homefs/xd22m086/05_CK/Netea_ChIP/original_narrow_peaks_bigWig"
cd $WORK_DIR

#PYTHONPATH="" bigwigAverage --bigwigs Monocyte_C1q_n1.bigWig Monocyte_C1q_n2.bigWig Monocyte_C1q_n3.bigWig Monocyte_C1q_n4.bigWig -o Monocyte_C1q_avg.bw
#PYTHONPATH="" bigwigAverage --bigwigs Monocyte_RPMI_n1.bigWig Monocyte_RPMI_n2.bigWig Monocyte_RPMI_n3.bigWig Monocyte_RPMI_n4.bigWig -o Monocyte_RPMI_avg.bw



PYTHONPATH="" bigwigCompare \
  -b1 Monocyte_C1q_avg.bw \
  -b2 Monocyte_RPMI_avg.bw \
  --operation log2 \
  --binSize 50 \
  --pseudocount 1 \
  -o H3K4me3_diff_enrichment_AVG.log2ratio.bw 

# --outFileFormat bigwig 是默认值，可以省略

## 留空，因为不许寻址外部模块
#PYTHONPATH="" bigwigCompare \
#  -b1 Monocyte_C1q_n1.bigWig \
#  -b2 Monocyte_RPMI_n1.bigWig \
#  --operation log2 \
#  -o H3K4me3_diff_enrichment_n1.log2ratio.bw \
#  --outFileFormat bigwig
#  --outFileFormat bedgraph
  