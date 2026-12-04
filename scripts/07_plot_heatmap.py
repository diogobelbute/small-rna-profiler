#!/usr/bin/env python3
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

df = pd.read_csv("results/mirnas/mirna_filtered_log2fc.tsv", sep="\t")
df = df[df["miRNA"].str.startswith(("nta-", "sly-", "stu-"))]
df = df.set_index("miRNA")

fc_cols = ["log2FC_tessellati", "log2FC_oleae", "log2FC_mixed"]
data = df[fc_cols].copy()
data.columns = ["A. tessellati", "A. oleae", "Mixed infection"]

# Sort by absolute variation across conditions
data = data.reindex(data.abs().max(axis=1).sort_values(ascending=False).index)

plt.figure(figsize=(7, max(5, len(data) * 0.35)))
sns.heatmap(
    data,
    cmap="RdBu_r",
    center=0,
    annot=True,
    fmt=".2f",
    linewidths=0.5,
    cbar_kws={"label": "log2 Fold Change (vs. Mock)"}
)
plt.title("Solanaceae Host miRNA Expression Profiles (5 dpi)")
plt.ylabel("")
plt.tight_layout()

plt.savefig("results/mirnas/mirna_log2fc_heatmap_solanaceae.png", dpi=300)
plt.savefig("results/mirnas/mirna_log2fc_heatmap_solanaceae.pdf")
print("Solanaceae heatmap saved.")
