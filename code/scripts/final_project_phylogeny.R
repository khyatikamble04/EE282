proj <- path.expand("~/Phyllo_project")

# load in the table written by final_project_overlap.R
# each row links a representative ASV ID to its genus and match status
tip_map <- read.delim(file.path(proj, "data/work/genus_tip_map.tsv"))

# read the FastTree output; the tip labels are representative ASV IDs
genus_tree <- ape::read.tree(
  file.path(proj, "results/trees/genus_representatives.nwk")
)

# check that IDs are unique in both files and that both contain the same IDs
# setequal() allows the tree tips and table rows to be in different orders
tip_ids <- genus_tree$tip.label

stopifnot(
  !anyDuplicated(tip_ids),
  !anyDuplicated(tip_map$Feature.ID),
  setequal(tip_ids, tip_map$Feature.ID)
)


# get the representative ASV IDs for genera with a qualifying cultured match
matched_tips <- tip_ids[tip_ids %in% tip_map$Feature.ID[tip_map$cultured_match]]
cat("Tree tips:", length(tip_ids), "| Matched genera:", length(matched_tips), "\n")


# calculate the average branch distance between distinct pairs of tips
distances <- ape::cophenetic.phylo(genus_tree)
mean_pairwise_distance <- function(ids) {
  pair_distances <- distances[ids, ids, drop = FALSE]
  mean(pair_distances[upper.tri(pair_distances)])
}

observed_mpd <- mean_pairwise_distance(matched_tips)

# compare with 1,000 random groups of the same size
set.seed(42)
random_mpd <- replicate(1000, {
  random_tips <- sample(tip_ids, length(matched_tips), replace = FALSE)
  mean_pairwise_distance(random_tips)
})

# count random groups that were at least as closely clustered
p_clustering <- (1 + sum(random_mpd <= observed_mpd)) /
  (1 + length(random_mpd))

print(c(
  observed_mpd = observed_mpd,
  mean_random_mpd = mean(random_mpd),
  p_clustering = p_clustering
))


# visualizing this

phyllo_figures <- file.path(proj, "results", "figures")
ee282_figures <- path.expand("~/EE282/output/figures")

dir.create(phyllo_figures, recursive = TRUE, showWarnings = FALSE)
dir.create(ee282_figures, recursive = TRUE, showWarnings = FALSE)

figure_name <- "phylogenetic_clustering.pdf"
figure_path <- file.path(phyllo_figures, figure_name)

# include the observed distance even if it falls outside the random values
pdf(figure_path, width = 6.5, height = 4.5)
hist(
  random_mpd,
  breaks = 25,
  xlim = range(c(random_mpd, observed_mpd)),
  main = "",
  xlab = "Mean pairwise phylogenetic distance",
  ylab = "Number of random groups",
  col = "grey85",
  border = "white"
)

abline(v = observed_mpd, col = "chartreuse", lwd = 2)
legend(
  "topleft",
  legend = sprintf("Observed = %.3f", observed_mpd),
  col = "#34823B", lwd = 2, bty = "n"
)

invisible(dev.off())
stopifnot(file.copy(figure_path, ee282_figures, overwrite = TRUE))



# making a phylogenetic tree
figure_name <- "genus_phylogeny_cultured_matches.pdf"
figure_path <- file.path(phyllo_figures, figure_name)

pdf(figure_path, width = 8, height = 8)

ape::plot.phylo(
  genus_tree,
  type = "fan",
  show.tip.label = FALSE,
  edge.color = "grey65",
  edge.width = 0.5
)

# mark tips representing genera with a qualifying cultured match
ape::tiplabels(
  tip = which(genus_tree$tip.label %in% matched_tips),
  pch = 19,
  col = "chartreuse",
  cex = 0.6
)

legend(
  "bottomleft",
  legend = "Genus with a cultured match",
  pch = 19,
  col = "chartreuse",
  bty = "n"
)

invisible(dev.off())
stopifnot(file.copy(figure_path, ee282_figures, overwrite = TRUE))
