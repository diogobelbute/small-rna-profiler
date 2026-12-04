#!/bin/bash
# Index the reference viral genomes (HQ651834.1 and DQ083996.1)
mkdir -p data/ref/bowtie_index
bowtie-build data/ref/viruses.fasta data/ref/bowtie_index/viruses_idx

# Align clean reads against the viral index:
# -v 1: allow 1 mismatch due to natural RNA virus mutations and sequencing errors, while avoiding false positives
# -S: output alignments in SAM format
# --un: separate unaligned reads (host plant reads) for downstream miRNA analysis
# -x: explicitly specify the index path
mkdir -p results/bowtie data/host_reads
for f in data/clean/*_clean.fastq; do
    nome=$(basename "$f" _clean.fastq)
    bowtie -v 1 -S --un "data/host_reads/${nome}_host.fastq" -x data/ref/bowtie_index/viruses_idx "$f" "results/bowtie/${nome}_viral.sam"
done
