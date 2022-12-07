```
library(maxnet)
data(bradypus)
nrow(bradypus)  # 1116

mod <- maxnet(bradypus[ , "presence"], bradypus[ , -1])

pred <- predict(mod, newdata = bradypus)
length(pred)  # 1116 - same as nrow(bradypus)

# simulate an NA in one of the predictor variables in 'newdata':
bradypus[2, 2] <- NA

pred <- predict(mod, newdata = bradypus)

length(pred)  # 1115 - one less than nrow(bradypus) 

bradypus$pred <- predict(mod, newdata = bradypus)
# Error in `$<-.data.frame`(`*tmp*`, pred, value = c(0.119783762630692,  : 
# replacement has 1115 rows, data has 1116
```