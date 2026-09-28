%% DATOS de propagacion
minstepmax_het1=[]; %margen de variacion de la altura de et1: minimo pasos maximo en m
minstepmax_het2=[]; %margen de variacion de la altura de et1: minimo pasos maximo en m
uve_requerida=;% uve necesaria para conseguri despejamiento suficiente

K=; %Factor de modificacion del radio terrestre
R=earthRadius('m');
lamda=3e8/f;
d1m=d1km*1000; %distancia de cada punto a et1 en m
d2m=d1m(end)-d1m; %distancia de cada punto a et2 en m
d=d1m(end); %distancia entre et1 y et2 en m

%% Cálculo de los parámetros del PASO 1 de los apartados anteriores para las alturas iniciales het1 y het2
b=; %flecha m
met1et2=; %pendiente entre et1 y et2 en m/m
y=; %ecuacion del rayo que une et1 y et2 siguiendo la formulacion y=pendiente_tr*x+b en m
c=; %despejamiento m
R1=; %primer radio de Fresnel m
uve=; %parametro difraccion m

[uvemx,aux]=max(uve);
clearMap(viewer)
show(et1_m)
show(et2_m)
peorobs=rxaux(aux);
show(peorobs)
figure(1)
hold on
plot(d1km(aux),ee(aux)+b(aux),'ro')
plot(d1km,ee+b,'g') 
axis([0 d1km(end) min(ee)-100 max(ee)+100]);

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
    met1et2=; %pendiente entre et1 y et2  con las nuevas alturas en m/m
    y=; %ecuacion del raque une et1 y et2 siguiendo la formulacion y=pendiente_tr*x+b en m
    c=; %despejamiento m
    uve=; %parametro difraccion m
    [uvemx,aux]=max(uve);
    minstepmax_het1=[het1_sd 1 70]; 
    minstepmax_het2=[het2_sd 1 70];
end

%% Representación del rayo con las alturas iniciales y con las finales
met1et2_old=; % copiar fórmula de metlet2 calculada en línea 15
y_old=; % copiar fórmula de y calculada en línea 16

plot(d1km,y,'b')
plot(d1km,y_old,'b--')
plot(d1km,y+[0; R1; 0],'c')
plot(d1km,y-[0; R1; 0],'c')
    
    