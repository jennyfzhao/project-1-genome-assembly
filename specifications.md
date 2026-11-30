# Pipeline Specifications

## Purpose

Assemble a bacterial genome from Nanopore long reads, polish it using paired-end Illumina reads, annotate the polished sequence, and assess completeness and reference agreement. The configured analysis targets *Alteromonas macleodii* with reference accession `GCF_000172635.2`.

## Inputs

The CSV sample sheet contains `name,nano,short1,short2`. `nano` is the Nanopore FASTQ path, and `short1` and `short2` are paired Illumina FASTQ paths. Compressed FASTQ inputs are supported by the configured tools. The current workflow is configured for one sample per run. The default sample sheet is `samples.example.csv`, which contains portable placeholders. Replace them with absolute read paths. `bac_samples.csv` retains the original cluster metadata.

## Processing steps

| Process | Input | Output | Upstream source |
| --- | --- | --- | --- |
| FASTQC | Individual Illumina FASTQ | HTML and ZIP quality reports | Sample sheet |
| FILTLONGER | Nanopore FASTQ | Filtered FASTQ | Sample sheet |
| FLYE | Filtered long reads | Draft assembly FASTA | FILTLONGER |
| BOWTIE2_INDEX | Draft assembly | Bowtie2 index directory | FLYE |
| BOWTIE2_ALIGN | Illumina pairs and assembly index | Unsorted BAM | Sample sheet and BOWTIE2_INDEX |
| SAMTOOLS_SORT | Unsorted BAM | Sorted BAM and BAI | BOWTIE2_ALIGN |
| PILON | Draft assembly and indexed alignments | Polished FASTA | FLYE and SAMTOOLS_SORT |
| PROKKA | Polished assembly | Genome GFF with embedded sequence | PILON |
| BUSCO | Polished assembly | Completeness results directory | PILON |
| BUSCO_PLOT | BUSCO results | Completeness figure | BUSCO |
| NCBI_DATASETS | Reference accession | Reference FASTA | Configuration |
| QUAST | Polished assembly and reference | Evaluation reports | PILON and NCBI_DATASETS |
| QUAST_UNPOLISHED | Draft assembly and reference | Evaluation reports | FLYE and NCBI_DATASETS |

FastQC assesses the short reads. The implemented workflow aligns the supplied reads directly to the draft assembly. Filtlong applies `--min_length 500 --keep_percent 90`, Flye uses `--nano-hq`, and BUSCO uses genome mode with `alteromonas_odb12`.

## Software environments

| Tool | Environment file | Pinned version |
| --- | --- | --- |
| Nextflow | `envs/base_env.yml` | 26.04.6 |
| OpenJDK | `envs/base_env.yml` | 17 |
| FastQC | `envs/fastqc_env.yml` | 0.12.1 |
| Filtlong | `envs/filtlong_env.yml` | 0.3.0 |
| Flye | `envs/flye_env.yml` | 2.9.6 |
| Bowtie2 | `envs/bowtie2_env.yml` | 2.5.4 |
| SAMtools | `envs/samtools_env.yml` and `envs/bowtie2_env.yml` | 1.22.1 |
| Pilon | `envs/pilon_env.yml` | 1.24 |
| Prokka | `envs/prokka_env.yml` | 1.14.6 |
| BUSCO | `envs/busco_env.yml` | 6.0.0 |
| NCBI Datasets | `envs/ncbidatasets_env.yml` | 18.6.0 |
| QUAST | `envs/quast_env.yml` | 5.3.0 |

The base environment now pins Nextflow 26.04.6, matching the recorded methods and supporting the typed process syntax. Tool versions are pinned directly, while transitive dependencies, QUAST's setuptools dependency, and remotely downloaded databases are not fully locked.

## Execution and published outputs

`main.nf` is the complete workflow and imports its processes from `modules/`. The `local,conda` profile runs processes locally with Conda environments. The `cluster,conda` profile uses SGE, the `bf528` allocation, and the `omp` parallel environment. High-resource processes request 16 CPUs on the cluster profile. Pilon overrides this to eight slots with `mem_per_core=5G`, a 40 GB allocation for its 32 GB Java heap. The local profile reserves 36 GB for Pilon. The test profile uses 1 GB for its placeholder commands. Flye and Bowtie2 receive their allocated CPU counts, and SAMtools sorting receives the allocation minus one as its additional-thread count. These resource settings have not been benchmarked in a new biological run.

Workflow outputs publish the draft and polished assemblies, FastQC reports, polished and draft QUAST directories, BUSCO results, and BUSCO figure. Process-level publication copies the reference FASTA and Prokka GFF. Filtered reads, assembly indexes, and alignment files remain in the Nextflow work directory. Prokka generates additional annotation files in its task directory, but the module declares and publishes the GFF only.

Selected recorded outputs are committed under `results/`. Selected original QUAST outputs are included in `results/quast_polished/` and `results/quast_unpolished/`. All 11 comparison metrics are verified for both assemblies against summary TSVs and detailed contig reports. Icarus companion pages, alignment tables, and misassembly coordinates are retained.

## Quality assessment

| Step | Recorded result or parameter | Follow-up assessment |
| --- | --- | --- |
| Long-read filtering | Minimum 500 bp and highest-ranked 90% of bases | Compare read quality, length, and retained coverage |
| Short-read QC | FastQC on both read mates | Review adapter contamination and base quality |
| Alignment | Paired-end reads mapped to the draft | Check mapping rates, proper pairing, and coverage |
| Polishing | Mismatches reduced from 840 to 833 | Inspect read support for corrected bases |
| Completeness | 1,820 of 1,828 BUSCO groups complete | Investigate eight missing and two duplicated groups |
| Reference comparison | 98.429% genome fraction and 19 misassemblies | Inspect reads across flagged regions |
| Annotation | Prokka GFF with embedded genome sequence | Review feature coordinates and gene predictions |

Stub runs check process connections and expected output paths using placeholders. Full-run outputs and supporting reads are needed to assess assembly quality. `assembly-analysis.ipynb` summarizes the recorded run and computes summaries of retained artifacts. The synthetic stub test completed all 14 tasks with Nextflow 26.04.6 on macOS. The full biological pipeline requires the external reads and has not been rerun in this revision. The current workflow requires further sample-keyed pairing and output naming changes for multiple samples.
