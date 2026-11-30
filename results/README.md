# Recorded analysis artifacts

`quast_unpolished/` and `quast_polished/` contain selected original QUAST outputs supplied by Jenny Zhao. Each folder retains summary reports, interactive visualizations, structural-discrepancy coordinates, alignment evidence, and detailed contig-analysis output. Folder READMEs describe the retained files.

All 11 metrics in `assembly_metrics.tsv` were verified against these original outputs for both assemblies. Absolute mismatch counts come from the `SNPs` entries in the detailed contig reports. Other comparison metrics come from `report.tsv`. Every table row identifies its source files.

The original archives contained 47 tool files per evaluation. Each curated folder retains ten tool files plus a README. Duplicate exports, separate plot PDFs, redundant assembly FASTA copies, and intermediate alignment files were omitted. The original contents of retained tool files are preserved.

The BUSCO JSON contains original completeness results and assembly statistics. Prokka's GFF contains annotations and the assembled sequence after `##FASTA`. The reference FASTA and exported genome/BUSCO figures are also retained.

New biological runs write to `results_run/` by default. Stub outputs go to `results_stub/`. Both directories are ignored by Git.
