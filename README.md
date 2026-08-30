# ECCB 2026 Poster: _A synthetic data framework for evaluating structural variant callers in tumor-normal long-read sequencing_

- [Abstract](#abstract)
- [Poster](#poster)
- [Code](#code)

## Abstract

Structural variants (SVs) are genomic alterations encompassing deletions, insertions, and segment rearrangements, ranging from kilobases to entire chromosomes. Yet they remain understudied compared to single nucleotide variants, largely because short-read sequencing technologies struggle to resolve complex genomic regions. The emergence of long-read sequencing has transformed this landscape, dramatically improving SV detection capabilities.

Despite these advancements, benchmarking SV callers in tumor-normal settings presents a major challenge: real biological datasets require costly, time-consuming experimental procedures and often lack a reliable ground truth. In silico approaches offer a powerful alternative, allowing controlled, reproducible evaluation where the true variant landscape is fully known.

In this work, we developed a pipeline to generate synthetic tumor-normal long-read sequencing datasets with defined SV profiles, and used them to systematically benchmark long-read SV calling tools. Notably, no consensus has yet emerged on a gold-standard method for somatic SV detection, making rigorous and reproducible benchmarking efforts particularly critical. Analyses were focused on large SVs inspired by the genomic landscape of Multiple Myeloma, enabling our results to directly inform variant detection decisions in an ongoing real-world research study on this disease.

This framework provides a scalable, bias-controlled solution for evaluating SV callers, with direct implications for the design of somatic variant detection pipelines in cancer genomics.

Co-authors: Fátima Di Domenico Al-Shahrour, Tomás Di Domenico

## Poster

![poster](poster_eccb26_fvillena.jpg)

## Code

- [visor-simulations](https://github.com/villena-francis/visor-simulations): a 
Snakemake workflow that simulates long-read sequencing data of human genomes with 
somatic structural variations (SVs) using 
**[VISOR](https://github.com/davidebolo1993/VISOR)**, allowing for 
low-cost and accurate estimation of the precision and recall of SV calling methods.

- [bascecalling-ont](https://github.com/villena-francis/basecalling_ont). This Snakemake workflow processes Oxford Nanopore Technologies (ONT) raw reads (POD5 format) through basecalling and quality control, supporting both DNA and RNA sequencing data.

- [wgs-variation_ont](https://github.com/villena-francis/wgs-variation_ont). This Snakemake workflow analyzes Oxford Nanopore Technologies (ONT) whole genome sequencing data, covering genomic and epigenomic variation. It takes pre-basecalled BAM files as input (basecalling is handled by a separate pipeline, basecalling_ont) and performs alignment, methylation analysis, and structural variant detection.

