# Final Project: Cultivating the Salvia mellifera Phyllosphere Microbiome

# data setup


mkdir -p ~/Phyllo_project/{data/raw,data/work,results/tables,results/figures}
cd ~/Phyllo_project

# I downloaded the data and uploaded it to the HPC3 using Cyberduck. The isolate sequences each had their own fasta file, and these files were uploaded under phyllo_project/data/raw/isolates. The community data was one file and downloaded the files under phyllo_project/data/raw/community.

# combine the 89 isolate files into one FASTA
seqkit seq -w 0 data/raw/isolates/*.fasta > data/work/isolates.fasta

# checks
grep -c ">" data/work/isolates.fasta                                # counts the number of sequences (expecting 89)
grep -c ">" data/raw/isolates/*.fasta | awk -F: '$2 != 1'           # files without exactly one sequence (should print nothing)
seqkit seq -n data/work/isolates.fasta | sort | uniq -d             # duplicate names (should print nothing)
seqkit stats data/work/isolates.fasta data/raw/community/*          # counts and lengths for both datasets
seqkit seq -n data/work/isolates.fasta | head                       # first few isolate names
seqkit seq -n data/raw/community/* | head                           # first few community names

# At this point in the flow, run code/scripts/final_project_data.R to sort through the community data to only obtain the ones we want.
