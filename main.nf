#!/usr/bin/env nextflow

nextflow.enable.types = true

// Assemble Nanopore reads, polish with Illumina reads, and evaluate the genome.

include {FASTQC} from './modules/fastqc'
include {FILTLONGER} from './modules/filtlonger'
include {FLYE} from './modules/flye'
include {BOWTIE2_INDEX} from './modules/bowtie2_index'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_SORT} from './modules/samtools'
include {PILON} from './modules/pilon'

include {BUSCO} from './modules/busco'
include {NCBI_DATASETS} from './modules/ncbi_datasets_cli'
include {QUAST} from './modules/quast'
include {QUAST as QUAST_UNPOLISHED} from './modules/quast'
include {PROKKA} from './modules/prokka'
include {BUSCO_PLOT} from './modules/busco_plot'

workflow {
    main:

    read_pairs_ch = channel.fromPath(params.reads, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            record(
                name: row.name,
                long_reads: file(row.nano, checkIfExists: true),
                short1: file(row.short1, checkIfExists: true),
                short2: file(row.short2, checkIfExists: true)
            )
        }

    fastqc_ch = read_pairs_ch.flatMap { it -> [record(name: it.name, read: it.short1), record(name: it.name, read: it.short2)]}
    
    fastqc_out = FASTQC(fastqc_ch)

    filtered_ch = FILTLONGER(read_pairs_ch)
    assembly_ch = FLYE(filtered_ch)

    bowtie2_idx_ch = BOWTIE2_INDEX(assembly_ch)

    short_read_ch = read_pairs_ch.map { it -> record(name: it.name, short1: it.short1, short2: it.short2) }

    bowtie2_align_ch = BOWTIE2_ALIGN(short_read_ch, bowtie2_idx_ch)
    bam_sort_ch = SAMTOOLS_SORT(bowtie2_align_ch)

    pilon_ch = PILON(assembly_ch, bam_sort_ch)

    prokka_ch = PROKKA(pilon_ch)

    busco_ch = BUSCO(pilon_ch)

    ref_ch = NCBI_DATASETS(params.ref_genome)

    quast_ch = QUAST(pilon_ch, ref_ch)

    quast_unpolished_ch = QUAST_UNPOLISHED(assembly_ch, ref_ch)

    busco_plot_ch = BUSCO_PLOT(busco_ch)

    publish:
    draft_assembly = assembly_ch
    polished_assembly = pilon_ch
    read_qc = fastqc_out
    quast_out = quast_ch
    quast_unpolished_out = quast_unpolished_ch
    busco_plot_out = busco_plot_ch
    busco_out = busco_ch

}

output {

    draft_assembly {
        path "assembly/draft/"
    }

    polished_assembly {
        path "assembly/polished/"
    }

    read_qc {
        path "fastqc/"
    }

    quast_out {
        path {"quast_polished/"}
    }

    quast_unpolished_out {
        path {"quast_unpolished/"}
    }

    busco_plot_out {
        path {"busco/"}
    }

    busco_out {
        path ("busco_results/")
    }

}
