"""Check retained scientific evidence and the normal stub-run entry point."""

import csv
from html.parser import HTMLParser
from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
METRICS = {
    "contigs": "# contigs",
    "assembly_length": "Total length",
    "contig_N50": "N50",
    "NGA50": "NGA50",
    "genome_fraction": "Genome fraction (%)",
    "duplication_ratio": "Duplication ratio",
    "misassemblies": "# misassemblies",
    "local_misassemblies": "# local misassemblies",
    "mismatches_per_100kbp": "# mismatches per 100 kbp",
    "GC": "GC (%)",
}


class LocalLinks(HTMLParser):
    def __init__(self):
        super().__init__()
        self.targets = []

    def handle_starttag(self, tag, attrs):
        self.targets.extend(value for key, value in attrs if key in ("href", "src") and value)


class ProjectChecks(unittest.TestCase):
    def test_recorded_metrics_match_original_outputs(self):
        with (ROOT / "results/assembly_metrics.tsv").open() as handle:
            metrics = list(csv.DictReader(handle, delimiter="\t"))
        for label, assembly, column in [("unpolished", "assembly", "draft"), ("polished", "pilon", "polished")]:
            folder = ROOT / "results" / f"quast_{label}"
            with (folder / "report.tsv").open() as handle:
                report = dict(csv.reader(handle, delimiter="\t"))
            stdout = (folder / "contigs_reports" / f"contigs_report_{assembly}.stdout").read_text()
            snps = re.search(r"^\s*SNPs:\s*(\d+)", stdout, re.MULTILINE)
            self.assertIsNotNone(snps)
            for row in metrics:
                with self.subTest(assembly=assembly, metric=row["metric"]):
                    expected = snps[1] if row["metric"] == "mismatches" else report[METRICS[row["metric"]]]
                    self.assertEqual(float(row[column]), float(expected))

    def test_icarus_dependencies_exist(self):
        for page in (ROOT / "results").glob("quast_*/**/*.html"):
            parser = LocalLinks()
            parser.feed(page.read_text())
            for target in parser.targets:
                if target.startswith(("http:", "https:", "//", "#", "data:", "javascript:", "mailto:")):
                    continue
                target = target.split("#")[0].split("?")[0]
                if target:
                    with self.subTest(page=page.name, target=target):
                        self.assertTrue((page.parent / target).exists())

    def test_stub_publishes_expected_outputs(self):
        expected = [
            "assembly/draft/assembly.fasta",
            "assembly/polished/pilon.fasta",
            "fastqc/illumina_R1_stub_fastqc.html",
            "fastqc/illumina_R2_stub_fastqc.html",
            "prokka/annots/genome.gff",
            "busco/BUSCO_RESULTS/plot.png",
            "busco_results/BUSCO_pilon.fasta",
            "quast_polished/pilon",
            "quast_unpolished/assembly",
        ]
        for relative in expected:
            with self.subTest(output=relative):
                self.assertTrue((ROOT / "results_stub" / relative).exists())


if __name__ == "__main__":
    unittest.main()
