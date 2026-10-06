%% DATOS de propagacion
minstepmax_het1=[10 1 70]; %margen de variacion de la altura de et1: minimo pasos maximo en m (enunciado 3.4)
minstepmax_het2=[10 1 70]; %margen de variacion de la altura de et1: minimo pasos maximo en m (enunciado 3.4)
uve_requerida=-0.78; % uve necesaria para conseguri despejamiento suficiente (enunciado 3.4)

K=4/3;
R=6371000;
lamda=3e8/f;
d1m=d1km*1000;
d2m=d1m(end)-d1m;
d=d1m(end);

%% Cálculo de los parámetros del PASO 1 de los apartados anteriores para las alturas iniciales het1 y het2
b=(d1m.*d2m)./(2*K*R);
met1et2=(het2+ee(end)-het1-ee(1))/d;
y=met1et2*d1m+het1+ee(1);
c=ee+b-y;
R1=sqrt(lamda*d1m.*d2m/d);
uve=sqrt(2)*c./R1;

[uvemx,aux]=max(uve);

%% Cálculo de las alturas de las antenas
while uvemx>-0.78
    het1_sd_vector=minstepmax_het1(1):minstepmax_het1(2):minstepmax_het1(3);

    c_sd=uve_requerida*R1(aux)/sqrt(2);
    y_sd=(ee(aux)+b(aux))-c_sd;
    met1_sd=(y_sd-ee(1)-het1_sd_vector)/d1m(aux);
    het2_sd_vector=met1_sd*d-ee(end)+ee(1)+het1_sd_vector;
    het2_sd_vector(het2_sd_vector<minstepmax_het2(1))=minstepmax_het2(1);
    het1_sd_vector(het2_sd_vector>minstepmax_het2(3))=[];
    het2_sd_vector(het2_sd_vector>minstepmax_het2(3))=[];

    if isempty(het1_sd_vector)
        het2_sd=NaN;
        het1_sd=NaN;
        break
    else
        [~,indresultado]=min(het1_sd_vector+het2_sd_vector);
        het2_sd=ceil(het2_sd_vector(indresultado)/minstepmax_het2(2))*minstepmax_het2(2);
        het1_sd=het1_sd_vector(indresultado);
    end

    %% Cálculo de los parámetros del PASO 1 de los apartados anteriores para las alturas calculadas het1_sd y het2_sd
    met1et2=(het2_sd+ee(end)-het1_sd-ee(1))/d;
    y=met1et2*d1m+het1_sd+ee(1);
    c=ee+b-y;
    uve=sqrt(2)*c./R1;
    [uvemx,aux]=max(uve);
    minstepmax_het1=[het1_sd 1 70];
    minstepmax_het2=[het2_sd 1 70];
end

%% Representación del rayo con las alturas iniciales y con las finales
met1et2_old=(het2+ee(end)-het1-ee(1))/d;
y_old=met1et2_old*d1m+het1+ee(1);

plot(d1km,y,'b')
plot(d1km,y_old,'b--')
plot(d1km,y+R1,'c')
plot(d1km,y-R1,'c')
