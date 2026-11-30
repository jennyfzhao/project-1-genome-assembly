# Recorded analysis artifacts

`quast_polished/` contains all nine original polished QUAST files supplied by Jenny Zhao. Its `report.tsv` confirms ten polished metrics in `assembly_metrics.tsv`. The folder README documents each export and the missing Icarus viewer companion directory.

`assembly_metrics.tsv` retains the draft-versus-polished comparison. Each row identifies its source. Draft values and the absolute mismatch counts come from the original analysis notebook at commit `9cb4525`. Verified polished metrics are also sourced to `quast_polished/report.tsv`.

The original draft QUAST reports remain to be recovered from the cluster or a backup. See the main README for the copy command.

The BUSCO JSON contains original tool-generated completeness results, software versions, lineage metadata, and assembly statistics. Prokka's GFF contains annotations and the assembled sequence after `##FASTA`. The reference FASTA and exported genome/BUSCO figures are also retained.

A new full pipeline run writes to `results_run/` by default. Stub outputs go to `results_stub/`. Both directories are ignored by Git.
