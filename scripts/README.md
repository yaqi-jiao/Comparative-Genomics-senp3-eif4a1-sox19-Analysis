# scripts/ (notes)
This folder contains scripts used in the *SENP3-EIF4A1-CD68-MPDU1-SOX15* syntenic analysis workflow. 
These scripts are records of the workflow and not fully automated pipelines. They document the main steps taken, and can help reproduce the analysis with some adaptation

Files:
- synteny_analysis.sh: 
    full worklog-style script (default DRY_RUN=1). 
    Note: Not ready-to-run; paths and filenames may need adjustment.
- mvista_annotation.py: 
    Generates annotation files compatible with mVISTA from GenBank files.
    Origin: This script was obtained from 
    Note: It is not originally written by the author of this project, and proper attribution is noted above. 