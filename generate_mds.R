# Format MDS output as a covariate file for PLINK logistic regression.
#
# Input:  mds_temp.mds (from PLINK --mds-plot)
# Output: covar_mds.txt (tab-separated, with FID/IID + MDS components)

sink('generate_mds.log', append = FALSE)
print('Run generate_mds.R')

dat <- read.table('mds_temp.mds', header = TRUE)
dat <- subset(dat, select = -SOL)

write.table(dat, 'covar_mds.txt', quote = FALSE, row.names = FALSE, col.names = TRUE, sep = '\t')

print('Generated covariate file: covar_mds.txt')
print('generate_mds.R complete')
sink()
q()
