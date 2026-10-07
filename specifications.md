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
|Short-read alignment (BOWTIE2_ALIGN|Paired-end short-read FASTQ files and Bowtie2 assembly index|Samplesheet inputs and BOWTIE2_INDEX|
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

The rows below are a worked example from a different (RNA-seq) pipeline, shown only to illustrate
the expected format and level of detail. Replace them with rows for **this** pipeline's steps.
Delete the example table before you submit.

| Step | Parameter justification *(sample)* | Confidence *(sample)* | Validation *(sample)* |
|---|---|---|---|
| Sequencing quality control | Default FastQC parameters; adapter trimming skipped since STAR soft-clips at alignment | High | Per-base quality >Q30 across all cycles, all 3 samples |
| Alignment | Default STAR parameters, appropriate for 100bp paired-end reads | Medium | 88-92% uniquely-mapped across samples |
| Post-alignment QC | Default RSeQC settings; no strandedness flag since library prep is unstranded | Medium | >80% of reads in CDS exons + UTRs, consistent with poly-A selection |
| QC aggregation & reporting | Default MultiQC settings; no custom config needed | High | All 3 samples present in every module of the report |

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Long-read QC/filtering |Use Filtlong to filter long reads before assembly. Confirm the filtering thresholds in the module retain sufficient coverage while removing shorter or lower-quality reads.||  |
| Draft assembly (Flye) |  |  |  |
| Short-read QC |  |  |  |
| Short-read alignment (Bowtie2) |  |  |  |
| Assembly polishing (Pilon) |  |  |  |
| Completeness (BUSCO) |  |  |  |
| Assembly comparison (QUAST) |  |  |  |
| Annotation (Prokka) |  |  |  |