#!/bin/bash
mkdir -p results/fastqc/raw results/fastqc/clean data/clean

fastqc data/raw/*.fastq --outdir results/fastqc/raw/

for f in data/raw/*.fastq; do
    nome=$(basename "$f" .fastq)
    fastp -i "$f" -o "data/clean/${nome}_clean.fastq" -l 18 --length_limit 30 -h "results/fastqc/clean/${nome}_fastp.html" -j "results/fastqc/clean/${nome}_fastp.json"
done

fastqc data/clean/*.fastq --outdir results/fastqc/clean/
