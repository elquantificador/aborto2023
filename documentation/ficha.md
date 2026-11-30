# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** Revisitando el aborto: ¿qué piensan los ecuatorianos?
- **Autoría:** Joyce Sarmiento
- **Fecha de publicación:** 2023-05-02
- **Artículo publicado:** https://elquantificador.org/post/valores/2023-05-02-revisitando-el-aborto-que-piensan-los-ecuatorianos-en-2023/
- **Categoría:** Valores y comportamiento
- **Edición:** Febrero - Agosto 2023

## Estado

Publicado el 2023-05-02. El texto publicado está en `article/index.md` y el
PDF en `pdf/articulos/2023-05-02-aborto.pdf`. El repositorio se adaptó a la
plantilla en noviembre de 2026: `Rscript MASTER.R` corre de punta a punta y
reproduce las cinco figuras y las cifras del artículo (por ejemplo, 94 % y
89 % de no justificación en 2013 y 2018; 90,67 % en mujeres y 86,8 % en
hombres en 2018).

## Pregunta y alcance

El artículo pregunta qué piensan los ecuatorianos sobre el aborto y compara la
opinión de 2013 con la de 2018, tras la despenalización del aborto por
violación. Usa las rondas de 2013 y 2018 de la Encuesta Mundial de Valores
(WVS) para Ecuador, con cobertura nacional y personas encuestadas como unidad de
análisis. Define "no justifica" como respuestas de 1 a 6 y "justifica" como
respuestas de 7 a 10 en la escala de justificación del aborto. Para 2018
desagrega la no justificación por sexo, nivel educativo, grupo de edad y
religión. Los porcentajes no usan los pesos muestrales de la WVS.

## Requisitos

- R 4.5.2 (versión con la que se verificó la corrida).
- Paquetes de R: ggplot2 (4.0.3), patchwork (1.3.2), purrr (1.2.1), readxl
  (1.5.0), tidyverse (2.0.0).
- Conexión a internet para la descarga de la WVS. No hay pasos manuales.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Encuesta Mundial de Valores (WVS), ronda 6, Ecuador | World Values Survey Association | 2013 | Descarga automática del `.zip` que la autora alojó en GitHub | `code/cleaning/00_download_wvs.R` |
| Encuesta Mundial de Valores (WVS), ronda 7, Ecuador | World Values Survey Association | 2018 | Misma descarga automática | `code/cleaning/00_download_wvs.R` |

El script descarga las dos bases desde
`https://github.com/joyceliss/LIDE_ESPOL_Joyce_Sarmiento/raw/main/Base%20de%20datos.zip`,
un `.zip` con las exportaciones en Excel de la WVS que alojó la autora, no
desde el sitio oficial de la WVS, que pide registro para descargar. Si ese
enlace deja de funcionar, descarga las exportaciones en Excel de Ecuador desde
https://www.worldvaluessurvey.org/ y colócalas en `data/raw/` con los nombres
de `documentation/fuentes.csv`.

## Salidas

- `outputs/graphs/fig1.png`: justificación y no justificación del aborto en
  Ecuador, WVS 2013 y 2018.
- `outputs/graphs/fig2.png`: no justificación del aborto por sexo, WVS 2018.
- `outputs/graphs/fig3.png`: no justificación por nivel educativo y sexo, WVS
  2018.
- `outputs/graphs/fig4.png`: no justificación por grupo de edad y sexo, WVS
  2018.
- `outputs/graphs/fig5.png`: no justificación por religión y sexo, WVS 2018.
- `outputs/tables/session_info.txt`: registro de la corrida.
- `article/images/fig1.png` a `fig5.png`: copias publicadas. `MASTER.R` no las
  sobrescribe; coinciden con las de `outputs/graphs/`.

## Organización del código

- `code/cleaning/00_download_wvs.R`: descarga el `.zip` de la WVS y deja los
  dos Excel en `data/raw/`. Es el bloque de descarga del script original,
  que antes descomprimía en una carpeta temporal.
- `code/analysis/01_describe_aborto.R`: el script original de la autora
  (`code/analisis-aborto-2023.R`), con las rutas cambiadas a `data/raw/` y
  `outputs/graphs/` y `library()` en lugar de las instalaciones automáticas.
- `documentation/archive/report/`: el `.Rmd` original del artículo y sus
  versiones `.docx` y `.html`, sin cambios. Solo insertaban las figuras.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información.

### Revisitando el aborto: ¿qué piensan los ecuatorianos?

Repositorio del artículo *Revisitando el aborto: ¿qué piensan los ecuatorianos?* por [Joyce Sarmiento](https://github.com/joyceliss) en [El Quantificador](https://elquantificador.org/). Repositorio preliminar en el [perfil](https://github.com/joyceliss) de la autora.

#### Requisitos
- R (se recomienda usar RStudio).
- Paquetes de R que se instalarán automáticamente al ejecutar los scripts.
- Opcionalmente LaTeX para compilar el artículo en PDF.

#### Cómo reproducir el análisis
1. Clona o descarga este repositorio.
2. Ejecuta `analisis-aborto-2023.R` para replicar el análisis del artículo.
3. En `aborto-2023.Rmd`, encontrarás el texto del artículo, en caso de querer replicarlo por completo.
