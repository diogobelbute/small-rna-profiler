#!/bin/bash
# Filter miRNAs with >= 100 raw reads in at least one sample and compute log2FC vs mock control (SRR36790982)
awk 'BEGIN{OFS="\t"}
NR==FNR {
    if(NR>1 && ($2>=100 || $3>=100 || $4>=100 || $5>=100)) keep[$1]=1
    next
}
FNR==1 {
    print $0, "log2FC_tessellati", "log2FC_oleae", "log2FC_mixed"
    next
}
($1 in keep) {
    fc83 = log(($3+1)/($2+1))/log(2)
    fc84 = log(($4+1)/($2+1))/log(2)
    fc85 = log(($5+1)/($2+1))/log(2)
    printf "%s\t%.2f\t%.2f\t%.2f\n", $0, fc83, fc84, fc85
}' results/mirnas/mirna_matrix.tsv results/mirnas/mirna_matrix_rpm.tsv > results/mirnas/mirna_filtered_log2fc.tsv
