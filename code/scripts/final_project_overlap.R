# Final Project: Cultivating the Phyllosphere Microbiome of Salivia mellifera


# read in the taxonomy table containing info about abundance of reads
proj <- path.expand("~/Phyllo_project")

abundance <- read.delim(
  file.path(proj, "data/raw/community/Merged_OTU_Taxonomy_Table.tsv"),
  row.names = 1,
  check.names = FALSE
)

# read in the community sequence data and extracting the 4447 ASV ID's 
fasta <- readLines("~/Phyllo_project/data/raw/community/sequences.fasta")
fasta_headers <- grep("^>", fasta, value = TRUE)
query_ids <- sub("^>(\\S+).*", "\\1", grep("^>", fasta, value = TRUE))

# load the 324 ASVs that matched at least one isolate
matched_ids <- readLines(
  "~/Phyllo_project/results/tables/matched_asv_ids.txt"
)

# select phyllosphere samples of Salvia mellifera
leaf_columns <- grepl("_SM_P$", names(abundance))
samples <- names(abundance)[leaf_columns]

print(samples)
stopifnot(length(samples) == 11)

# does each row's feature ID appear in each list
in_blast <- abundance$Feature.ID %in% query_ids
has_match <- abundance$Feature.ID %in% matched_ids
missing_ids <- setdiff(query_ids, abundance$Feature.ID)

print(c(
  unique_fasta_ids = length(query_ids),
  fasta_ids_missing_from_table = length(missing_ids),
  blast_asvs_found = sum(in_blast),
  matched_asvs_found = sum(in_blast & has_match)
))

# calculate the percentage of reads overlapped across the 11 SM_P samples
total_reads <- sum(as.matrix(abundance[in_blast, leaf_columns]))
matched_reads <- sum(as.matrix(abundance[in_blast & has_match, leaf_columns]))

cat("Matched ASV read overlap (%):", 100 * matched_reads / total_reads, "\n")



# testing to see how abundant a given genus is, and if any of the ASV's matched a cultured isolates

# keep  ASV's that were searched with BLAST and have read counts
asvs <- subset(abundance, in_blast & Domain == "Bacteria")
asvs$reads <- rowSums(asvs[, samples, drop = FALSE])
asvs <- asvs[asvs$reads > 0, ]
asvs$genus <- trimws(asvs$Genus)
asvs$cultured_match <- asvs$Feature.ID %in% matched_ids

# include reads from unclassified bacterial ASV's in the denominator
total_reads <- sum(asvs$reads)

# keep ASVs with an assigned genus
named_asvs <- subset(
  asvs,
  !is.na(genus) & genus != "" &
    !(tolower(genus) %in% c("uncultured", "unclassified", "unknown"))
)

# add up reads and check for at least one cultured match per genus
genus_reads <- aggregate(reads ~ genus, data = named_asvs, FUN = sum)
genus_matches <- aggregate(cultured_match ~ genus, data = named_asvs, FUN = any)

genus_table <- merge(genus_reads, genus_matches, by = "genus")
genus_table$relative_abundance_pct <- 100 * genus_table$reads / total_reads

cat("\nNumber of genera by cultured match status\n")
print(table(genus_table$cultured_match))
print(head(genus_table))


# compare the abundances of the 34 genera with a cultured match to the 600 without a cultured match via a Wilcox rank-sum test
matched <- genus_table$relative_abundance_pct[genus_table$cultured_match]
unmatched <- genus_table$relative_abundance_pct[!genus_table$cultured_match]

print(c(
  median_matched_pct = median(matched),
  median_unmatched_pct = median(unmatched)
))

print(wilcox.test(matched, unmatched, exact = FALSE))


# doing a Firth logistic regression to estimate the odds of a cultured match change when a genus is 10 times as abundant
genus_table$matched <- as.integer(genus_table$cultured_match)
genus_table$log10_abundance <- log10(genus_table$relative_abundance_pct)

fit <- logistf::logistf(matched ~ log10_abundance, data = genus_table)

print(c(
  odds_ratio_per_10x = exp(fit$coefficients["log10_abundance"]),
  lower_95 = exp(fit$ci.lower["log10_abundance"]),
  upper_95 = exp(fit$ci.upper["log10_abundance"]),
  p_value = fit$prob["log10_abundance"]
))



# boxplot comparing the relative abundances of cultured and uncultured genera on a log scale
match_status <- factor(
  genus_table$cultured_match,
  levels = c(FALSE, TRUE),
  labels = c("No qualifying match", "Cultured match")
)

# saving in both ~/Phyllo_project/results/figures and ~/EE282/output/figues
phyllo_figures <- file.path(proj, "results", "figures")
ee282_figures <- path.expand("~/EE282/output/figures")

dir.create(phyllo_figures, recursive = TRUE, showWarnings = FALSE)
dir.create(ee282_figures, recursive = TRUE, showWarnings = FALSE)

figure_name <- "genus_abundance_by_match.pdf"
figure_path <- file.path(phyllo_figures, figure_name)

pdf(figure_path, width = 6, height = 4.5)

group_counts <- table(match_status)
group_labels <- paste0(
  names(group_counts), "\n(n = ", as.integer(group_counts), ")"
)

boxplot(
  relative_abundance_pct ~ match_status,
  data = genus_table,
  log = "y",
  yaxt = "n",
  names = group_labels,
  xlab = "",
  ylab = "Genus relative abundance (%)",
  col = c("grey85", "chartreuse")
)

axis(2, at = c(0.001, 0.01, 0.1, 1, 10),
     labels = c("0.001", "0.01", "0.1", "1", "10"), las = 1)

invisible(dev.off())

stopifnot(file.copy(
  figure_path,
  file.path(ee282_figures, figure_name),
  overwrite = TRUE
))



# making a rank-abundance plot
ranked_genera <- genus_table[
  order(genus_table$relative_abundance_pct, decreasing = TRUE),
]
genus_rank <- seq_len(nrow(ranked_genera))
has_cultured_match <- ranked_genera$cultured_match

figure_name <- "genus_rank_abundance.pdf"
figure_path <- file.path(phyllo_figures, figure_name)

pdf(figure_path, width = 6.5, height = 4.5)

plot(
  genus_rank, ranked_genera$relative_abundance_pct,
  log = "y", pch = 16, cex = 0.6, col = "grey65",
  xlab = "Genus abundance rank (1 = most abundant)",
  ylab = "Genus relative abundance (%)"
)

points(
  genus_rank[has_cultured_match],
  ranked_genera$relative_abundance_pct[has_cultured_match],
  pch = 16, col = "chartreuse"
)

legend(
  "topright",
  legend = c("Cultured match", "No qualifying match"),
  col = c("chartreuse", "grey65"),
  pch = 16, bty = "n"
)

invisible(dev.off())

stopifnot(file.copy(
  figure_path,
  file.path(ee282_figures, figure_name),
  overwrite = TRUE
))



# testing how sensitive the count of 34 genera is to the BLAST identity cutoff
blast_hits <- read.delim(
  file.path(proj, "results/tables/community_vs_isolates.tsv"),
  header = FALSE,
  col.names = c(
    "query_id", "isolate_id", "identity", "alignment_length",
    "query_length", "isolate_length", "query_start", "query_end",
    "isolate_start", "isolate_end", "evalue", "bitscore"
  )
)

query_coverage <- with(
  blast_hits, (query_end - query_start + 1) / query_length
)

cutoffs <- c(95, 97, 99)
matched_genus_counts <- sapply(cutoffs, function(cutoff) {
  passing_ids <- blast_hits$query_id[
    blast_hits$identity >= cutoff & query_coverage >= 0.90
  ]

  length(unique(named_asvs$genus[named_asvs$Feature.ID %in% passing_ids]))
})

print(data.frame(
  identity_cutoff_pct = cutoffs,
  matched_genera = matched_genus_counts
)) 

# refit the firth regression at each cutoff  because it appeared that the no. of matches depends strongly on cutoff percent
sensitivity_results <- lapply(cutoffs, function(cutoff) {
  passing_ids <- blast_hits$query_id[
    blast_hits$identity >= cutoff & query_coverage >= 0.90
  ]

  matched_genera <- unique(
    named_asvs$genus[named_asvs$Feature.ID %in% passing_ids]
  )

  model_data <- genus_table
  model_data$matched <- as.integer(model_data$genus %in% matched_genera)
  model_data$log10_abundance <- log10(model_data$relative_abundance_pct)

  fit <- logistf::logistf(matched ~ log10_abundance, data = model_data)
  term <- "log10_abundance"

  data.frame(
    identity_cutoff_pct = cutoff,
    matched_genera = sum(model_data$matched),
    odds_ratio_per_10x = exp(fit$coefficients[[term]]),
    lower_95 = exp(fit$ci.lower[[term]]),
    upper_95 = exp(fit$ci.upper[[term]]),
    p_value = fit$prob[[term]]
  )
})

print(do.call(rbind, sensitivity_results), row.names = FALSE)

# visualizing sensitivity to cutoff
cutoff_summary <- do.call(rbind, sensitivity_results)
figure_name <- "matched_genera_by_cutoff.pdf"
figure_path <- file.path(phyllo_figures, figure_name)

pdf(figure_path, width = 5.5, height = 4.5)

bars <- barplot(
  cutoff_summary$matched_genera,
  names.arg = paste0(cutoff_summary$identity_cutoff_pct, "%"),
  col = c("grey75", "chartreuse", "grey75"),
  ylim = c(0, 1.15 * max(cutoff_summary$matched_genera)),
  xlab = "Minimum BLAST sequence identity",
  ylab = "Genera with a qualifying match"
)

text(bars, cutoff_summary$matched_genera,
     labels = cutoff_summary$matched_genera, pos = 3)

invisible(dev.off())
stopifnot(file.copy(
  figure_path, file.path(ee282_figures, figure_name), overwrite = TRUE
))





# phylogenetic clustering analysis

# sort by genus then by decreasing read count, adn break ties by ASV ID
ordered_asvs <- named_asvs[
  order(named_asvs$genus, -named_asvs$reads, named_asvs$Feature.ID),
]

# keep the first ASV for each genus
genus_reps <- ordered_asvs[!duplicated(ordered_asvs$genus), ]

writeLines(
  genus_reps$Feature.ID,
  file.path(proj, "data/work/genus_representative_ids.txt")
)

cat("Representative ASVs:", nrow(genus_reps), "\n")



# this part saves the link between representative ASV ID, genus, and genus level match status
tip_map <- genus_reps[, c("Feature.ID", "genus")]
tip_map$cultured_match <- tip_map$genus %in%
  genus_table$genus[genus_table$cultured_match]

write.table(
  tip_map,
  file.path(proj, "data/work/genus_tip_map.tsv"),
  sep = "\t", row.names = FALSE, quote = FALSE
)

# from this point, continue with code/scripts/final_project_phylogeny.sh


