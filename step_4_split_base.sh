#!/bin/bash

## Author : Yu-Ming Lee
## Last Modified Date: 2024.06.13

# Split samples into base (75%) and target (25%) sets for PRS computation.
# Runs association and logistic regression on the base set.

log_file="step_4_log_$(date +%Y%m%d).txt"
touch "${log_file}"

show_help(){
	echo "Usage: $0 -i input_prefix [-c covar_file]"
	echo 
	echo "Options:"
	echo "  -i, --input    Input bfile prefix (required)"
	echo "  -c, --covar    Covariate file (default: covar_mds.txt)"
}

# Initialize variables
input_prefix=""
covar_file="covar_mds.txt"

# Parse options
TEMP=$(getopt -o i:c:h --long input:,covar:,help -n "$0" -- "$@")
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
		-c | --covar )
			covar_file="$2"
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

if [ ! -f "${input_prefix}.fam" ]; then
	echo "Error: file '${input_prefix}.fam' does not exist" >&2
	exit 1
fi

## GET STARTED

# Step 4-1: Prepare sample list
cp "${input_prefix}.fam" samples.txt

# Step 4-2: Split into base (75%) and target (25%) sets
Rscript --no-save split_base.R
cat split_base.log >> "${log_file}"

# Step 4-3: Create separate PLINK binary files
plink --bfile "${input_prefix}" --keep base_id.txt --make-bed --out base
plink --bfile "${input_prefix}" --keep target_id.txt --make-bed --out target
cat base.log >> "${log_file}"
cat target.log >> "${log_file}"

# Step 4-4: Run association analysis on base set
plink --bfile base --allow-no-sex --assoc --out base_assoc
cat base_assoc.log >> "${log_file}"

if [ -f "${covar_file}" ]; then
	plink --bfile base --covar "${covar_file}" --hide-covar --allow-no-sex --logistic --out base_logi
	cat base_logi.log >> "${log_file}"
fi

echo "Step 4 complete. Output: base.{bed,bim,fam}, target.{bed,bim,fam}"
