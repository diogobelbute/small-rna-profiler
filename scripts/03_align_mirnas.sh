#!/usr/bin/env bash

###############################################################################
# Script: 03_align_mirnas.sh
#
# Purpose:
#   Map host-derived small RNAs against mature miRNA sequences.
#
# Reference processing:
#   - Convert U to T
#   - Append MIMAT IDs to ensure unique sequence names
###############################################################################

set -euo pipefail

echo "Preparing miRNA reference..."

awk '
/^>/ {
    sub(/ /,"_")
    print
    next
}
{
    gsub(/U/,"T")
    print
}
' \
data/ref/mirbase_mature.fa \
> data/ref/mirbase_mature_dna.fa

echo "Building miRNA index..."

bowtie-build \
    data/ref/mirbase_mature_dna.fa \
    data/ref/bowtie_index/mirbase_idx

mkdir -p results/mirnas

echo "Mapping host reads against miRNAs..."

for file in data/host_reads/*_host.fastq; do

    sample=$(basename "$file" _host.fastq)

    bowtie \
        -v 1 \
        --norc \
        -S \
        -x data/ref/bowtie_index/mirbase_idx \
        "$file" \
        "results/mirnas/${sample}_mirnas.sam"

done

echo "miRNA mapping completed."
