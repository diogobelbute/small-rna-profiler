# Small RNA-seq Profiling: Viral vs. Host miRNA Expression

Bioinformatic workflow to separate virus-derived small interfering RNAs (vsiRNAs) from host microRNAs (miRNAs) and quantify expression profiles in *Nicotiana benthamiana* under single and mixed viral infections (BioProject: `PRJNA1401704`, Materatski et al., 2026).

## Experimental Design

Four pooled small RNA libraries (5 dpi, 3 biological replicates pooled per condition, $n = 1$ library/condition):
* **SRR36790982**: Mock-inoculated control
* **SRR36790983**: Single infection with *Alphanecrovirus tessellati* (`HQ651834.1`)
* **SRR36790984**: Single infection with *Alphanecrovirus oleae* (`DQ083996.1`)
* **SRR36790985**: Mixed infection (*A. tessellati* + *A. oleae*)

## Pipeline & Methodological Decisions

### 1. Viral Filtering & Host Read Separation (`scripts/01_...` & `02_...`)
* **Tool:** `Bowtie` (v1)
* **Parameters:** `-v 1` (allows up to 1 mismatch to account for viral quasispecies/sequencing errors), `--un` (exports unaligned reads as host-derived small RNAs).
* **Rationale:** Separating viral reads first prevents vsiRNAs from cross-mapping to host references and quantifies viral load per sample.

### 2. Mature miRNA Alignment (`scripts/03_bowtie_mirnas.sh`)
* **Reference Preparation:** Converted Uracil (`U`) to Thymine (`T`) in `mirbase_mature.fa` because sequencing reads are in DNA format and Bowtie treats `U`/`T` differences as mismatches. Appended `MIMAT` accession IDs to sequence headers (`sub(/ /, "_")`) to prevent duplicate sequence names from breaking downstream SAMtools indexing.
* **Tool:** `Bowtie`
* **Parameters:** `-v 1` (allows 1 mismatch for conserved plant miRNA isoforms across species), `--norc` (aligns strictly to the forward strand, as mature miRNAs are strand-specific), `-S` (outputs in SAM format).

### 3. Quantification & Matrix Construction (`scripts/04_quantify_mirnas.sh`)
* **Tool:** `SAMtools` (`sort`, `index`, `idxstats`)
* **Rationale:** Standard, reproducible tool for extracting exact mapped read counts per reference sequence without arbitrary filtering parameters. Individual sample counts were merged into a single expression matrix (`results/mirnas/mirna_matrix.tsv`).

### 4. Expression Normalization (Planned: RPM)
* **Method:** Reads Per Million (RPM).
* **Rationale:** Mature miRNAs share a uniform length (~21 nt), eliminating the need for gene-length corrections (such as TPM/FPKM). Because each library represents a single pooled sample per condition without independent biological replicates, statistical differential expression tools (e.g., `DESeq2`) are not applicable. RPM normalizes for differences in sequencing depth across libraries.

### 4. Expression Normalization & Fold Change (`scripts/05_normalize_rpm.sh` & `06_fold_change.sh`)
* **Normalization (RPM):** Raw counts were normalized to Reads Per Million using total host reads per sample, as mature miRNAs have uniform length (~21 nt) and each condition represents a single pooled library ($n = 1$).
* **Filtering & $\log_2 \text{FC}$:** Retained miRNAs with $\ge 100$ raw reads in at least one sample and calculated $\log_2$ Fold Change relative to the mock control (`SRR36790982`) with a $+1$ RPM pseudocount.
