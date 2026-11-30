# Workflow connection check

From the repository root, run `nextflow run main.nf -profile local,test -stub-run`.

The 16-base FASTQ records in `data/` are synthetic fixtures for a stub run. The stubs create empty files with expected names. The reads are too short for the configured biological analysis. Use real sequencing data for a full run.

The check exercises process connections, file staging, and output publication without installing the bioinformatics tools. The default test output directory is `results_stub/`, which is ignored by Git. See the main README for the recorded validation status.

After the stub run, execute `python -m unittest discover -s tests -p 'test_*.py'` to verify published outputs, original result metrics, and interactive report dependencies. The GitHub Actions workflow also executes the analysis notebook.
