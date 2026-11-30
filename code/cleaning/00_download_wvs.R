# ============================================================
# Descarga de la Encuesta Mundial de Valores para Ecuador
# Author: Joyce Sarmiento
# Purpose: Descargar las exportaciones en Excel de la WVS para Ecuador
#   (ronda 6, 2013, y ronda 7, 2018) desde el .zip que la autora alojó en
#   GitHub, y dejarlas en data/raw/.
# Inputs:  https://github.com/joyceliss/LIDE_ESPOL_Joyce_Sarmiento
# Outputs: los dos Excel de la WVS en data/raw/, con los nombres que
#   lista documentation/fuentes.csv
# ============================================================

# 0. Setup ----

wvs_url <- paste0(
  "https://github.com/joyceliss/LIDE_ESPOL_Joyce_Sarmiento/raw/main/",
  "Base%20de%20datos.zip"
)
wvs_zip <- "data/raw/wvs_ecuador.zip"

# 1. Download and extract ----

# El .zip trae las dos rondas en Excel. Se descomprime en data/raw/ y se
# borra el .zip para dejar solo los archivos que lee el análisis.

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

download.file(wvs_url, wvs_zip, mode = "wb")
unzip(wvs_zip, exdir = "data/raw", overwrite = TRUE)
file.remove(wvs_zip)

message("WVS 2013 y 2018 para Ecuador listas en data/raw/.")
