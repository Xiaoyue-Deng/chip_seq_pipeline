#!/bin/bash

#SBATCH --job-name=NeteaChIP_BWA_Index
#SBATCH --output=/storage/homefs/xd22m086/05_CK/scRNA/output/NeteaChIP_BWA_Index%j.log
#SBATCH --error=/storage/homefs/xd22m086/05_CK/scRNA/error/NeteaChIP_BWA_Index%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=20GB
#SBATCH --mail-user=xiaoyue.deng@students.unibe.ch
#SBATCH --mail-type=end
#SBATCH --nodes=1
#SBATCH --account=gratis

module load Anaconda3
eval "$(conda shell.bash hook)"
conda activate dbmr
module load BWA/0.7.17-GCC-10.3.0

BWA_INDEX="/storage/homefs/xd22m086/05_CK/References/refdata-gex-GRCh38-2024-A/fasta/genome.fa"
echo "BWA indexing starts..."
bwa index $BWA_INDEX
echo "finished BWA indexing"