# Hybrid Genome Assembly of *Alteromonas macleodii*

A modular Nextflow workflow that assembles Nanopore long reads, polishes the assembly with paired-end Illumina reads, annotates genomic features, and evaluates assembly quality against a reference genome.

The analyzed genome assembled into a single 4.63 Mb contig with **99.6% BUSCO completeness**. Pilon polishing reduced reference mismatches from 840 to 833. QUAST identified 19 structural discrepancies relative to the reference, motivating further investigation of read support around these regions.

![Circular genome visualization showing coding sequences, RNA features, GC content, and GC skew](circos_plot/circos_plot.png)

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

The metrics above are recorded in the [analysis report](project-1-report.ipynb). The committed [BUSCO summary](results/busco_results/BUSCO_pilon.fasta/short_summary.specific.alteromonas_odb12.BUSCO_pilon.fasta.json) provides the underlying completeness counts. Full QUAST reports are not included in this repository.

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

The original analysis ran on Boston University's Shared Computing Cluster using Conda environments. Raw sequencing reads are external inputs. The supplied sample sheet points to the original cluster dataset, so update the paths before running elsewhere.

1. Clone this repository and enter its directory.

   ```bash
   git clone https://github.com/jennyfzhao/project-1-genome-assembly.git
   cd project-1-genome-assembly
   ```

2. Install Nextflow and Conda or Mamba. The workflow uses typed Nextflow syntax, including records and workflow outputs, so the Nextflow installation must support those features. The original report records Nextflow 26.04.6, while `envs/base_env.yml` pins 25.04.6. Resolve that version discrepancy in your execution environment before reproducing the run.

3. Prepare a sample sheet with one sample and these exact columns. `nano` supplies the long-read file.

   ```csv
   name,nano,short1,short2
   Alteromonas_macleodii,/path/to/nanopore.fastq.gz,/path/to/illumina_R1.fastq.gz,/path/to/illumina_R2.fastq.gz
   ```

4. Check process connections and expected output names using a separate output directory.

   ```bash
   nextflow run main.nf -profile local -stub-run \
     --reads /path/to/samples.csv --outdir results_stub
   ```

   Stub runs create placeholder files. Evaluate biological results using a full run.

5. Run the analysis with tool-specific Conda environments.

   ```bash
   nextflow run main.nf -profile local,conda \
     --reads /path/to/samples.csv --outdir results_run \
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
| `bac_samples.csv` | Original sample metadata and cluster read paths |
| `specifications.md` | Pipeline inputs, outputs, software versions, and validation considerations |
| `project-1-report.ipynb` | Methods, recorded results, and interpretation |
| `circos_plot/` | Circular genome visualization notebook and exported figures |
| `results/` | Selected annotation, reference, and BUSCO artifacts from the recorded run |
| `part1.nf` | Initial workflow covering read QC, long-read filtering, and draft assembly |
| `part2.nf` | Expanded workflow adding short-read alignment and polishing |
| `part3.nf` | Complete workflow, linked to `main.nf`, adding annotation and evaluation |

The three parts show successive stages of pipeline development. Each later part incorporates the earlier steps. Use `main.nf` or `part3.nf` for the complete analysis.

A complete run publishes QUAST evaluations under `quast_polished/` and `quast_unpolished/`, BUSCO results under `busco_results/`, the BUSCO figure under `busco/`, the Prokka GFF under `prokka/`, and the downloaded reference under the configured output directory. Intermediate outputs, including FastQC reports, filtered reads, assemblies, and BAM files, remain in Nextflow's task work directories. Retain `work/` when inspecting those outputs or resuming a run.

The [visualization notebook](circos_plot/circos_plot.ipynb) reads the committed Prokka GFF and its embedded sequence. It can be run from the repository root or `circos_plot/` after installing its Python dependencies.

## Interpretation and scope

The assembly recovers most conserved gene content in one contig. Polishing gives a small improvement in agreement with the reference. QUAST discrepancies may reflect assembly errors or biological differences and require inspection of the supporting reads. A single contig and a circular visualization alone do not establish chromosome circularity.

The workflow is configured for the single *A. macleodii* sample in this analysis. Several modules use fixed output names and the BUSCO lineage is set to `alteromonas_odb12`. Additional samples or species require changes to sample pairing, output naming, and lineage selection.

## Acknowledgments

Developed by Jenny Zhao using the workflow foundation and teaching materials provided by Boston University's BF528 course. The repository retains the original commit history and course-derived modules. This personal version presents the assembly workflow, analysis, and visualizations as a portfolio project.
