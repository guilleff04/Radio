function [Lb] = Calcular_Lb(d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst)

[Lbf, Lad_atm] = Calcular_Lb_std(d, f);

if (Obst == 1)
    Lad_dif = Calcular_Lad_dif(d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo);
    Lb = Lad_dif+Lad_atm+Lbf;
else
    [Lad_ref, Lad_dif_te] = Calcular_Lad_ref(d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal);
    Lb = Lad_dif_te+Lad_ref+Lad_atm+Lbf;
end
fprintf("Lb = %d dB.\n", Lb);

end
