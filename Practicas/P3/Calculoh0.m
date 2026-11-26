function [hisoterma] = Calculoh0(lat_exacta, lon_exacta)
%Parámetros de entrada:
% lat_exacta: latitud de la estación terrena. Latitudes sur son negativas
% lon_exacta= longitud d ela estación terrena. Longitudes oeste son
% negativas
% Parámetro de salida:
% hisoterma: altura de la isoterma h0
%---------------------------------------------------------------------
% ABRE EL FICHERO Lon.txt LEE LOS VALORES DE LAS LONGITUDES Y LOS
% ALMACENA EN LA MATRIZ Lon
%---------------------------------------------------------------------
fid = fopen('Lon.txt', 'r');
tmp = fscanf(fid, '%g %g %g', [241,121]); 
%busca los valores en el fichero y los vuelca en una matriz en 
%la que la primera fila es la distancia, la segunda el campo
%recibido a esa distancia y la tercera las pérdidas
fclose(fid);%cierra el fichero
longitud=tmp';

%---------------------------------------------------------------------
% ABRE EL FICEHRO Lat.txt LEE LOS VALORES DE LAS LATITUDES Y LOS
% ALMACENA EN LA MATRIZ Lat
%---------------------------------------------------------------------
fid = fopen('Lat.txt', 'r');
tmp = fscanf(fid, '%g %g %g', [241,121]); 
%busca los valores en el fichero y los vuelca en una matriz en 
%la que la primera fila es la distancia, la segunda el campo
%recibido a esa distancia y la tercera las pérdidas
fclose(fid);%cierra el fichero
latitud=tmp';

%------------------------------------------------------------------------
% ABRE EL FICHERO h0.txt LEE LOS VALORES DE LAS ALTURAS DE REFERENCIA h0 
%------------------------------------------------------------------------
fid = fopen('h0.txt', 'r');
tmp = fscanf(fid, '%g %g %g', [241,121]); 
%busca los valores en el fichero y los vuelca en una matriz en 
%la que la primera fila es la distancia, la segunda el campo
%recibido a esa distancia y la tercera las pérdidas
fclose(fid);%cierra el fichero
h0=tmp';


if lon_exacta<0
    lon_exacta=360+lon_exacta
end
lat=round(lat_exacta/1.5)*1.5
lon=round(lon_exacta/1.5)*1.5

for i=1:121
    if latitud(i)==lat
        indice1=i
    end
end
for j=1:241
       if longitud(indice1,j)==lon
           indice2=j
       end
end
       
hisoterma=h0(indice1,indice2)
           