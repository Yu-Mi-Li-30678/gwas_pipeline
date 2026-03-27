#!/bin/bash

## Author : Yu-Ming Lee
## Last Modified Date: 2024.06.04

# Standard GWAS Quality Control Pipeline
# Steps: genotyping rate → pruning → heterozygosity → relatedness → final QC

log_file="step_1_log_$(date +%Y%m%d).txt"
touch "${log_file}"

show_help(){
	echo "Usage: $0 -i input_prefix -o output_prefix [-g geno] [-m mind] [-f maf] [-r rel-cutoff]"
	echo 
	echo "Options:"
	echo "  -i, --input        Input bfile prefix (required)"
	echo "  -o, --output       Output bfile prefix (required)"
	echo "  -g, --geno         SNP missing rate threshold (default: 0.05)"
	echo "  -m, --mind         Individual missing rate threshold (default: 0.05)"
	echo "  -f, --maf          Minor allele frequency threshold (default: 0.01)"
	echo "  -r, --relatedness  Relatedness cutoff (default: 0.125)"
}

# Initialize variables
input_prefix=""
output_prefix=""
geno="0.05"
mind="0.05"
maf="0.01"
relatedness="0.125"

# Parse options
TEMP=$(getopt -o i:o:g:m:f:r:h --long input:,output:,geno:,mind:,maf:,relatedness:,help -n "$0" -- "$@")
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
		-g | --geno )
			geno="$2"
			shift 2
			;;
		-m | --mind )
			mind="$2"
			shift 2
			;;
		-f | --maf )
			maf="$2"
			shift 2
			;;
		-r | --relatedness )
			relatedness="$2"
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

if [ -z "${output_prefix}" ]; then
	echo "Error: output is required" >&2
	show_help
	exit 1
fi

if [ ! -f "${input_prefix}.fam" ]; then
	echo "Error: file '${input_prefix}.fam' does not exist" >&2
	exit 1
fi

## GET STARTED

# Step 1-1: Apply genotyping rate, individual missing rate, MAF, and HWE filters
plink --bfile "${input_prefix}" \
  --geno "${geno}" \
  --mind "${mind}" \
  --maf "${maf}" \
  --hwe 1e-6 \
  --allow-no-sex \
  --write-snplist \
  --make-just-fam \
  --out "${input_prefix}_qc1"
cat "${input_prefix}_qc1.log" >> "${log_file}"

# Step 1-2: LD pruning (for heterozygosity and relatedness checks)
plink --bfile "${input_prefix}" \
  --keep "${input_prefix}_qc1.fam" \
  --extract "${input_prefix}_qc1.snplist" \
  --indep-pairwise 50 5 0.2 \
  --allow-no-sex \
  --out "${input_prefix}_qc2"
cat "${input_prefix}_qc2.log" >> "${log_file}"

# Step 1-3: Compute heterozygosity rates
plink --bfile "${input_prefix}" \
  --keep "${input_prefix}_qc1.fam" \
  --extract "${input_prefix}_qc2.prune.in" \
  --allow-no-sex \
  --het \
  --out het_check
cat het_check.log >> "${log_file}"

# Step 1-4: Remove heterozygosity outliers (±3 SD)
Rscript --no-save check_het.R
cat check_het.log >> "${log_file}"

# Step 1-5: Remove related individuals
plink --bfile "${input_prefix}" \
  --keep het_valid.sample \
  --extract "${input_prefix}_qc2.prune.in" \
  --rel-cutoff "${relatedness}" \
  --allow-no-sex \
  --out "${input_prefix}_qc3"
cat "${input_prefix}_qc3.log" >> "${log_file}"

# Step 1-6: Generate final QC'd dataset
plink --bfile "${input_prefix}" \
  --extract "${input_prefix}_qc1.snplist" \
  --keep "${input_prefix}_qc3.rel.id" \
  --allow-no-sex \
  --make-bed --out "${output_prefix}"
cat "${output_prefix}.log" >> "${log_file}"

# Step 1-7: Clean up intermediate files
rm -f *.log
rm -f "${input_prefix}"_qc1*
rm -f "${input_prefix}"_qc3*
rm -f het_check*

echo "Step 1 complete. Output: ${output_prefix}.{bed,bim,fam}"
