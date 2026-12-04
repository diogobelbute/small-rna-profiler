#!/bin/bash
# Convert SAM to sorted BAM, index, and extract read counts per miRNA
for f in results/mirnas/*_mirnas.sam; do
    nome=$(basename "$f" _mirnas.sam)
    samtools sort "$f" -o "results/mirnas/${nome}.bam"
    samtools index "results/mirnas/${nome}.bam"
    samtools idxstats "results/mirnas/${nome}.bam" > "results/mirnas/${nome}_counts.txt"
done
