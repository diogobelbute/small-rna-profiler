#!/bin/bash
# Extract total host reads per sample from viral idxstats output
t82=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790982_viral_counts.txt)
t83=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790983_viral_counts.txt)
t84=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790984_viral_counts.txt)
t85=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790985_viral_counts.txt)

# Normalize raw counts to Reads Per Million (RPM)
awk -v t82="$t82" -v t83="$t83" -v t84="$t84" -v t85="$t85" 'BEGIN{OFS="\t"}
NR==1 {print $0; next}
{
    printf "%s\t%.2f\t%.2f\t%.2f\t%.2f\n", $1, ($2/t82)*1e6, ($3/t83)*1e6, ($4/t84)*1e6, ($5/t85)*1e6
}' results/mirnas/mirna_matrix.tsv > results/mirnas/mirna_matrix_rpm.tsv
