#!/usr/bin/env python3
# ==========================================================
# Script: mvista_annotation.py

# Description:
#   This script generates annotation files compatible with the mVISTA online tool
#   (https://genome.lbl.gov/vista/mvista/instructions.shtml) from GenBank format input.
#
#
# Note:
#   This script was obtained from https://cloud.tencent.com/developer/article/1593220
#   The idea of using mVISTA for vertebrate genomic comparative analysis was part of my own study design.
#   I am NOT the original author. If you are the original author, please contact me for proper attribution.
#   Script is used here only for academic purposes as part of a workflow record.
#
# Usage:
#   python mvista_annotation.py -i input.gb
#
# Output:
#   input.gb_mVISTA_annotation
# ==========================================================

import argparse
from Bio import SeqIO

def parse_arguments():
    parser = argparse.ArgumentParser(
        description="Convert GenBank annotation file into mVISTA format."
    )
    parser.add_argument(
        "-i", "--genbank",
        help="Input GenBank file",
        required=True
    )
    return parser.parse_args()

def write_mvista_annotation(genbank_file):
    output_file = genbank_file + "_mVISTA_annotation"
    with open(output_file, "w") as fw:
        for rec in SeqIO.parse(genbank_file, "gb"):
            for feature in rec.features:
                if feature.type == "gene":
                    gene_name = feature.qualifiers.get("gene", ["unknown"])[0]
                    for part in feature.location.parts:
                        start = str(part.start + 1)
                        end = str(part.end)
                        strand = "<" if part.strand == -1 else ">"
                        fw.write(f"{strand}\t{start}\t{end}\t{gene_name}\n")

                elif feature.type == "CDS":
                    for part in feature.location.parts:
                        start = str(part.start + 1)
                        end = str(part.end)
                        fw.write(f"{start}\t{end}\texon\n")

                elif feature.type in ["tRNA", "rRNA"]:
                    for part in feature.location.parts:
                        start = str(part.start + 1)
                        end = str(part.end)
                        fw.write(f"{start}\t{end}\tutr\n")

                else:
                    # Unused feature types
                    continue

    print(f"Process completed. Output: {output_file}")

if __name__ == "__main__":
    args = parse_arguments()
    write_mvista_annotation(args.genbank)