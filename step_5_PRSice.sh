#!/bin/bash

## Author : Yu-Ming Lee

# Polygenic Risk Score (PRS) computation using PRSice-2.
# Requires PRSice.R and PRSice_linux in the working directory or PATH.
# Download from: https://choishingwan.github.io/PRSice/

log_file="step_5_log_$(date +%Y%m%d).txt"
touch "${log_file}"

show_help(){
	echo "Usage: $0 -b base -t target_prefix [-c covar_file] -o output_prefix"
	echo 
	echo "Options:"
	echo "  -b, --base      Base summary statistics file (required)"
	echo "  -t, --target    Target bfile prefix (required)"
	echo "  -c, --covar     Covariate file (optional)"
	echo "  -o, --output    Output prefix (default: PRS_output)"
}

# Initialize variables
base=""
target_prefix=""
covar_file=""
output_prefix="PRS_output"

# Parse options
TEMP=$(getopt -o b:t:c:o:h --long base:,target:,covar:,output:,help -n "$0" -- "$@")
if [ $? != 0 ]; then
	echo "Terminating..." >&2
	exit 1
fi

eval set -- "$TEMP"

while true; do
	case "$1" in 
		-b | --base )
			base="$2"
			shift 2
			;;
		-t | --target )
			target_prefix="$2"
			shift 2
			;;
		-c | --covar )
			covar_file="$2"
			shift 2
			;;
		-o | --output )
			output_prefix="$2"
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
if [ -z "${base}" ]; then
	echo "Error: base is required" >&2
	show_help
	exit 1
fi

if [ -z "${target_prefix}" ]; then
	echo "Error: target is required" >&2
	show_help
	exit 1
fi

if [ ! -f "${base}" ]; then
	echo "Error: file '${base}' does not exist" >&2
	exit 1
fi

if [ ! -f "${target_prefix}.fam" ]; then
	echo "Error: file '${target_prefix}.fam' does not exist" >&2
	exit 1
fi

## GET STARTED

if [ -n "${covar_file}" ] && [ -f "${covar_file}" ]; then
	Rscript PRSice.R \
		--prsice PRSice_linux \
		--base "${base}" \
		--target "${target_prefix}" \
		--binary-target T \
		--cov "${covar_file}" \
		--stat OR \
		--or \
		--out "${output_prefix}"
else
	Rscript PRSice.R \
		--prsice PRSice_linux \
		--base "${base}" \
		--target "${target_prefix}" \
		--binary-target T \
		--stat OR \
		--or \
		--out "${output_prefix}"
fi

cat "${output_prefix}.log" >> "${log_file}"

echo "Step 5 complete. Output: ${output_prefix}"
