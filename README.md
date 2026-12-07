# Small RNA-seq Profiling: Viral vs Host miRNA Expression

DOI: [https://doi.org/10.5281/zenodo.24630993](https://doi.org/10.5281/zenodo.24930993)

Bioinformatic workflow for profiling virus-derived small interfering RNAs (vsiRNAs) and host microRNAs (miRNAs) from small RNA-seq libraries of *Nicotiana benthamiana* infected with *Alphanecrovirus tessellati* and *Alphanecrovirus oleae*.

**BioProject:** PRJNA1401704

---

## Experimental Design

Small RNA libraries were generated from leaf tissue collected at 5 days post-inoculation (dpi). Each condition consists of three biological replicates pooled into a single sequencing library.

| SRA accession | Condition |
|--------------|-----------|
| SRR36790982 | Mock-inoculated control |
| SRR36790983 | *A. tessellati* (HQ651834.1) |
| SRR36790984 | *A. oleae* (DQ083996.1) |
| SRR36790985 | Mixed infection (*A. tessellati* + *A. oleae*) |

---

## Workflow

### Quality Control and Trimming

Raw reads are assessed with FastQC and filtered with fastp. Reads shorter than 18 nt or longer than 30 nt are discarded to retain the expected size range of plant small RNAs.

### Viral Filtering

Reads are aligned against a combined viral reference containing:

- *Alphanecrovirus tessellati* (HQ651834.1)
- *Alphanecrovirus oleae* (DQ083996.1)

Bowtie v1 is used with `-v 1` to allow a single mismatch, accommodating sequencing errors and viral sequence variation. Unmapped reads are retained as host-derived small RNAs for downstream miRNA profiling.

### miRNA Mapping

Host-derived reads are aligned against mature miRNA sequences from miRBase using Bowtie v1 (`-v 1 --norc`).

Before index construction:

- Uracil (U) is converted to thymine (T) to match DNA-formatted sequencing reads.
- MIMAT accession identifiers are appended to sequence headers to ensure unique reference names.

### Expression Analysis

Mapped reads are quantified using SAMtools and merged into a single expression matrix.

Expression levels are normalized as Reads Per Million (RPM) using the total number of host-derived reads per sample. miRNAs with at least 100 reads in one sample are retained, and log₂ fold changes are calculated relative to the mock control.

### Visualization

A heatmap of Solanaceae miRNAs (*Nicotiana*, *Solanum lycopersicum* and *S. tuberosum*) is generated from the filtered log₂ fold-change matrix.

---

## Installation

Create the analysis environment:

```bash
conda env create -f environment.yml
conda activate srna_env
```

Prepare the reference files:

```bash
bash scripts/setup_references.sh
```

---

## Input Data

The workflow expects the following FASTQ files in `data/raw/`:

```text
SRR36790982.fastq
SRR36790983.fastq
SRR36790984.fastq
SRR36790985.fastq
```

Raw sequencing data are available through BioProject **PRJNA1401704**.

---

## Running the Pipeline

```bash
bash scripts/run_pipeline.sh
```

---

## Main Outputs

```text
results/
├── fastqc/
├── bowtie/
└── mirnas/
    ├── mirna_matrix.tsv
    ├── mirna_matrix_rpm.tsv
    ├── mirna_filtered_log2fc.tsv
    ├── mirna_log2fc_heatmap_solanaceae.png
    └── mirna_log2fc_heatmap_solanaceae.pdf
```

---

## Notes

Since each treatment is represented by a single pooled library (*n* = 1), the analysis is intended to describe expression patterns and fold changes rather than perform formal differential expression testing.

## Citation

If you use this workflow, please cite:

> Belbute, D. (2026). Small RNA-seq Profiling: Viral vs Host miRNA Expression (Version v1.0.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.24930993

Citation details for the associated manuscript will be added upon publication.
