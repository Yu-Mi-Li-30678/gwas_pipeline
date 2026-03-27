#!/bin/bash

## Author : Yu-Ming Lee
## Last Modified Date: 2024.06.04

# Generate MDS components for population stratification correction.
# Computes genome-wide IBD and produces MDS covariates.

log_file="step_2_log_$(date +%Y%m%d).txt"
touch "${log_file}"

show_help(){
	echo "Usage: $0 -i input_prefix -p prune_file [-o output_prefix] [-m mds]"
	echo 
	echo "Options:"
	echo "  -i, --input        Input bfile prefix (required)"
	echo "  -p, --prune_file   Pruned SNP list file, i.e. prune.in (required)"
	echo "  -o, --output       Output prefix (default: covar_mds)"
	echo "  -m, --mds          Number of MDS components (default: 6)"
}

# Initialize variables
input_prefix=""
prune_file=""
output_prefix="covar_mds"
mds="6"

# Parse options
TEMP=$(getopt -o i:o:m:p:h --long input:,output:,mds:,prune_file:,help -n "$0" -- "$@")
if [ $? != 0 ]; then
	echo "Terminating..." >&2
	exit 1
fi

eval set -- "$TEMP"

while true; do
	case "$1" in 
		-i | --input )
			input_prefix="$2"
			shift 2
			;;
		-o | --output )
			output_prefix="$2"
			shift 2
			;;
		-p | --prune_file )
			prune_file="$2"
			shift 2
			;;
		-m | --mds )
			mds="$2"
			shift 2
			;;
		-h | --help )
			show_help
			exit 0
			;;
		-- )
			shift
			break
			;;
		* )
			break
			;;
	esac
done

# Validate required options
if [ -z "${input_prefix}" ]; then
	echo "Error: input is required" >&2
	show_help
	exit 1
fi

if [ -z "${prune_file}" ]; then
	echo "Error: prune.in file is required" >&2
	show_help
	exit 1
fi

if [ ! -f "${input_prefix}.fam" ]; then
	echo "Error: file '${input_prefix}.fam' does not exist" >&2
	exit 1
fi

## GET STARTED

# Step 2-1: Compute pairwise IBD (genome-wide)
plink \
  --bfile "${input_prefix}" \
  --extract "${prune_file}" \
  --genome \
  --out "${input_prefix}_gen"
cat "${input_prefix}_gen.log" >> "${log_file}"

# Step 2-2: MDS clustering
plink \
  --bfile "${input_prefix}" \
  --read-genome "${input_prefix}_gen.genome" \
  --cluster \
  --mds-plot "${mds}" \
  --out mds_temp
cat mds_temp.log >> "${log_file}"

# Step 2-3: Format MDS output as covariate file
Rscript --no-save generate_mds.R
cat generate_mds.log >> "${log_file}"

rm -f *.log
rm -f mds_temp*

echo "Step 2 complete. Output: covar_mds.txt"
