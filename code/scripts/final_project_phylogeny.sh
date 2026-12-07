#!/usr/bin/env bash

# setting the project folders and create the folder for the finished tree
project="$HOME/Phyllo_project"
work_dir="$project/data/work"
tree_dir="$project/results/trees"
mkdir -p "$tree_dir"

proj="$HOME/Phyllo_project"

awk '
  NR == FNR { wanted[$1] = 1; next }
  /^>/ { keep = (substr($1, 2) in wanted) }
  keep
' "$proj/data/work/genus_representative_ids.txt" \
  "$proj/data/raw/community/sequences.fasta" \
  > "$proj/data/work/genus_representatives.fasta"

# start with the FASTA file that contains one representative ASV per genus
input="$work_dir/genus_representatives.fasta"
alignment="$work_dir/genus_representatives_aligned.fasta"
tree="$tree_dir/genus_representatives.nwk"

# check input FASTA file exists and contains data
if [[ ! -s "$input" ]]; then
  echo "Missing or empty representative FASTA: $input" >&2
  exit 1
fi

# check that MAFFT is available in the current shell
if ! command -v mafft >/dev/null; then
  echo "MAFFT is unavailable in this shell." >&2
  exit 1
fi

# find FastTree under either of its common command names
if command -v FastTree >/dev/null; then
  fasttree_cmd=FastTree
elif command -v fasttree >/dev/null; then
  fasttree_cmd=fasttree
else
  echo "FastTree is unavailable in this shell." >&2
  exit 1
fi



# aligning the sequences

# write the alignment to a temporary file and send progress messages to a log
echo "Aligning representative sequences..."
mafft --auto "$input" > "${alignment}.tmp" \
  2> "$work_dir/mafft_genus_representatives.log"

# count FASTA headers before and after alignment to check the sequence count
input_count=$(grep -c '^>' "$input")
aligned_count=$(grep -c '^>' "${alignment}.tmp")

if [[ "$input_count" -ne "$aligned_count" ]]; then
  echo "Expected $input_count aligned sequences, found $aligned_count." >&2
  exit 1
fi

# move the checked alignment to its final filename
mv "${alignment}.tmp" "$alignment"




# building the phylogenetic tree from the aligned DNA sequences

echo "Building the tree from $aligned_count aligned sequences..."
"$fasttree_cmd" -nt -gtr "$alignment" > "${tree}.tmp" \
  2> "$work_dir/fasttree_genus_representatives.log"

# check that FastTree produced a nonempty file, then save it as a Newick tree
test -s "${tree}.tmp"
mv "${tree}.tmp" "$tree"
echo "Saved tree: $tree"


# from this point, continue with final_project_phylogeny.R
