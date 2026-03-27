# Generate Manhattan and QQ plots for logistic regression results.
#
# Input:  logi_res.assoc_2.logistic
# Output: Manhattan_of_logistic.jpg, QQ_of_logistic.jpg

sink("plot_logi.log", append = FALSE)
print("Run plot_logi.R")

check_and_install <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
  library(pkg, character.only = TRUE)
}

check_and_install('qqman')

print("Reading: logi_res.assoc_2.logistic")
res_log <- read.table('logi_res.assoc_2.logistic', header = TRUE)

# Manhattan plot
jpeg('Manhattan_of_logistic.jpg', width = 800, height = 600)
manhattan(res_log,
  chr = 'CHR', snp = 'SNP', bp = 'BP', p = 'P',
  col = c('purple', 'cyan4'),
  main = 'Manhattan plot (logistic regression)')
dev.off()
print("Generated: Manhattan_of_logistic.jpg")

# QQ plot with genomic inflation factor (lambda)
jpeg('QQ_of_logistic.jpg', width = 800, height = 600)
P_val <- res_log$P
z <- qnorm(P_val / 2)
lambda <- round(median(z^2, na.rm = TRUE) / 0.454, 3)

qq(res_log$P, col = 'forestgreen', main = 'QQ plot (logistic regression)')
text(x = 1, y = 3, labels = paste('lambda =', lambda))
dev.off()
print("Generated: QQ_of_logistic.jpg")

print("plot_logi.R complete")
sink()
q()
