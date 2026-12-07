#!/usr/bin/env/bash

# Homework 4: Summarizing Partitions of a Drosophila melanogaster Genome Assembly

# create directory for the downloaded data 

dldir4=~/FlyBaseHW4
mkdir -p  $dldir4
cd $dldir4

# downloading the most recent Drosophila genome (r6.69) from FlyBase
wget "https://flybase.org/genomes/Drosophila_melanogaster/dmel_r6.69_FB2026_03/fasta/dmel-all-chromosome-r6.69.fasta.gz"
gunzip dmel-all-chromosome-r6.69.fasta.gz

# partition the genome into two parts: one with sequences less than and including 100 kb and one with sequences larger than 100 kb
bioawk -c fastx 'length($seq) <= 100000 {print ">"$name; print $seq}' dmel-all-chromosome-r6.69.fasta > small_sequences.fasta
bioawk -c fastx 'length($seq) > 100000 {print ">"$name; print $seq}' dmel-all-chromosome-r6.69.fasta > large_sequences.fasta

# summarize the two partitions of sequences
faSize small_sequences.fasta
faSize large_sequences.fasta

# calculate the lengths and gc content of the sequences and transfer it into a csv file for R later
bioawk -c fastx 'BEGIN {print "Sequence,Length,GC"} {print $name "," length($seq) "," gc($seq)*100}' small_sequences.fasta > small_sequences_stats.csv
bioawk -c fastx 'BEGIN {print "Sequence,Length,GC"} {print $name "," length($seq) "," gc($seq)*100}' large_sequences.fasta > large_sequences_stats.csv
# these steps will be used for making a histogram plot of the sequence lengths and gc content using R, found in EE282/code/scripts/hw4_genome_plots.R

# for sorting the sequence lengths, the following code extracts the lengths column from the csv file and sorts it from large to small
tail -n +2 small_sequences_stats.csv |\
       	cut -d "," -f 2 |\
       	sort -nr > small_lengths.txt
tail -n +2 large_sequences_stats.csv |\
       cut -d "," -f 2 |\
       sort -nr > large_lengths.txt

# the next part involves modifying the plotCDF utility used in class to be able to analyze all of the 1863 small sequences. The modification occurs at the following line to add 1000 and 2000 to the xsticks vector

# I copied the plotCDF utility into an Rscript so that I can modify it. The pathway for this file is as follows: EE282/code/scripts/hw4_plotCDF.R

# Changed the xticks so that the small sequence data can fit onto a plot. Added a condition so that it only does that for the small sequence data
 
# xticks <- c(1, 3, 10, 30, 100, 300, 1000, 2000)
# if (nrow(dat[[1]]) == 7) {
#    xticks <- 1:7
# }


# generating the cumulative plots
Rscript code/scripts/hw4_plotCDF.R ~/FlyBaseHW4/small_lengths.txt output/figures/hw4_cumulative_small.png
Rscript code/scripts/hw4_plotCDF.R ~/FlyBaseHW4/large_lengths.txt output/figures/hw4_cumulative_large.png
