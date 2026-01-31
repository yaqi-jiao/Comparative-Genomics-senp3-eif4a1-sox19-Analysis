# Evolutionary Analysis of the *SENP3-EIF4A1-CD68-MPDU1-SOX15* Syntenic Block

## Overview
This repository showcases the workflow and some key findings of a comparative genomics project investigating the evolutionary history and functional roles of the **SENP3-EIF4A1-CD68-MPDU1-SOX15 syntenic block** across vertebrates (and some invertebrates).  

    Note: This repo serves as a **project portfolio** rather than a publication.

## Backgrounds
Synteny refers to the conservation of gene content and order across species. It is an important feature of vertebrate genomes and provides insights into:
- Evolutionary processes such as genome rearrangements and duplications
- Selective constraints on gene clusters 
- Potential regulation of conserved non-coding elements

This project combines comparative genomics, phylogenetic analyses, and functional experiments in zebrafish to explore the conservation, evolution, and possible developmental roles of this genomic region.

## Research Questions
1. How conserved is this syntenic region across vertebrates?
2. What evolutionary mechanisms maintain this block? 
3. What roles do *senp3a* and *senp3b* play in zebrafish embryonic development? 


## Main Methods
- **Comparative genomics**: ortholog identification, synteny analysis, conserved non-coding elements identification
- **Phylogenetics & selection analysis**: evolutionary constraints within the syntenic block
- **Expression analysis**: in situ hybridization in zebrafish embryos
- **Functional assays**: CRISPR/Cas9 knockout of *senp3a* and *senp3b*

## Key Findings
- **Strong Evolutionary Conservation**
  - A microsyntenic region containing five genes (*SENP3, EIF4A1, CD68, MPDU1, SOX15*) is highly conserved in vertebrates, with its fundamental arrangement established in the jawed vertebrate ancestor.
- **Divergence into Two Evolutionary Paths**
  Following chondrichthyans, the region diverged into two distinct evolutionary trajectories:
  - **The Terrestrial Path**: In tetrapods, the five-gene structure is largely maintained, with significant rearrangements observed only in certain lineages like birds.
  - **The Aquatic Path**: In teleosts, a conserved four-gene block (*SENP3–EIF4A1–MPDU1–SOX15*) is retained, with *CD68* lost early in evolution.
- **Core Conserved Gene Pairs**: Two tightly linked, highly conserved gene pairs are present within the region: *SENP3–EIF4A1* and *MPDU1–SOX15*, which are likely co-regulated by shared regulatory elements
- **Purifying Selection and a Cis-Regulatory Module**: The region is under strong purifying selection. Although the genes are not functionally related, they may operate as a **cis-regulatory module**, maintaining their physical linkage
- **Post-Duplication Functional Evolution**: The result of functional exprienments showed that gene copies retained after whole-genome duplication (e.g., zebrafish *senp3a/b*) have undergone subfunctionalization while retaining partial functional redundancy, continuing aspects of their ancestral roles.

## Limitation and Future Work
- **Limitations**
  - Uneven genome data and annotation quality, limiting the comprehensiveness of the analysis
  - Predicted gene functional linkages and regulatory elements require experimental validation
  - Single-gene mutant studies are insufficient to unravel the function of the entire syntenic region
- **Future Work**
  - Validate enhancer activity and function through reporter assays and knockout studies (e.g., in zebrafish and mice)
  - Investigate the collective function of the region using large-fragment knockouts or double mutants (e.g., *senp3a/b*)
- **Explore**
  - whether structural variation in birds is linked to flight adaptation
  - if genes in the region cooperate in a shared biological process
  - functional differences between zebrafish *senp3a* and *senp3b*

## Repository Structure
```tree
.
├── /data          # Genomic assembly information and sample layout file
├── /scripts       # Custom scripts used for syntenic analysis
├── /figures       # Main figures from comparative genomics and phylogenetics analysis
└── /docs          # Documentation files
```

## Acknowledgments
*Supervision: Prof. Long Zhao*
