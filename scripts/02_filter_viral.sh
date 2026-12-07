#!/usr/bin/env bash

###############################################################################
# Script: 02_filter_viral.sh
#
# Purpose:
#   Separate viral-derived reads from host-derived reads.
#
# Method:
#   Bowtie alignment against reference viral genomes.
#   Reads failing to align are retained for host miRNA profiling.
###############################################################################

set -euo pipefail

mkdir -p \
    data/ref/bowtie_index \
    results/bowtie \
    data/host_reads

echo "Building viral Bowtie index..."

bowtie-build \
    data/ref/viruses.fasta \
    data/ref/bowtie_index/viruses_idx

echo "Filtering viral reads..."

for file in data/clean/*_clean.fastq; do

    sample=$(basename "$file" _clean.fastq)

    bowtie \
        -v 1 \
        -S \
        --un "data/host_reads/${sample}_host.fastq" \
        -x data/ref/bowtie_index/viruses_idx \
        "$file" \
        "results/bowtie/${sample}_viral.sam"

done

echo "Viral filtering completed."
