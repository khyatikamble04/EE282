# Final Project: Cultivating the Salvia mellifera Phyllosphere Microbiome

# sorting data
proj <- path.expand("~/Phyllo_project")

tab  <- read.delim(file.path(proj, "data/raw/community/Merged_OTU_Taxonomy_Table.tsv"),		#reading the taxonomy table
                   check.names = FALSE)
meta <- read.delim(file.path(proj, "data/raw/community/metadata.tsv"), comment.char = "#")	#reading the metadatatable
samples <- meta[[1]]										#converting the Sample ID column into a character vector

keep <- tab[rowSums(tab[, samples]) > 0 & tab$Domain == "Bacteria", ]				#drops features absent from samples and keeps only bacterial assignments
nrow(keep)                                   							#how many features survived? we expect 3809
writeLines(keep$Feature.ID, file.path(proj, "data/work/keep_feature_ids.txt"))			#writing into a textfile.

# from this point, continue to final_project_blast.sh
