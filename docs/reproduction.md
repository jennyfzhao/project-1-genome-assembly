# Reproduction and execution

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

   On the original BU cluster, use `-profile cluster,conda`. That profile uses SGE and the `bf528` project allocation. Adjust it for another cluster. Local execution defaults to one CPU. The local profile reserves 36 GB for Pilon, including its 32 GB Java heap. The test profile lowers that reservation to 1 GB because stub commands create placeholders. On BU SCC, Pilon requests eight slots with 5 GB per core, providing 40 GB for its 32 GB heap. Network access is needed for environment creation, the reference download, and BUSCO lineage data.

## Explore the analysis

Open [assembly-analysis.ipynb](../assembly-analysis.ipynb) on GitHub to read the biological question, methods, recorded comparison, figures, interpretation, and proposed follow-up. Its Python cells summarize the committed BUSCO JSON, assembly metrics, and Prokka GFF using the standard library.

To rerun the notebooks locally, create the analysis environment and start Jupyter from the repository root.

```bash
conda env create -f envs/analysis_env.yml
conda activate genome-analysis
python -m ipykernel install --user --name genome-analysis --display-name "Genome analysis"
jupyter lab
```

Select the **Genome analysis** kernel. The [visualization notebook](../circos_plot/circos_plot.ipynb) reads the committed Prokka GFF and its embedded sequence. It also supports launch from `circos_plot/`. The visualization environment pins Python 3.12. Plotting dependencies are specified without an exact historical lock.

## Resource configuration

Flye and Bowtie2 receive the CPU allocation from Nextflow. SAMtools sorting uses the allocated count minus its main thread for additional threads. The BU cluster profile keeps high-resource processes at 16 CPUs and overrides Pilon to eight slots with `mem_per_core=5G`. This is a 40 GB scheduler allocation for the 32 GB heap. These are configured starting values and have not been benchmarked in a new biological run.

The BU-specific request follows the SCC memory-allocation guidance. Adjust the project allocation and scheduler options for another cluster.

- [BU SCC memory allocation](https://www.bu.edu/tech/support/research/system-usage/running-jobs/allocating-memory-for-your-job/)
- [Flye usage](https://github.com/mikolmogorov/Flye/blob/flye/docs/USAGE.md)
- [Bowtie2 manual](https://bowtie-bio.sourceforge.net/bowtie2/manual.shtml)
- [SAMtools sort manual](https://www.htslib.org/doc/samtools-sort.html)

## Automated checks

The `Validation` GitHub Actions workflow runs on pushes, pull requests, and manual dispatch. It installs Nextflow 26.04.6 and Python 3.12, runs the synthetic stub workflow, verifies recorded results and output paths, and executes the analysis notebook. Bioinformatics tools and sequencing reads are unnecessary for these checks.

Run the same checks locally from the repository root.

```bash
nextflow run main.nf -profile local,test -stub-run
python -m unittest discover -s tests -p 'test_*.py'
jupyter nbconvert --execute --to notebook assembly-analysis.ipynb --output /tmp/assembly-analysis-checked.ipynb
```

A complete biological rerun requires access to the original Nanopore and paired Illumina reads. The reference genome and retained result files alone cannot reproduce assembly from reads.
