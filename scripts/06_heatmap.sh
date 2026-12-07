#!/usr/bin/env python3

"""
###############################################################################

Script: 06_heatmap.py

Purpose
-------
Generate a heatmap of Solanaceae miRNA expression profiles based on
log2 fold-change values relative to mock-inoculated plants.

Included miRNAs
---------------
- Nicotiana tabacum (nta-)
- Solanum lycopersicum (sly-)
- Solanum tuberosum (stu-)

Input
-----
results/mirnas/mirna_filtered_log2fc.tsv

Output
------
results/mirnas/mirna_log2fc_heatmap_solanaceae.png
results/mirnas/mirna_log2fc_heatmap_solanaceae.pdf

###############################################################################
"""

import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

print("Loading expression matrix...")

df = pd.read_csv(
    "results/mirnas/mirna_filtered_log2fc.tsv",
    sep="\t"
)

print("Selecting Solanaceae miRNAs...")

df = df[
    df["miRNA"].str.startswith(
        ("nta-", "sly-", "stu-")
    )
]

df = df.set_index("miRNA")

fc_cols = [
    "log2FC_tessellati",
    "log2FC_oleae",
    "log2FC_mixed"
]

data = df[fc_cols].copy()

data.columns = [
    "A. tessellati",
    "A. oleae",
    "Mixed infection"
]

# Rank miRNAs by maximum absolute fold change
# across the three infection conditions.

data = data.reindex(
    data.abs()
        .max(axis=1)
        .sort_values(ascending=False)
        .index
)

print("Generating heatmap...")

plt.figure(
    figsize=(7, max(5, len(data) * 0.35))
)

sns.heatmap(
    data,
    cmap="RdBu_r",
    center=0,
    annot=True,
    fmt=".2f",
    linewidths=0.5,
    cbar_kws={
        "label": "log2 Fold Change (vs. Mock)"
    }
)

plt.title(
    "Solanaceae Host miRNA Expression Profiles (5 dpi)"
)

plt.ylabel("")

plt.tight_layout()

plt.savefig(
    "results/mirnas/mirna_log2fc_heatmap_solanaceae.png",
    dpi=300
)

plt.savefig(
    "results/mirnas/mirna_log2fc_heatmap_solanaceae.pdf"
)

print("Heatmap saved successfully.")
