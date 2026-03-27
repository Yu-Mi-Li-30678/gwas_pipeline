# Generate Manhattan and QQ plots for allelic association results.
#
# Input:  assoc_res.assoc
# Output: Manhattan_of_assoc.jpg, QQ_of_assoc.jpg

sink("plot_assoc.log", append = FALSE)
print("Run plot_assoc.R")

check_and_install <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
  library(pkg, character.only = TRUE)
}

check_and_install('qqman')

print("Reading: assoc_res.assoc")
res_as <- read.table('assoc_res.assoc', header = TRUE)

# Manhattan plot
jpeg('Manhattan_of_assoc.jpg', width = 800, height = 600)
manhattan(res_as,
  chr = 'CHR', snp = 'SNP', bp = 'BP', p = 'P',
  col = c('orange3', 'forestgreen'),
  main = 'Manhattan plot (association)',
  annotatePval = 1e-5)
dev.off()
print("Generated: Manhattan_of_assoc.jpg")

# QQ plot with genomic inflation factor (lambda)
jpeg('QQ_of_assoc.jpg', width = 800, height = 600)
P_val <- res_as$P
z <- qnorm(P_val / 2)
lambda <- round(median(z^2, na.rm = TRUE) / 0.454, 3)

qq(res_as$P, col = 'forestgreen', main = 'QQ plot (association)')
text(x = 1, y = 4, labels = paste('lambda =', lambda))
dev.off()
print("Generated: QQ_of_assoc.jpg")

print("plot_assoc.R complete")
sink()
q()
