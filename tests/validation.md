# Recorded connection test

On November 30, 2026, the command below completed with Nextflow 26.04.6 on macOS (Apple Silicon), using Java 17 and the committed synthetic fixtures.

```bash
nextflow run main.nf -profile local,test -stub-run
```

All 14 tasks completed with exit code 0. FastQC ran twice, once for each mate. Filtlong, Flye, Bowtie2 index construction, Bowtie2 alignment, SAMtools, Pilon, Prokka, NCBI Datasets, BUSCO, BUSCO plotting, and both QUAST evaluations completed their stub blocks.

The check verified published draft/polished assembly placeholders, FastQC report placeholders, the Prokka GFF placeholder, reference placeholder, BUSCO results/plot placeholders, and QUAST result directories under `results_stub/`.

The analysis notebook was also executed against the retained artifacts. BUSCO groups summed to 1,828, the embedded Prokka sequence length matched the BUSCO assembly length of 4,627,921 bp, and annotation parsing found 3,881 CDS, 16 rRNA, 71 tRNA, and one tmRNA feature.

The full bioinformatics commands were not run in this connection test. Original-read availability and tool-environment compatibility remain prerequisites for a new biological run. Original draft and polished QUAST archives were subsequently supplied. All 11 comparison metrics were verified for both assemblies against their original summary TSVs and detailed contig reports, including the 840-to-833 SNP reduction. Retained interactive viewer pages have their local companion files.

## Portfolio maintenance checks

The connection test was repeated after CPU arguments and Pilon memory settings were updated. All 14 stub tasks completed. Three automated tests verify original QUAST metrics, local HTML dependencies, and published stub outputs. The analysis notebook was executed with the same nbconvert command used in GitHub Actions.

The `Validation` workflow repeats these checks on pushes and pull requests. Resource settings have not been benchmarked in a new biological run.
