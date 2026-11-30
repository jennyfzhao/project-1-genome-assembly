# Hybrid Genome Assembly of *Alteromonas macleodii*

[![Validation](https://github.com/jennyfzhao/project-1-genome-assembly/actions/workflows/validate.yml/badge.svg)](https://github.com/jennyfzhao/project-1-genome-assembly/actions/workflows/validate.yml)

A modular Nextflow workflow combining Nanopore assembly, Illumina polishing, genome annotation, and quality assessment.

**Biological question** — How completely can long reads reconstruct a bacterial genome, and how much does short-read polishing improve agreement with a reference?

The analysis produced one **4.63 Mb contig with 99.6% BUSCO completeness**. Polishing reduced reference mismatches from 840 to 833. Both assemblies retained 19 QUAST structural discrepancies, highlighting the need to evaluate contiguity, conserved gene recovery, and reference agreement together.

![Circular genome visualization showing coding sequences, RNA features, GC content, and GC skew](circos_plot/circos_plot.png)

## My contributions

- Connected Prokka annotation, BUSCO assessment and plotting, reference download, and draft/polished QUAST evaluation in the supplied workflow.
- Refined Prokka output handling and created a circular genome visualization with coding sequences, RNA features, GC content, and GC skew.
- Compared assembly quality before and after polishing, interpreted the results, and identified follow-up analyses.

The initial assembly/polishing workflow and most process modules came from Boston University's BF528 teaching materials. This repository retains that history and acknowledges the course foundation.

## Key results

| Metric | Draft | Polished |
| --- | --- | --- |
| Contigs | 1 | 1 |
| Assembly length | 4,627,921 bp | 4,627,921 bp |
| Reference genome fraction | 98.429% | 98.429% |
| QUAST misassemblies | 19 | 19 |
| Mismatches per 100 kbp | 18.33 | 18.18 |

BUSCO recovered 1,820 of 1,828 conserved marker groups. The contig N50 was 4,627,921 bp, while reference-aligned NGA50 was 569,118 bp. The reference is *A. macleodii* ATCC 27126, accession `GCF_000172635.2`. Its identity is documented by the committed reference FASTA header.

Read the [executed analysis notebook](assembly-analysis.ipynb) for methods, figures, interpretation, and follow-up. All 11 [comparison metrics](results/assembly_metrics.tsv) were verified against the original [draft](results/quast_unpolished/) and [polished](results/quast_polished/) QUAST outputs. [BUSCO results](results/busco_results/BUSCO_pilon.fasta/short_summary.specific.alteromonas_odb12.BUSCO_pilon.fasta.json) support the completeness assessment.

## Workflow

Nanopore reads are filtered with Filtlong and assembled with Flye. Illumina reads undergo FastQC, then align to the draft with Bowtie2. SAMtools prepares the alignments for Pilon polishing. Prokka annotates the polished genome, BUSCO assesses completeness, and QUAST compares both assemblies against the reference.

## Quick start

```bash
git clone https://github.com/jennyfzhao/project-1-genome-assembly.git
cd project-1-genome-assembly
conda env create -f envs/base_env.yml
conda activate genome-assembly
nextflow run main.nf -profile local,test -stub-run
```

The quick start tests workflow connections using synthetic inputs. For a biological run, provide the original Nanopore and paired Illumina FASTQ files using `samples.example.csv`. The workflow is configured for one sample and the `alteromonas_odb12` lineage.

- [Setup, full-run commands, resource settings, and automated checks](docs/reproduction.md)
- [Repository layout and result files](docs/outputs.md)
- [Pipeline specifications](specifications.md)
- [Recorded validation](tests/validation.md)

The connection test and analysis notebook have been executed. The full biological pipeline requires external sequencing reads and has not been rerun during the portfolio revision.
