
# Homework 4: Genome Partition Plots

# Importing sequence lengths and gc content csv files from the hw4_genome_assembly.sh script
library(ggplot2)

small <- read.csv("~/FlyBaseHW4/small_sequences_stats.csv")
large <- read.csv("~/FlyBaseHW4/large_sequences_stats.csv")

# plotting sequence lengths in a histogram

# for sequences <= 100 kb

ggplot(small, aes(x=Length)) + geom_histogram(bins = 30, fill = "blue", color = "black") +
	scale_x_log10() +
	labs(title = "Sequence Lengths Distribution for Sequences <= 100 kb", 
	     x = "Sequence Length (bp)",
	     y = "Frequency")
ggsave("output/figures/hw4_length_small.png", width = 7, height = 5)

#for sequences > 100 kb

ggplot(large, aes(x=Length)) + geom_histogram(bins = 5, fill = "blue", color = "black") +
        scale_x_log10() +
        labs(title = "Sequence Lengths Distribution for Sequences > 100 kb",
             x = "Sequence Length (bp)",
             y = "Frequency")
ggsave("output/figures/hw4_length_large.png", width = 7, height = 5)


# plotting gc content in a histogram

# for sequences <= 100 kb

ggplot(small, aes(x = GC)) +
  geom_histogram(bins = 30, fill = "blue", color = "black") +
  labs(title = "GC Content Distribution for Sequences <= 100 kb",
       x = "GC Content (%)",
       y = "Frequency")

ggsave("output/figures/hw4_gc_small.png", width = 7, height = 5)

# for sequences > 100 kb

ggplot(large, aes(x = GC)) +
  geom_histogram(bins = 5, fill = "blue", color = "black") +
  labs(title = "GC Content Distribution for Sequences > 100 kb",
       x = "GC Content (%)",
       y = "Frequency")

ggsave("output/figures/hw4_gc_large.png", width = 7, height = 5)


# sorting cumulative sequence sizes from large to small and making its histogram


