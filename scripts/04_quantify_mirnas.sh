#!/bin/bash
# Quantify viral reads per sample
for f in results/bowtie/*_viral.sam; do
    nome=$(basename "$f" _viral.sam)
    samtools sort "$f" -o "results/bowtie/${nome}_viral.bam"
    samtools index "results/bowtie/${nome}_viral.bam"
    samtools idxstats "results/bowtie/${nome}_viral.bam" > "results/bowtie/${nome}_viral_counts.txt"
done

# Quantify mature miRNA reads per sample
for f in results/mirnas/*_mirnas.sam; do
    nome=$(basename "$f" _mirnas.sam)
    samtools sort "$f" -o "results/mirnas/${nome}.bam"
    samtools index "results/mirnas/${nome}.bam"
    samtools idxstats "results/mirnas/${nome}.bam" > "results/mirnas/${nome}_counts.txt"
done

# Merge miRNA counts into a single expression matrix
awk 'BEGIN{OFS="\t"; print "miRNA","SRR36790982","SRR36790983","SRR36790984","SRR36790985"} 
NR==FNR{a[$1]=$3; next} 
FNR==NR{next} 
{
    if(FILENAME ~ /0983/) b[$1]=$3;
    else if(FILENAME ~ /0984/) c[$1]=$3;
    else if(FILENAME ~ /0985/) d[$1]=$3;
} 
END{
    for(k in a) if(k!="*" && (a[k]+b[k]+c[k]+d[k])>0) print k, a[k], b[k], c[k], d[k]
}' results/mirnas/SRR36790982_counts.txt results/mirnas/SRR36790983_counts.txt results/mirnas/SRR36790984_counts.txt results/mirnas/SRR36790985_counts.txt > results/mirnas/mirna_matrix.tsv
