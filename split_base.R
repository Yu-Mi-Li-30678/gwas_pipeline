# Split samples into base (75%) and target (25%) sets for PRS analysis.
# Stratified by case/control status to maintain phenotype ratio.
#
# Input:  samples.txt (copy of .fam file)
# Output: base_id.txt, target_id.txt

sink('split_base.log', append = FALSE)
print('Run split_base.R')

dat <- read.table('samples.txt', header = FALSE)

case <- dat[dat$V6 == 2, ]
control <- dat[dat$V6 == 1, ]

set.seed(123)
case_size <- length(case$V1)
case_target <- case[sample(1:case_size, case_size %/% 4), ]

control_size <- length(control$V1)
control_target <- control[sample(1:control_size, control_size %/% 4), ]

target <- rbind(case_target, control_target)
base <- dat[!dat$V1 %in% target$V1, ]

target <- subset(target, select = c(V1, V2))
colnames(target) <- c('FID', 'IID')

base <- subset(base, select = c(V1, V2))
colnames(base) <- c('FID', 'IID')

write.table(target, 'target_id.txt', quote = FALSE, row.names = FALSE, col.names = TRUE)
write.table(base, 'base_id.txt', quote = FALSE, row.names = FALSE, col.names = TRUE)

print('25% of samples assigned to target, 75% to base')
print('Generated: target_id.txt, base_id.txt')
print('split_base.R complete')

sink()
q()
