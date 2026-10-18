function [g_y] = G(y)
if (y <= 2)
    g_y = 20*log10(y+0.1*(y)^3);
else
    g_y = 17.6*sqrt(y-1.1)-5*log10(y-1.1)-8;
end
end