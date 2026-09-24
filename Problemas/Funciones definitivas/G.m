function [g_y] = G(y, beta)
if (beta*y <= 2)
    g_y = 20*log10(beta*y+0.1*(beta*y)^3);
else
    g_y = 17.6*sqrt(beta*y-1.1)-5*log10(beta*y-1.1)-8;
end
end