function [f_x] = F(x)
if (x >= 1.6)
    f_x = 11+log10(x)-17.6*x;
else
    f_x = -20*log10(x)-5.6488*x^1.425;
end