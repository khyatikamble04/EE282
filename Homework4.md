# Homework 4: Pipelines, Plotting, and Genome Assembly

**Khyati Kamble**

## Summarize Partitions of a Genome Assembly

### Calculating the total number of nucleotides, N's, and sequences for each partition

I first partitioned the *Drosophila* genome into two: sequences with less than and including 100 kilobases and sequences more than 100 kilobases. The total number of nucleotides, N's, and sequences for both partitions are written below.

| Statistic Type	| <= 100 kb	| > 100 kb	|
|:----------------------|---------------|---------------|
| Total Nucleotides	| 6,178,042	| 137,547,960	|
| Total N's		| 662,593	| 490,385	|
| Total no of sequences	| 1,863		| 7		|

### Creating plots for sequence lengths, GC%, and cumulative sequences sizes from largest to smallest

In order to do this, I had to modify the PlotCDF utility to be able to use it for the 1863 small sequences. The modification I made was from

`xsticks <- c(1, 3, 10, 30, 100, 300)`

to 

`xsticks <- c(1, 3, 10, 30, 100, 300, 1000, 2000)` . 

Additionally, since this would alter the scale of the x-axis for both plots of the cumalative sequence size, I added a condition so that the change only applies for the part of the data with small sequences as follows.

```
if (nrow(dat[[1]]) == 7) {
    xticks <- 1:7
}
```

In order to do this, I made a copy of the PlotCDF utility found in bin/plotCDF in a file found [here](EE282/code/scripts/hw4_plotCDF.R)

The plots are found below.

#### Sequence Length Distribution

##### sequences <= 100 kb

![Small sequences length distribution](output/figures/hw4_length_small.png)

##### sequences > 100 kb

![Large sequences length distribution](output/figures/hw4_length_large.png)

#### GC% Distribution

##### sequences <= 100 kb

![Small sequences GC distribution](output/figures/hw4_gc_small.png)

##### sequences > 100 kb

![Large sequences GC distribution](output/figures/hw4_gc_large.png)

#### Cumulative Sequence Lengths

##### sequences <= 100 kb

![Small cumulative size](output/figures/hw4_cumulative_small.png)

##### sequences > 100 kb

![Large cumulative size](output/figures/hw4_cumulative_large.png)

The bash part of this half of this assignment can be found [here](code/scripts/hw4_genome_summary.sh). This was mostly for the summary statistics and for transforming the data so that they can be used in R to generate a plot.

The R script I used for this part of assignment is [here](code/scripts/hw4_genome_plots.R)


## Genome Assembly and Assessment

Using `hifiasm`, I assembled a genome found [here in /share/fscratch/class-ecoevo282/ISO_HiFi_Shukla2025.fasta.gz](/share/fscratch/class-ecoevo282/ISO_HiFi_Shukla2025.fasta.gz)

### Calculating and comparting N50

I calculated the N50 of this genome to be 21,715,751 bp (so around 21.7 Mb), while the *Drosophila melanogaster* [community reference's contig](https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001215.4/) N50 was 21.5 Mb.This is a higher value than the community contig.

### Comparing Assembly Contiguity

I obtained the reference scaffold from from the *Drosophila melanogaster* reference genome (r6.69) downloaded from FlyBase. I obtained the reference contig lengths by splitting the reference scaffold sequences at repeats of Ns with `bioawk`. The lengths were sorted from largest to smallest and plotted with a separately modified version of the plotCDF utility [here](code/scripts/hw4_plotCDF2.R). The plot is shown below.

![Assembly contiguity plot](output/figures/hw4_assembly_contiguity.png) 

### Assessing the Assemblies

Using compleasm, I assessed the Hifiasm assembly and the Flybase reference assembly. The scores are shown below:

| Compleasm score | Hifiasm assembly | FlyBase reference |
|-----------------|-----------------:|------------------:|
| Single-copy     | 99.63%           | 99.70%            |
| Duplicated      | 0.24%            | 0.30%             |
| Fragmented      | 0.00%            | 0.00%             |
| Interspaced     | 0.00%            | 0.00%             |
| Missing         | 0.12%            | 0.00%             |
| Total orthologs | 3285             | 3285              |

The script for the genome assembly and assessment section can be found [here](code/scripts/hw4_assembly.sh).
