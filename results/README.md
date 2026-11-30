# Recorded analysis artifacts

`assembly_metrics.tsv` transcribes QUAST metrics from the original analysis notebook at commit `9cb4525`. These values describe the recorded BU cluster run. The table is a transcription and has not been regenerated from QUAST in the portfolio cleanup.

The original `report.tsv`, `report.txt`, and `report.html` files for the draft and polished evaluations were referenced through absolute cluster symlinks. Their contents were not included in Git. Retrieve the original files from the cluster or a backup to make the evaluation fully inspectable. Use the collection command in the main README to add the original summaries.

The BUSCO JSON contains original tool-generated completeness results, software versions, lineage metadata, and assembly statistics. Prokka's GFF contains annotations and the assembled sequence after `##FASTA`. The reference FASTA and exported genome/BUSCO figures are also retained.

A new full pipeline run writes to `results_run/` by default. Stub outputs go to `results_stub/`. Both directories are ignored by Git so recorded artifacts remain distinguishable from new execution outputs.
