#!/bin/bash

## Author : Yu-Ming Lee
## Last Modified Date: 2024.06.05

# Association analysis and visualization.
# Runs allelic association, logistic regression (with covariates),
# optional permutation testing, and generates Manhattan/QQ plots.

log_file="step_3_log_$(date +%Y%m%d).txt"
touch "${log_file}"

show_help(){
	echo "Usage: $0 -i input_prefix [-c covar_file] [-a] [-p perm_value]"
	echo 
	echo "Options:"
	echo "  -i, --input    Input bfile prefix (required)"
	echo "  -c, --covar    Covariate file for logistic regression (optional)"
	echo "  -a, --adjust   Apply multiple testing correction (optional)"
	echo "  -p, --perm     Number of permutations for mperm test (optional, must be > 100)"
}

# Initialize variables
input_prefix=""
covar_file=""
adjust_value=false
declare -i perm_value=0

# Parse options
TEMP=$(getopt -o i:c:p:ah --long input:,covar:,perm:,adjust,help -n "$0" -- "$@")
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
		-a | --adjust )
			adjust_value=true
			shift
			;;
		-p | --perm )
			declare -i perm_value=$2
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

# Step 3-1: Allelic association test
if [ "${adjust_value}" = true ]; then
	plink --bfile "${input_prefix}" --assoc --adjust --allow-no-sex --out assoc_res
else
	plink --bfile "${input_prefix}" --assoc --allow-no-sex --out assoc_res
fi

mv assoc_res.assoc assoc_res.assoc.notmod
awk '!/'NA'/' assoc_res.assoc.notmod > assoc_res.assoc
cat assoc_res.log >> "${log_file}"

# Step 3-2: Logistic regression (if covariate file provided)
if [ -n "${covar_file}" ] && [ -f "${covar_file}" ]; then
	if [ "${adjust_value}" = true ]; then
		plink --bfile "${input_prefix}" --covar "${covar_file}" --hide-covar --logistic --adjust --allow-no-sex --out logi_res
	else
		plink --bfile "${input_prefix}" --covar "${covar_file}" --hide-covar --logistic --allow-no-sex --out logi_res
	fi
	cat logi_res.log >> "${log_file}"
elif [ -n "${covar_file}" ] && [ ! -f "${covar_file}" ]; then
	echo "ERROR: The file ${covar_file} doesn't exist!" >&2
	exit 1
else
	echo "No covariate file provided, skipping logistic regression" >> "${log_file}"
fi

# Step 3-3: Permutation testing (if specified)
if [ ${perm_value} -gt 100 ]; then
	plink --bfile "${input_prefix}" --assoc --mperm ${perm_value} --allow-no-sex --out assoc_perm
	cat assoc_perm.log >> "${log_file}"
elif [ ${perm_value} -ne 0 ] && [ ${perm_value} -le 100 ]; then
	echo "ERROR: mperm parameter should be > 100!" >&2
	exit 1
fi

# Step 3-4: Generate Manhattan and QQ plots for association results
Rscript --no-save plot_assoc.R
cat plot_assoc.log >> "${log_file}"

# Step 3-5: Generate Manhattan and QQ plots for logistic results (if available)
if [ -n "${covar_file}" ] && [ -f "${covar_file}" ]; then
	awk '!/'NA'/' logi_res.assoc.logistic > logi_res.assoc_2.logistic
	Rscript --no-save plot_logi.R
	cat plot_logi.log >> "${log_file}"
fi

# Rename output plots with date stamp
mv -f Manhattan_of_logistic.jpg "Manhattan_of_logistic_$(date +%Y%m%d).jpg" 2>/dev/null
mv -f QQ_of_logistic.jpg "QQ_of_logistic_$(date +%Y%m%d).jpg" 2>/dev/null
mv -f Manhattan_of_assoc.jpg "Manhattan_of_assoc_$(date +%Y%m%d).jpg" 2>/dev/null
mv -f QQ_of_assoc.jpg "QQ_of_assoc_$(date +%Y%m%d).jpg" 2>/dev/null

rm -f *.log

echo "Step 3 complete. Check output plots."
