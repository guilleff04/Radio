function [Lad, Lad_dif, Lad_ref, Lad_atm, Lbf] = Calcular_Lad(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst)

    [Lbf, Lad_atm] = Calcular_Lb_std(lambda, d, f);

    if (Obst == 1)
        Lad_dif = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo);
        Lad = Lad_dif+Lad_atm;
        Lad_ref = 0;
    else
        [Lad_ref, Lad_dif] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal);
        Lad = Lad_dif+Lad_ref+Lad_atm;
    end
    fprintf("Lad = %d dB.\n", Lad);
end
