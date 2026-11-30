# Repository files and result evidence

## Files and outputs

| Path | Contents |
| --- | --- |
| `main.nf` | Complete assembly, polishing, annotation, and evaluation workflow |
| `modules/` | Individual Nextflow processes with stub blocks |
| `envs/` | Tool-specific Conda environment definitions |
| `nextflow.config` | Input defaults and local/SGE execution profiles |
| `samples.example.csv` | Portable sample-sheet template with placeholder paths |
| `bac_samples.csv` | Original sample metadata and cluster read paths |
| `tests/` | Synthetic FASTQ fixtures, sample sheet, and connection-test instructions |
| `specifications.md` | Pipeline inputs, outputs, software versions, and validation considerations |
| `assembly-analysis.ipynb` | Methods, recorded results, and interpretation |
| `circos_plot/` | Circular genome visualization notebook and exported figures |
| `results/` | Selected original annotation, reference, BUSCO, and QUAST artifacts |

A complete run publishes draft and polished FASTA files under `assembly/draft/` and `assembly/polished/`, FastQC reports under `fastqc/`, and QUAST evaluations under `quast_polished/` and `quast_unpolished/`, BUSCO results under `busco_results/`, the BUSCO figure under `busco/`, the Prokka GFF at `prokka/annots/genome.gff`, and the downloaded reference under the configured output directory. Filtered reads, Bowtie2 indexes, and BAM files remain in Nextflow's task work directories. Retain `work/` when inspecting those outputs or resuming a run.

## Evaluation reports

Both `results/quast_unpolished/` and `results/quast_polished/` contain a focused selection of original QUAST outputs. Each includes a TSV summary, PDF report, interactive HTML report, Icarus viewer and its companion pages, structural-discrepancy coordinates, alignment table, classification summary, and detailed contig-analysis output.

The comparison metrics are verified against `report.tsv`. Absolute mismatch counts of 840 and 833 are verified against the `SNPs` entries in the original contig-analysis outputs. Every comparison row identifies its primary source files.

Duplicate exports and intermediate alignment files are omitted from the repository. The retained tool outputs preserve their original contents. Download the result folders to open the interactive HTML reports locally. GitHub displays the HTML source and provides a preview of the PDF reports.

