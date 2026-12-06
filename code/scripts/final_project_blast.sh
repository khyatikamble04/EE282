# Final Project: Cultivating the Phyllosphere Microbiome of Salvia mellifera


# This was adapted from Mechan-Lltop et al. 2023

# use blast to compare the community sequences against the 89 isolate sequences
blastn \
  -query "/data/homezvol1/kkamble/Phyllo_project/data/raw/community/sequences.fasta" \
  -subject "/data/homezvol1/kkamble/Phyllo_project/data/work/isolates.fasta" \
  -task blastn \
  -outfmt '6 qseqid sseqid pident length qlen slen qstart qend sstart send evalue bitscore' \
  -out "/data/homezvol1/kkamble/Phyllo_project/results/tables/community_vs_isolates.tsv"

head "/data/homezvol1/kkamble/Phyllo_project/results/tables/community_vs_isolates.tsv" 

# filter the results of the blast so that it only includes sequences with at least 97% identity and 90% query coverage 
tables="$HOME/Phyllo_project/results/tables"

awk -F '\t' '$3 >= 97 && (($8 - $7 + 1) / $5) >= 0.90' \
  "$tables/community_vs_isolates.tsv" \
  > "$tables/community_vs_isolates_filtered.tsv"

cut -f1 "$tables/community_vs_isolates_filtered.tsv" | sort -u | wc -l
# resulted in 324 samples

# count how many sequences were in the original query fasta file
grep -c '^>' "$HOME/Phyllo_project/data/raw/community/sequences.fasta"
# resulted in 4447 sequences. This means that (324/4447)*100 or 7.29% of distinct community ASVs are represented by a cultured match.

# save the 324 matched IDs
tables="$HOME/Phyllo_project/results/tables"

cut -f1 "$tables/community_vs_isolates_filtered.tsv" |
  sort -u > "$tables/matched_asv_ids.txt"

wc -l "$tables/matched_asv_ids.txt"


