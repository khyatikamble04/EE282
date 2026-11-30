#!/usr/bin/env bash

# Homework 4: Genome Assembly using PacBio HiFi reads

# creating a directory for assembly

mkdir -p ~/FlyBaseHW4/assembly
cd ~/FlyBaseHW4/assembly

# assemble the ISO-1 Drosophila melanogaster genome. I used the getting started guide as a reference for the following command.

hifiasm -o ISO.asm -t 16 /share/fscratch/class-ecoevo282/ISO_HiFi_Shukla2025.fasta.g

# converting the primary contig assembly from GFA to FASTA

awk '/^S/{print ">"$2; print $3}' ISO.asm.bp.p_ctg.gfa > ISO.asm.bp.p_ctg.fasta

# summarizing the assembly

faSize ISO.asm.bp.p_ctg.fasta

# extracting contig lengths and sorting from largest to smallest

bioawk -c fastx '{print length($seq)}' ISO.asm.bp.p_ctg.fasta | sort -nr > assembly_lengths.txt

# calculating N50

awk '{sum += $1; if (sum >= 159127788/2) {print $1; exit}}' assembly_lengths.txt

# taking out reference scaffold lengths

cd ~/FlyBaseHW4

bioawk -c fastx '{print length($seq)}' dmel-all-chromosome-r6.69.fasta | sort -nr > reference_scaffold_lengths.txt

# extracting reference contig lengths by splitting at the Ns
bioawk -c fastx '{n = split($seq, contigs, /[Nn]+/); for (i=1; i<=n; i++) if (length(contigs[i]) > 0) print length(contigs[i])}' dmel-all-chromosome-r6.69.fasta | sort -nr > reference_contig_lengths.txt

# generating assembly contiguity plot
cd ~/EE282

Rscript code/scripts/hw4_plotCDF2.R \
~/FlyBaseHW4/assembly/assembly_lengths.txt \
~/FlyBaseHW4/reference_contig_lengths.txt \
~/FlyBaseHW4/reference_scaffold_lengths.txt \
output/figures/hw4_assembly_contiguity.png

# assessing genome completeness using compleasm

cd ~/FlyBaseHW4
compleasm run -a assembly/ISO.asm.bp.p_ctg.fasta -o compleasm_hifiasm -l diptera --odb odb10 -t 16
compleasm run -a dmel-all-chromosome-r6.69.fasta -o compleasm_reference -l diptera --odb odb10 -t 16
cat compleasm_hifiasm/summary.txt
cat compleasm_reference/summary.txt
