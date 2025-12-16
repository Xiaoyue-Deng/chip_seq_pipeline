#!/bin/bash

#SBATCH --job-name=NeteaChIP_SRA
#SBATCH --output=/storage/homefs/xd22m086/05_CK/scRNA/output/NeteaChIP_SRA%j.log
#SBATCH --error=/storage/homefs/xd22m086/05_CK/scRNA/error/NeteaChIP_SRA%j.err
#SBATCH --time=10:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=20GB
#SBATCH --mail-user=xiaoyue.deng@students.unibe.ch
#SBATCH --mail-type=end
#SBATCH --nodes=1
#SBATCH --account=gratis


module load Anaconda3
eval "$(conda shell.bash hook)"                         
conda activate dbmr
module load SRA-Toolkit/3.0.5-gompi-2021a

# This downloads everything in the current directory,
# so make sure you are in the right place.

cd /storage/homefs/xd22m086/05_CK/Netea_ChIP
ACCESSION_FILE="/storage/homefs/xd22m086/05_CK/Netea_ChIP/SRR_Acc_List.txt"
cat $ACCESSION_FILE | while read srr
do
    # Check if the line read is not empty (handles blank lines in the file)
    if [ ! -z "$srr" ]; then
        # The 'fastq-dump' command to download the fastq files
        # --split-files: separates paired-end reads into two files
        # --gzip: compresses the output files
        # --accession: specifies the accession number ($srr)
        fastq-dump --split-files --gzip --accession $srr
        if [ $? -eq 0 ]; then
            echo "Downloaded: $srr"
        else
            echo "ERROR: $srr"
        fi
    fi
done


# temporary add additional samples 
#fastq-dump --split-files --gzip --accession SRR11396162