
# https://en.wikipedia.org/wiki/Receiver_operating_characteristic

# True Positive Rate = TP/P
# @param x tibble with columns pres (0/1) and pred (0-1) 
# @param threshold, numeric values at or above are 'positive' predictions
# @return vector of TPR
TPR <- function(x, threshold = seq(from = 0, by = 0.01, length = 100)){
  present <- x$pres > 0
  P <- sum(present)
  TP <- sapply(threshold,
               function(thresh, present = NULL) {
                 sum(x$pred >= thresh & present)
               }, present = present)
  TP/P
}

# False Positive Rate = FP/N
# @param x tibble with columns pres (0/1) and pred (0-1) 
# @param threshold, numeric values at or above are 'positive' predictions
# @return vector of FPR
FPR <- function(x, threshold = seq(from = 0, by = 0.01, length = 100)){
  negative <- x$pres <= 0
  N <- sum(negative)
  FP <- sapply(threshold,
               function(thresh, negative = NULL) {
                 sum(x$pred >= thresh & negative)
               }, negative = negative)
  FP/N
}

# Compute the AUC for ROC values
#
# @param x vector of \code{TPR} or \code{ROC} object
# @param y vector of \\code{FPR} or ignored if \code{x} inherits from class \code{ROC}
# @return numeric Area Under Curve
AUC <- function(x, y){
  if (inherits(x, "ROC")){
    return(AUC(x$tpr, x$fpr))
  }
  r <- range(y)
  mean(x)/(r[2]-r[1])
}

# Compute Receiver Operator Curve (ROC) space values 
# 
# @param x tibble with columns pres (0/1) and pred (0-1) 
# @return data frame of class ROC with variables \code{tpr} and \code{fpr}
ROC <- function(x, threshold = seq(from = 0, by = 0.01, length = 100)){
  roc <- dplyr::tibble(
    tpr = TPR(x, threshold = threshold),
    fpr = FPR(x, threshold = threshold))
  class(roc) <- c("ROC", class(roc))
  roc
}


plot.ROC <- function(x,
                     xlab = "False Positive Rate (Specificity)",
                     ylab = "True Positive Rate (Sensitivity", 
                     title = "ROC",
                     ...){
  on.exit({
    par(opar)
  })
  opar <- par(no.readonly = TRUE)
  plot(x$fpr, x$tpr, type = "S",
       xlab = xlab, ylab = ylab, main = title, 
       asp = 1,
       xlim = c(0,1),
       ylim = c(0,1), 
       xaxs = "r", 
       yaxs = "r")
  segments(0,0,1,1, col = 'grey')
  text(1,0, sprintf("AUC: %0.3f", AUC(x)),
       adj = c(1,0))
  
}

qplot.ROC <- function(x,
                      xlab = "False Positive Rate (Specificity)",
                      ylab = "True Positive Rate (Sensitivity", 
                      title = "ROC",
                      ...){
  
  auc <- dplyr::tibble(
    tx = 1,
    ty = 0, 
    label = sprintf("AUC: %0.3f", AUC(x)))
  ggplot2::ggplot(data = x,
                  ggplot2::aes(x = fpr, y = tpr)) + 
    ggplot2::geom_step(colour = "black") + 
    ggplot2::geom_segment(ggplot2::aes(x = 0, y = 0, xend = 1, yend = 1), colour = "grey") +
    ggplot2::labs(x = xlab, y = ylab, ...) +
    ggplot2::coord_fixed() + 
    ggplot2::annotate("text", x = auc$tx, y=auc$ty, label = auc$label, 
                      hjust = 1, vjust = 0) 
  
  
}

