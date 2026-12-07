#!/usr/bin/env bash

set -euo pipefail

mkdir -p data/ref

echo "Downloading viral references..."

efetch \
    -db nucleotide \
    -id HQ651834.1 \
    -format fasta \
> data/ref/HQ651834.1.fasta

efetch \
    -db nucleotide \
    -id DQ083996.1 \
    -format fasta \
> data/ref/DQ083996.1.fasta

cat \
    data/ref/HQ651834.1.fasta \
    data/ref/DQ083996.1.fasta \
> data/ref/viruses.fasta

echo "Combined viral reference created."
