#!/usr/bin/env bash

set -euo pipefail

echo "Running small RNA-seq workflow..."

bash scripts/01_qc.sh
bash scripts/02_filter_viral.sh
bash scripts/03_align_mirnas.sh
bash scripts/04_quantify.sh
bash scripts/05_expression.sh
python3 scripts/06_heatmap.py

echo "Pipeline completed successfully."
