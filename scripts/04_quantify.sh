#!/usr/bin/env bash

###############################################################################
# Script: 04_quantify.sh
#
# Purpose:
#   Quantify viral and miRNA alignments using SAMtools idxstats.
###############################################################################

set -euo pipefail

echo "Quantifying viral alignments..."

for file in results/bowtie/*_viral.sam; do

    sample=$(basename "$file" _viral.sam)

    samtools sort \
        "$file" \
        -o "results/bowtie/${sample}_viral.bam"

    samtools index \
        "results/bowtie/${sample}_viral.bam"

    samtools idxstats \
        "results/bowtie/${sample}_viral.bam" \
        > "results/bowtie/${sample}_viral_counts.txt"

done

echo "Quantifying miRNA alignments..."

for file in results/mirnas/*_mirnas.sam; do

    sample=$(basename "$file" _mirnas.sam)

    samtools sort \
        "$file" \
        -o "results/mirnas/${sample}.bam"

    samtools index \
        "results/mirnas/${sample}.bam"

    samtools idxstats \
        "results/mirnas/${sample}.bam" \
        > "results/mirnas/${sample}_counts.txt"

done

echo "Generating miRNA expression matrix..."
