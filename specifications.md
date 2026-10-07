# Objective

A nextflow pipeline that takes paired-end short reads and long reads
and generates a polished genome assembly. This will include quality control
filtering of the long reads, followed by a draft genome assembly using the
long reads performed by Flye, and finally polishing of the draft assembly using
the short reads. To perform the polishing, the short reads will be subjected to 
quality control before being aligned to the draft genome using Bowtie2. The 
alignments will be sorted and then used by Pilon in conjuction with the draft 
assembly to produce the final genome assembly. The quality and success of the 
genome assembly will be ascertained by running PROKKA and BUSCO on the final 
assembly, and using QUAST to compare the unpolished and final assembly. 

# Inputs

Samplesheet (CSV: name, long_reads, short1, short2)

# Outputs

Per set of reads for each species (short and long)
- QC reports for short reads
- Filtered long reads
- Draft genome assembly
- Polished genome assembly
- BUSCO Outputs
- QUAST outputs for the unpolished and polished assembly
- Genome annotation output from Prokka

# Pipeline Steps

Fill in one row per process in the pipeline. Derive the step list from the Objective and Outputs
sections above. "Depends on" should name the upstream step(s) whose output this step consumes
(used for wiring channels).

| Step | Input type | Depends on |
|---|---|---|
|Short-read quality control (FASTQC)|Paired-end short-read FASTQ files, processed individually|Samplesheet inputs|
|Long-read filtering (FILTLONGER)|Long-read FASTQ file|Samplesheet inputs|
|Draft assembly (FLYE)|Filtered long-read FASTQ file|FILTLONGER|
|Assembly index construction (BOWTIE2_INDEX)|Draft assembly FASTA|FLYE|
|Short-read alignment (BOWTIE2_ALIGN)|Paired-end short-read FASTQ files and Bowtie2 assembly index|Samplesheet inputs and BOWTIE2_INDEX|
|Alignment shortin and indexing (SAMTOOLS_SORT)|Unsorted alignment BAM|BOWTIE2_ALIGN|
|Assembly polishing (PILON)|Draft assembly FASTA, sorted BAM, and BAM index|FLYE and SAMTOOLS_SORT|
|Completeness assessment (BUSCO)|Polished assembly FASTA|PILON|
|Assembly comparison (QUAST)|Draft and polished assembly FASTA files|FLYE and PILON|
|Genome annotation (Prokka)|Polished assembly FASTA|PILON|

# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. All of
the stub runs should use the name from the CSV to identify outputs by their species
of origin.

# Environment and Reproducibility
Conda environments are defined per-tool in the envs/ directory.

For each tool used in the pipeline, confirm the conda env pins an exact version (not just a
channel), and note any tool where exact pinning isn't possible (e.g., no conda-forge/bioconda
package) and how you're mitigating that.

| Tool | Env file | Version pinned? |
|---|---|---|
|Nextflow|base_env.yml|26.04.6|
|FastQC|envs/fastqc_env.yml|0.12.1|
|Filtlong|envs/filtlong_env.yml|0.3.0|
|Flye|envs/flye_env.yml|2.9.6|
|Bowtie2|envs/bowtie2_env.yml|2.5.4|
|Samtools|envs/samtools_env.yml|1.22.1|
|Pilon|envs/pilon_env.yml|1.24|
|Prokka|prokka_env.yml|1.14.6|
|BUSCO|busco_env.yml|6.0.0|
|NCBI Datasets|ncbidatasets_env.yml|18.6.0|
|Quast|quast_env.yml|5.3.0|


# Resource Requirements

Every process has been assigned a label found in `nextflow.config` that requisitions
an appropriate amount of resources. The most resource intensive steps include Bowtie2 
index creation, alignment of the short reads, draft assembly by Flye, and assembly polishing
by pilon.


# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

# Out of Scope

Validation, aggregation and interpretation of genome statistics will be done manually
in the accompanying jupyter notebook.

# Validation Table

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Long-read QC/filtering | Filtlong’s --min_length 500 --keep_percent 90 removes short reads and retains the highest-ranked 90% of bases | Medium | Compare read quality, length, and total bases before and after filtering. If too little coverage remains, the filtering should be more broad |
| Draft assembly (Flye) | Assemble filtered long reads using an input mode appropriate for the Nanopore data | Medium | Map long reads back to the assembly to check coverage and support across joins, especially near the 19 QUAST-flagged misassemblies |
| Short-read QC | Run FastQC on both read mates to assess quality and adapter contamination | Low | Review both FastQC reports. If the adapters or poor-quality bases are common, trim the reads and repeat QC |
| Short-read alignment (Bowtie2) | Align paired-end reads to the draft assembly to provide evidence for polishing | Low | Check mapping rates, properly paired reads, and coverage, and investigate low-coverage regions and discordant pairs before polishing |
| Assembly polishing (Pilon) | Use sorted, indexed short-read alignments to correct the draft assembly | Medium | Check read support for Pilon’s changes (mismatches fell from 840 to 833, but indels and misassemblies were unchanged) |
| Completeness (BUSCO) | Use genome mode with the lineage-specific alteromonas_odb12 dataset | High | Confirm the 99.6% completeness result in the detailed output, and inspect the eight missing and two duplicated marker groups |
| Assembly comparison (QUAST) | Compare both assemblies with the same reference, GCF_000172635.2, using consistent settings | Medium | Compare genome fraction, mismatches, and misassemblies, and check flagged regions against the reads to distinguish assembly errors from biological differences |
| Annotation (Prokka) | Predict genes and their functions from the polished assembly | Medium | Check GFF coordinates and gene counts, and compare selected genes with reference annotations and investigate unusually short predictions |