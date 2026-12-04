#!/bin/bash
# Convert Uracil (U) to Thymine (T) in sequences only, keeping FASTA headers intact
awk '/^>/ {print $0; next} {gsub(/U/, "T"); print $0}' data/ref/mirbase_mature.fa > data/ref/mirbase_mature_dna.fa

# Build Bowtie index for mature miRNAs
bowtie-build data/ref/mirbase_mature_dna.fa data/ref/bowtie_index/mirbase_idx

# Align host reads against mature miRNAs:
# -v 1: allow 1 mismatch
# --norc: align only to the forward strand (mature miRNAs are strand-specific)
# -S: output in SAM format
mkdir -p results/mirnas
for f in data/host_reads/*_host.fastq; do
    nome=$(basename "$f" _host.fastq)
    bowtie -v 1 --norc -S -x data/ref/bowtie_index/mirbase_idx "$f" "results/mirnas/${nome}_mirnas.sam"
done
