# Heterozygosity QC: Remove individuals with F coefficient beyond ±3 SD
#
# Input:  het_check.het (from PLINK --het)
# Output: het_valid.sample (individuals passing the filter)

sink('check_het.log', append = FALSE)
print('Run check_het.R')

dat <- read.table('het_check.het', header = TRUE)
m <- mean(dat$F)
s <- sd(dat$F)

valid <- subset(dat, F <= m + 3 * s & F >= m - 3 * s)
write.table(valid[, c(1, 2)], "het_valid.sample", quote = FALSE, row.names = FALSE)

not_valid <- dat[!dat[, 1] %in% valid[, 1], ]
print('Removed individuals:')
print(not_valid[, c(1, 2)])

print('check_het.R complete')
sink()
q()
