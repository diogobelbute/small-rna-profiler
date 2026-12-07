#!/usr/bin/env bash

###############################################################################
# Script: 01_qc.sh
#
# Purpose:
#   Perform quality control and adapter/length filtering of raw small RNA-seq
#   reads using FastQC and fastp.
###############################################################################

set -euo pipefail

mkdir -p \
    results/fastqc/raw \
    results/fastqc/clean \
    data/clean

echo "Running FastQC on raw reads..."

fastqc \
    data/raw/*.fastq \
    --outdir results/fastqc/raw/

echo "Filtering reads with fastp..."

for file in data/raw/*.fastq; do

    sample=$(basename "$file" .fastq)

    fastp \
        -i "$file" \
        -o "data/clean/${sample}_clean.fastq" \
        -l 18 \
        --length_limit 30 \
        -h "results/fastqc/clean/${sample}_fastp.html" \
        -j "results/fastqc/clean/${sample}_fastp.json"

done

echo "Running FastQC on cleaned reads..."

fastqc \
    data/clean/*.fastq \
    --outdir results/fastqc/clean/

echo "QC completed."
