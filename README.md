# Hybrid Genome Assembly of *Alteromonas macleodii*

A modular Nextflow workflow that assembles Nanopore long reads, polishes the assembly with paired-end Illumina reads, annotates genomic features, and evaluates assembly quality against a reference genome.

The analyzed genome assembled into a single 4.63 Mb contig with **99.6% BUSCO completeness**. Pilon polishing reduced reference mismatches from 840 to 833. QUAST identified 19 structural discrepancies relative to the reference, motivating further investigation of read support around these regions.

![Circular genome visualization showing coding sequences, RNA features, GC content, and GC skew](circos_plot/circos_plot.png)

## My contributions

- Integrated the Prokka annotation, BUSCO assessment and plot, NCBI reference download, and draft/polished QUAST comparisons into the supplied Nextflow workflow.
- Refined Prokka output declarations, publication, and stub filenames to match the generated annotation.
- Created a circular genome visualization from Prokka annotations and embedded sequence, showing coding strands, RNA features, GC content, and GC skew.
- Compared assembly completeness and reference agreement, and interpreted the limited change after polishing.

The initial assembly/polishing workflow and most process modules came from BU BF528 teaching materials. The original commit history records the additions to that foundation. The portfolio revision adds portable setup instructions, published assemblies and QC reports, an executable analysis summary, and a synthetic workflow connection test.

## Results

| Metric | Draft assembly | Polished assembly |
| --- | --- | --- |
| Contigs | 1 | 1 |
| Assembly length | 4,627,921 bp | 4,627,921 bp |
| Contig N50 | 4,627,921 bp | 4,627,921 bp |
| Reference genome fraction | 98.429% | 98.429% |
| Duplication ratio | 1.001 | 1.001 |
| QUAST misassemblies | 19 | 19 |
| Mismatches per 100 kbp | 18.33 | 18.18 |
| GC content | 44.70% | 44.70% |

BUSCO recovered 1,820 of 1,828 conserved marker groups from `alteromonas_odb12`, including 1,818 single-copy and two duplicated groups. Eight groups were missing. The contig N50 exceeds the reference-aligned NGA50 of 569,118 bp, so read-level investigation remains necessary to assess structural agreement.

The [analysis report](assembly-analysis.ipynb) summarizes the results. Original [draft QUAST reports](results/quast_unpolished/), [polished QUAST reports](results/quast_polished/), and the [BUSCO summary](results/busco_results/BUSCO_pilon.fasta/short_summary.specific.alteromonas_odb12.BUSCO_pilon.fasta.json) provide the supporting evidence. All 11 metrics in the [comparison table](results/assembly_metrics.tsv) have been checked against the original QUAST summaries and detailed contig reports.

## Workflow

```mermaid
flowchart TD
    L["Nanopore reads"] --> F["Filtlong"]
    F --> A["Flye assembly"]
    S["Illumina read pairs"] --> Q["FastQC"]
    S --> B["Bowtie2 alignment"]
    A --> I["Bowtie2 index"]
    I --> B
    B --> M["SAMtools sort and index"]
    M --> P["Pilon polishing"]
    A --> P
    P --> G["Prokka annotation"]
    P --> C["BUSCO completeness"]
    C --> V["BUSCO plot"]
    A --> U["Draft QUAST evaluation"]
    P --> E["Polished QUAST evaluation"]
    R["NCBI reference"] --> U
    R --> E
```

Filtlong retains the highest-ranked 90% of bases from reads at least 500 bp long. Flye uses `--nano-hq`. Paired-end reads are aligned to the draft assembly and provide evidence for Pilon correction. Both assemblies are compared with reference accession `GCF_000172635.2`.

## Run the workflow

The original analysis ran on Boston University's Shared Computing Cluster using Conda environments. Raw sequencing reads are external inputs. The default sample-sheet template uses placeholder paths. `bac_samples.csv` retains the original cluster paths for provenance.

1. Clone this repository and enter its directory.

   ```bash
   git clone https://github.com/jennyfzhao/project-1-genome-assembly.git
   cd project-1-genome-assembly
   ```

2. Create and activate the Nextflow environment. It pins Nextflow 26.04.6 and Java 17, matching the Nextflow version recorded in the original analysis. The workflow uses the typed syntax documented in [Nextflow static typing](https://docs.seqera.io/nextflow/static-typing/).

   ```bash
   conda env create -f envs/base_env.yml
   conda activate genome-assembly
   nextflow -version
   ```

   The stub check runs with Nextflow and Java only. A full biological run creates separate Conda environments for each tool. These tool environments were used on the Linux BU cluster. Availability of all pinned tools on Apple Silicon has not been verified.

3. Copy `samples.example.csv` to `samples.csv` and replace the placeholder paths with absolute paths to your reads. Keep one sample and these exact columns. `nano` supplies the long-read file.

   ```csv
   name,nano,short1,short2
   Alteromonas_macleodii,/path/to/nanopore.fastq.gz,/path/to/illumina_R1.fastq.gz,/path/to/illumina_R2.fastq.gz
   ```

4. Run the supplied synthetic connection test from the repository root.

   ```bash
   nextflow run main.nf -profile local,test -stub-run
   ```

   The synthetic reads in `tests/data/` exercise file staging and process connections. Stub blocks create empty placeholder outputs under `results_stub/`. Use real sequencing reads for the biological analysis.

5. Run the analysis with tool-specific Conda environments.

   ```bash
   nextflow run main.nf -profile local,conda \
     --reads "$PWD/samples.csv" --outdir results_run \
     --ref_genome GCF_000172635.2 -resume
   ```

   On the original BU cluster, use `-profile cluster,conda`. That profile uses SGE and the `bf528` project allocation. Adjust it for another cluster. Local execution defaults to one CPU, and Pilon requests a Java heap of up to 32 GB. Network access is needed for environment creation, the reference download, and BUSCO lineage data.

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
| `results/` | Selected annotation, reference, and BUSCO artifacts from the recorded run |

A complete run publishes draft and polished FASTA files under `assembly/draft/` and `assembly/polished/`, FastQC reports under `fastqc/`, and QUAST evaluations under `quast_polished/` and `quast_unpolished/`, BUSCO results under `busco_results/`, the BUSCO figure under `busco/`, the Prokka GFF at `prokka/annots/genome.gff`, and the downloaded reference under the configured output directory. Filtered reads, Bowtie2 indexes, and BAM files remain in Nextflow's task work directories. Retain `work/` when inspecting those outputs or resuming a run.

## Explore the analysis

Open [assembly-analysis.ipynb](assembly-analysis.ipynb) on GitHub to read the biological question, methods, recorded comparison, figures, interpretation, and proposed follow-up. Its Python cells summarize the committed BUSCO JSON, assembly metrics, and Prokka GFF using the standard library.

To rerun the notebooks locally, create the analysis environment and start Jupyter from the repository root.

```bash
conda env create -f envs/analysis_env.yml
conda activate genome-analysis
python -m ipykernel install --user --name genome-analysis --display-name "Genome analysis"
jupyter lab
```

Select the **Genome analysis** kernel. The [visualization notebook](circos_plot/circos_plot.ipynb) reads the committed Prokka GFF and its embedded sequence. It also supports launch from `circos_plot/`. The visualization environment pins Python 3.12. Plotting dependencies are specified without an exact historical lock.

## Evaluation reports

Both `results/quast_unpolished/` and `results/quast_polished/` contain a focused selection of original QUAST outputs. Each includes a TSV summary, PDF report, interactive HTML report, Icarus viewer and its companion pages, structural-discrepancy coordinates, alignment table, classification summary, and detailed contig-analysis output.

The comparison metrics are verified against `report.tsv`. Absolute mismatch counts of 840 and 833 are verified against the `SNPs` entries in the original contig-analysis outputs. Every comparison row identifies its primary source files.

Duplicate exports and intermediate alignment files are omitted from the repository. The retained tool outputs preserve their original contents. Download the result folders to open the interactive HTML reports locally. GitHub displays the HTML source and provides a preview of the PDF reports.

## Validation status

The [recorded validation](tests/validation.md) documents the completed checks.

- The synthetic stub check completed all 14 tasks with Nextflow 26.04.6 on macOS. It checks workflow connections, file staging, and output publication.
- The analysis notebook executed successfully against the committed artifacts, including consistency checks on BUSCO totals and embedded assembly length.
- The full assembly pipeline has not been rerun during the portfolio revision. It requires external sequencing reads and compatible bioinformatics tool environments.
- Both original QUAST evaluations are included. All 11 comparison metrics were verified for each assembly, and the retained Icarus pages have their local companion files.

## Interpretation and scope

The assembly recovers most conserved gene content in one contig. Polishing gives a small improvement in agreement with the reference. QUAST discrepancies may reflect assembly errors or biological differences and require inspection of the supporting reads. A single contig and a circular visualization alone do not establish chromosome circularity.

The workflow is configured for the single *A. macleodii* sample in this analysis. Several modules use fixed output names and the BUSCO lineage is set to `alteromonas_odb12`. Additional samples or species require changes to sample pairing, output naming, and lineage selection.

## Acknowledgments

Developed by Jenny Zhao using the workflow foundation and teaching materials provided by Boston University's BF528 course. The repository retains the original commit history and course-derived modules. This personal version presents the assembly workflow, analysis, and visualizations as a portfolio project.
