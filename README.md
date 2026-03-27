# GWAS Pipeline

An end-to-end Genome-Wide Association Study (GWAS) pipeline covering quality control, population stratification, association analysis, visualization, and Polygenic Risk Score (PRS) computation.

## Overview

```
Input: PLINK binary files (.bed/.bim/.fam)
                │
                ▼
┌──────────────────────────────┐
│  Step 1: Quality Control     │  Genotyping rate, MAF, HWE,
│                              │  heterozygosity, relatedness
└──────────────┬───────────────┘
               ▼
┌──────────────────────────────┐
│  Step 2: MDS Generation      │  Population stratification
│                              │  covariates (IBD → MDS)
└──────────────┬───────────────┘
               ▼
┌──────────────────────────────┐
│  Step 3: Association Analysis│  Allelic test, logistic regression,
│  & Visualization             │  permutation, Manhattan/QQ plots
└──────────────┬───────────────┘
               ▼
┌──────────────────────────────┐
│  Step 4: Base/Target Split   │  75/25 stratified split
│                              │  for PRS validation
└──────────────┬───────────────┘
               ▼
┌──────────────────────────────┐
│  Step 5: PRS (PRSice-2)      │  Polygenic Risk Score
│                              │  computation & evaluation
└──────────────────────────────┘
```

## Dependencies

- **[PLINK v1.9](https://www.cog-genomics.org/plink/)** — genetic data manipulation and association testing
- **[R](https://www.r-project.org/)** with the following packages:
  - `qqman` — Manhattan and QQ plot generation
- **[PRSice-2](https://choishingwan.github.io/PRSice/)** — Polygenic Risk Score software (download `PRSice.R` and `PRSice_linux` into the working directory)

Install the R dependency:

```r
install.packages('qqman')
```

## Quick Start

Run the entire pipeline with a single command:

```bash
bash gwas_computing -i input_prefix -o output_prefix
```

Where `input_prefix` points to your PLINK binary files (`input_prefix.bed`, `.bim`, `.fam`) containing both cases and controls with phenotype labels.

## Pipeline Steps

### Step 1: Quality Control (`step_1_qc_process.sh`)

Applies standard GWAS QC filters sequentially:

| Filter | Default | Description |
|--------|---------|-------------|
| `--geno` | 0.05 | Remove SNPs with >5% missing rate |
| `--mind` | 0.05 | Remove individuals with >5% missing rate |
| `--maf` | 0.01 | Remove SNPs with MAF < 1% |
| `--hwe` | 1e-6 | Remove SNPs failing Hardy-Weinberg test |
| Heterozygosity | ±3 SD | Remove outlier individuals |
| `--rel-cutoff` | 0.125 | Remove related individuals |

```bash
bash step_1_qc_process.sh -i input_prefix -o output_prefix [-g geno] [-m mind] [-f maf] [-r rel-cutoff]
```

### Step 2: MDS Generation (`step_2_mds_generate.sh`)

Computes Multi-Dimensional Scaling (MDS) components from genome-wide IBD estimates for population stratification correction.

```bash
bash step_2_mds_generate.sh -i input_prefix -p prune_file [-m mds_components]
```

### Step 3: Association Analysis & Plotting (`step_3_analysis_and_plotting.sh`)

Performs allelic association testing and logistic regression (with MDS covariates), with optional permutation-based significance testing. Generates Manhattan and QQ plots with genomic inflation factor (λ).

```bash
bash step_3_analysis_and_plotting.sh -i input_prefix [-c covar_file] [-a] [-p perm_value]
```

### Step 4: Base/Target Split (`step_4_split_base.sh`)

Splits samples into base (75%) and target (25%) sets with stratified sampling by case/control status, then runs association analysis on the base set for PRS input.

```bash
bash step_4_split_base.sh -i input_prefix [-c covar_file]
```

### Step 5: PRS with PRSice-2 (`step_5_PRSice.sh`)

Computes Polygenic Risk Scores on the target set using base set summary statistics.

```bash
bash step_5_PRSice.sh -b base_summary -t target_prefix [-c covar_file] -o output_prefix
```

## Project Structure

```
gwas_pipeline/
├── README.md
├── LICENSE
├── .gitignore
├── gwas_computing                     # Main pipeline script
├── step_1_qc_process.sh              # Quality control
├── step_2_mds_generate.sh            # MDS / population stratification
├── step_3_analysis_and_plotting.sh   # Association & visualization
├── step_4_split_base.sh              # Base/target split for PRS
├── step_5_PRSice.sh                  # PRSice-2 wrapper
├── check_het.R                       # Heterozygosity outlier detection
├── generate_mds.R                    # MDS covariate formatting
├── plot_assoc.R                      # Manhattan & QQ (association)
├── plot_logi.R                       # Manhattan & QQ (logistic)
└── split_base.R                      # Stratified sample splitting
```

## Notes

- The pipeline expects PLINK binary files with phenotype labels already assigned (case = 2, control = 1 in the `.fam` file). See [vcf_preprocess](https://github.com/YOUR_USERNAME/vcf_preprocess) for a companion pipeline that prepares VCF data for this workflow.
- PRSice-2 binaries (`PRSice.R` and `PRSice_linux`) are not included in this repository. Download them from the [official site](https://choishingwan.github.io/PRSice/).
- All shell scripts support `--help` for usage information.

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
