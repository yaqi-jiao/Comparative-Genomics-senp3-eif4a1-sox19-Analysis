#!/bin/bash

# synteny_analysis_full.sh
# Full pipeline (analysis log style) for synteny analysis (based on original interactive commands)
# Author: Yaqi Jiao
# Date: 2021-2024
# 
# IMPORTANT:
#   - This script is a cleaned-up *record* of the original interactive commands.
#   - It is **NOT** fully tested as a one-click pipeline.
#
# Usage:
#   Edit SPECIES / ACCESSION / REFERENCE as needed
#   By default this script only prints commands (DRY_RUN=1).
#   
set -euo pipefail

### ------------------------
### User parameters (edit)
### ------------------------
SPECIES="homo_sapiens"                      # prefix name used for files
ACCESSION="GCF_000001405.39_GRCh38.p13"     # NCBI assembly accession used in original commands
REFERENCE="pantherophis_guttatus"           # reference species used with jcvi (change as needed)

# If DRY_RUN=1, commands will only be echoed, not executed.
DRY_RUN=${DRY_RUN:-1}

run(){
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY_RUN] $*"
  else
    echo "[RUN] $*"
    eval "$@"
  fi
}

### ------------------------
### Step 0: Pre-checks / notes
### ------------------------
echo "Note: This is a worklog-style script. DRY_RUN=$DRY_RUN"
echo "Check dependencies: wget, gunzip, seqkit (bioconda), python (jcvi, biopython), awk, sed, grep, sort, uniq."

### ------------------------
### Step 1: Download genome files (protein + gff)
### ------------------------
run "wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/${ACCESSION}/${ACCESSION}_protein.faa.gz"
run "wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/${ACCESSION}/${ACCESSION}_genomic.gff.gz"

### decompress (if downloaded)
run "gunzip -f ${ACCESSION}_protein.faa.gz || true"
run "gunzip -f ${ACCESSION}_genomic.gff.gz || true"

### rename for convenience
run "mv -f ${ACCESSION}_genomic.gff ${SPECIES}.gff || true"
run "mv -f ${ACCESSION}_protein.faa ${SPECIES}.faa || true"

### ------------------------
### Step 2: Build list of *.faa prefixes
### ------------------------
run "ls *.faa | cut -f 1 -d '.' > 00.list"

### ------------------------
### Step 3: Clean FASTA headers (keep first column only)
### ------------------------
run "while read i; do awk '{print \$1}' \$i'.faa' > tmp && mv tmp \$i'.faa'; done < 00.list"

### ------------------------
### Step 4: Convert GFF to BED (mRNA only) using jcvi
### ------------------------
run "while read i; do python -m jcvi.formats.gff bed --type=mRNA --key=ID --primary_only \$i'.gff' -o \$i'.bed'; done < 00.list"

### ------------------------
### Step 5: Extract CDS-to-mRNA matches (create .match files)
### ------------------------
run "while read i; do \
  grep -Ff <(cut -f4 \$i'.bed') -w \$i'.gff' | \
  awk '{if(\$3==\"CDS\")print \$9}' | \
  cut -d ';' -f 1,2 | sort | uniq | \
  sed 's/ID=cds-//g' | sed 's/;Parent=rna-/\\t/g' > \$i'.match'; \
done < 00.list"

### ------------------------
### Step 6: Extract protein sequences for matched CDS (seqkit)
### ------------------------
run "while read i; do seqkit grep -f <(cut -f1 \$i'.match') \$i'.faa' > \$i'.pep1'; done < 00.list"

### ------------------------
### Step 7: Replace sequence headers according to mapping (.match)
### NOTE: the original used `seqkit replace -p '(.+)' -r '[116]' -k $i.match` which may be environment-specific.
### Here we attempt a mapping-based replacement using seqkit's --key / awk fallback if needed.
### ------------------------
run "while read i; do \
  # Try seqkit replace with mapping; adjust if your seqkit version differs
  if seqkit --version >/dev/null 2>&1; then \
    seqkit replace -k \$i'.match' \$i'.pep1' > \$i'.pep' 2>/dev/null || \
    awk 'NR==FNR{map[\$1]=\$2;next} /^>/{id=substr(\$1,2); if(map[id]) print \">\"map[id]; else print \$1; next} {print}' \$i'.match' \$i'.pep1' > \$i'.pep'; \
  else \
    echo 'seqkit not found; please install seqkit (bioconda)'; exit 1; \
  fi; \
done < 00.list"

### ------------------------
### Step 8: Clean up bed IDs (remove rna- prefix if exists)
### ------------------------
run "sed -i 's/rna-//g' *.bed || true"

### ------------------------
### Step 9: Ortholog detection with JCVI (catalog ortholog)
### ------------------------
run "while read i; do python -m jcvi.compara.catalog ortholog ${REFERENCE} \$i --dbtype prot --no_strip_names --cscore=0.5 --no_strip_names; done < 00.list"

### ------------------------
### Step 10: Synteny analysis (mcscan)
### ------------------------
run "while read i; do python -m jcvi.compara.synteny mcscan ${REFERENCE}.bed ${REFERENCE}.\$i.lifted.anchors --iter=1 -o ${REFERENCE}.\$i.i1.blocks; done < 00.list"

### ------------------------
### Step 11: Merge bed and join blocks (example)
### ------------------------
run "cat *.bed > bed || true"

run "python -m jcvi.formats.base join ${SPECIES}.gorilla_gorilla.i1.blocks ${SPECIES}.pan_paniscus.i1.blocks ${SPECIES}.pan_troglodytes.i1.blocks --noheader | cut -f1,2,4,6 > 01.block || true"

### ------------------------
### Step 12: Inspect target gene (example: SENP3)
### ------------------------
run "grep SENP3 chr_${SPECIES}.gff | awk '{if(\$3==\"mRNA\")print \$0}' || true"
run "grep -n rna-NM_015670.6 01.block || true"

### ------------------------
### Step 13: Subset blocks & visualize (lines/indices are example-specific)
### ------------------------
run "sed -n '140,165p' i1.blocks > blocks || true"

run "python -m jcvi.graphics.synteny blocks bed blocks.layout --glyphcolor=orthogroup --glyphstyle=arrow --shadestyle=curve || true"

echo "=== Done (note: if DRY_RUN=1 nothing executed). Edit SPECIES/ACCESSION/REFERENCE and set DRY_RUN=0 to actually run. ==="