# Cleaning

## Propósito

Descarga y limpieza de cada fuente. Un script por fuente y etapa.

## Contenido

- `00_download_wvs.R`: descarga las rondas 2013 y 2018 de la WVS para Ecuador a `data/raw/`.

## Convención de nombres

`NN_download_<fuente>.R` y `NN_clean_<base>.R`.

## Dependencias

Lee `documentation/fuentes.csv` y `data/raw/`.
