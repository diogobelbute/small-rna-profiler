#!/usr/bin/env bash

###############################################################################
# Script: 05_expression.sh
#
# Purpose:
#   Normalize miRNA counts to Reads Per Million (RPM), filter low-abundance
#   miRNAs, and calculate log2 fold changes relative to the mock control.
#
# Input:
#   results/bowtie/*_viral_counts.txt
#   results/mirnas/mirna_matrix.tsv
#
# Output:
#   results/mirnas/mirna_matrix_rpm.tsv
#   results/mirnas/mirna_filtered_log2fc.tsv
#
# Filtering:
#   Retain miRNAs with at least 100 raw reads in one sample.
#
# Fold Change:
#   log2((RPMsample + 1) / (RPMmock + 1))
#
###############################################################################

set -euo pipefail

echo "Extracting total host read counts..."

t82=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790982_viral_counts.txt)
t83=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790983_viral_counts.txt)
t84=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790984_viral_counts.txt)
t85=$(awk '$1=="*" {print $4}' results/bowtie/SRR36790985_viral_counts.txt)

echo "Calculating RPM values..."

awk \
    -v t82="$t82" \
    -v t83="$t83" \
    -v t84="$t84" \
    -v t85="$t85" \
'
BEGIN {
    OFS="\t"
}

NR==1 {
    print
    next
}

{
    printf "%s\t%.2f\t%.2f\t%.2f\t%.2f\n",
        $1,
        ($2/t82)*1e6,
        ($3/t83)*1e6,
        ($4/t84)*1e6,
        ($5/t85)*1e6
}
' \
results/mirnas/mirna_matrix.tsv \
> results/mirnas/mirna_matrix_rpm.tsv

echo "Calculating log2 fold changes..."

awk '
BEGIN {
    OFS="\t"
}

NR==FNR {

    if (
        NR > 1 &&
        ($2 >= 100 || $3 >= 100 || $4 >= 100 || $5 >= 100)
    ) {
        keep[$1] = 1
    }

    next
}

FNR==1 {

    print $0,
          "log2FC_tessellati",
          "log2FC_oleae",
          "log2FC_mixed"

    next
}

($1 in keep) {

    fc83 = log(($3 + 1)/($2 + 1)) / log(2)
    fc84 = log(($4 + 1)/($2 + 1)) / log(2)
    fc85 = log(($5 + 1)/($2 + 1)) / log(2)

    printf "%s\t%.2f\t%.2f\t%.2f\n",
        $0,
        fc83,
        fc84,
        fc85
}
' \
results/mirnas/mirna_matrix.tsv \
results/mirnas/mirna_matrix_rpm.tsv \
> results/mirnas/mirna_filtered_log2fc.tsv

echo "Expression analysis completed."
