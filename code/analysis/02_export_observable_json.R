# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Recalcular los porcentajes de los cinco gráficos del artículo con
#   los mismos cortes de 01_describe_aborto.R (no justifica: respuestas del
#   1 al 6; justifica: del 7 al 10) y escribirlos como JSON para los
#   gráficos de Observable Plot del sitio de El Quantificador.
# Inputs:  data/raw/F00010936-WVS_Wave_7_Ecuador_Excel_v2.0.xlsx,
#   data/raw/F00007586-WV6_Data_Ecuador_Excel_v20201117.xlsx
# Outputs: outputs/observable/grafico1.json a outputs/observable/grafico5.json
# ============================================================

# 0. Setup ----

library(tidyverse)
library(readxl)
library(jsonlite)

article_slug <- "aborto-2023"
source_script <- "code/analysis/02_export_observable_json.R"
output_dir <- "outputs/observable"

# Colores por defecto de ggplot2 que usan las imágenes publicadas.

answer_palette <- list("Justifica" = "#F8766D", "No justifica" = "#00BFC4")
bar_colour <- "#F8766D"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

wvs_2018 <- read_excel("data/raw/F00010936-WVS_Wave_7_Ecuador_Excel_v2.0.xlsx")
wvs_2013 <- read_excel("data/raw/F00007586-WV6_Data_Ecuador_Excel_v20201117.xlsx")

# 2. Prepare data ----

# Las respuestas negativas son códigos de no respuesta: en 2013 se conservan
# como "No Aplica" en el denominador y en 2018 se excluyen, como en
# 01_describe_aborto.R. 2018 también excluye educación y religión faltantes.

classify_answer <- function(score) {
  case_when(
    score >= 1 & score <= 6 ~ "No justifica",
    score >= 7 ~ "Justifica",
    score < 1 ~ "No Aplica"
  )
}

answers_2013 <- tibble(
  respuesta = classify_answer(wvs_2013$`V204: Justifiable: Abortion`)
)

answers_2018 <-
  tibble(
    sexo = wvs_2018$`Q260: Sex`,
    edad_intervalos = wvs_2018$`X003R: Age recoded (6 intervals)`,
    nivel_educativo = wvs_2018$`Q275R: Highest educational level: Respondent (recoded into 3 groups)`,
    religion = wvs_2018$`Q289: Religious denominations - major groups`,
    aborto = wvs_2018$`Q184: Justifiable: Abortion`
  ) |>
  filter(aborto >= 1, nivel_educativo >= 0, religion >= 0) |>
  mutate(
    respuesta = classify_answer(aborto),
    sexo = recode(as.character(sexo), "1" = "Hombre", "2" = "Mujer"),
    panel = recode(sexo, Hombre = "Encuestados hombres", Mujer = "Encuestadas mujeres")
  )

# 3. Calculate estimates ----

format_percent <- function(share, digits) {
  paste0(str_replace(as.character(round(100 * share, digits)), fixed("."), ","), "%")
}

# Gráfico 1: porcentaje de cada respuesta sobre todas las personas de la ronda.

answer_shares <-
  bind_rows(
    answers_2013 |> mutate(anio = "Año 2013"),
    answers_2018 |> select(respuesta) |> mutate(anio = "Año 2018")
  ) |>
  count(anio, respuesta) |>
  mutate(share = n / sum(n), .by = anio) |>
  transmute(
    anio,
    respuesta,
    porcentaje = round(100 * share, 2),
    etiqueta = format_percent(share, 0)
  )

# Gráficos 2 a 5: porcentaje que no justifica el aborto dentro de cada grupo.

no_justification <- function(data, group_vars) {
  data |>
    count(across(all_of(group_vars)), respuesta) |>
    mutate(share = n / sum(n), .by = all_of(group_vars)) |>
    filter(respuesta == "No justifica") |>
    mutate(
      porcentaje = round(100 * share, 2),
      etiqueta = format_percent(share, 2)
    ) |>
    select(all_of(group_vars), porcentaje, etiqueta)
}

by_sex <- no_justification(answers_2018, "sexo")

by_education <-
  no_justification(answers_2018, c("panel", "nivel_educativo")) |>
  mutate(nivel_educativo = recode(
    as.character(nivel_educativo),
    "1" = "Inferior", "2" = "Medio", "3" = "Superior"
  ))

by_age <-
  no_justification(answers_2018, c("panel", "edad_intervalos")) |>
  mutate(edad_intervalos = recode(
    as.character(edad_intervalos),
    "1" = "16 a 24 años", "2" = "25 a 34 años", "3" = "35 a 44 años",
    "4" = "45 a 54 años", "5" = "55 a 64 años", "6" = "Mayor a 65 años"
  ))

by_religion <-
  no_justification(answers_2018, c("panel", "religion")) |>
  mutate(religion = recode(
    as.character(religion),
    "0" = "No creyente", "1" = "Catolico", "2" = "Protestante",
    "3" = "Ortodoxo", "8" = "Otro Cristiano", "9" = "Otro"
  ))

# 4. Write outputs ----

caption_2018 <- paste(
  "Los porcentajes muestran la proporción de personas que no justifican el",
  "aborto, de acuerdo con las preguntas correspondientes de la WVS 2018, que",
  "puntúan del 1 al 10 el grado de justificación del aborto para los",
  "encuestados, en donde 1 es rechazo absoluto y 10 justificación absoluta.",
  "Se define la no justificación como respuestas del 1 al 6."
)

caption_both <- paste(
  "Los porcentajes muestran la proporción de personas que justifican y no",
  "justifican el aborto, de acuerdo con las preguntas correspondientes de la",
  "WVS 2013 y 2018, que puntúan del 1 al 10 el grado de justificación del",
  "aborto para los encuestados, en donde 1 es rechazo absoluto y 10",
  "justificación absoluta. Se define la no justificación como respuestas del",
  "1 al 6 y justificación del 7 al 10."
)

panel_order <- c("Encuestados hombres", "Encuestadas mujeres")

share_tip <- list(field = "porcentaje", label = "No justifica el aborto", format = "percent_points")

group_chart <- function(chart_number, title, group_var, group_label, group_order, data) {
  list(
    id = paste0(article_slug, "-grafico", chart_number),
    kind = "facet-bar",
    config = list(
      heading = list(title = title, subtitle = "Datos de la WVS 2018"),
      source_note = caption_2018,
      facet = "panel",
      facet_order = panel_order,
      horizontal = TRUE,
      drop_empty = TRUE,
      x = group_var,
      x_order = group_order,
      y = "porcentaje",
      label = "etiqueta",
      value_format = "percent_points",
      value_axis_label = "% del total",
      y_domain = c(0, 100),
      palette = list("No justifica" = bar_colour),
      color_by = "respuesta",
      margin_left = 110,
      tip_fields = list(
        list(field = "panel", label = "Grupo"),
        list(field = group_var, label = group_label),
        share_tip
      )
    ),
    source_script = source_script,
    data = data |> mutate(respuesta = "No justifica")
  )
}

charts <- list(
  grafico1 = list(
    id = paste0(article_slug, "-grafico1"),
    kind = "facet-bar",
    config = list(
      heading = list(
        title = "Justificación y no justificación del aborto en Ecuador",
        subtitle = "Datos de la WVS para Ecuador, rondas 2013 y 2018"
      ),
      source_note = caption_both,
      facet = "anio",
      x = "respuesta",
      x_order = c("Justifica", "No justifica"),
      y = "porcentaje",
      label = "etiqueta",
      value_format = "percent_points",
      y_domain = c(0, 100),
      group_width = 0.9,
      palette = answer_palette,
      tip_fields = list(
        list(field = "anio", label = "Ronda"),
        list(field = "respuesta", label = "Respuesta"),
        list(field = "porcentaje", label = "Porcentaje", format = "percent_points")
      )
    ),
    source_script = source_script,
    data = answer_shares
  ),
  grafico2 = list(
    id = paste0(article_slug, "-grafico2"),
    kind = "facet-bar",
    config = list(
      heading = list(
        title = "No justificación del aborto por sexo del encuestado",
        subtitle = "Encuestra Mundial de Valores 2018"
      ),
      source_note = caption_2018,
      horizontal = TRUE,
      x = "sexo",
      x_order = c("Mujer", "Hombre"),
      y = "porcentaje",
      label = "etiqueta",
      value_format = "percent_points",
      value_axis_label = "% de la población",
      y_domain = c(0, 100),
      group_width = 0.9,
      palette = list("No justifica" = bar_colour),
      color_by = "respuesta",
      margin_left = 70,
      tip_fields = list(list(field = "sexo", label = "Sexo"), share_tip)
    ),
    source_script = source_script,
    data = by_sex |> mutate(respuesta = "No justifica")
  ),
  grafico3 = group_chart(
    3, "No justificación del aborto por nivel educativo", "nivel_educativo",
    "Nivel educativo", c("Superior", "Medio", "Inferior"), by_education
  ),
  grafico4 = group_chart(
    4, "No justificación del aborto por edad del encuestado", "edad_intervalos",
    "Grupo etario",
    c("Mayor a 65 años", "55 a 64 años", "45 a 54 años", "35 a 44 años",
      "25 a 34 años", "16 a 24 años"),
    by_age
  ),
  grafico5 = group_chart(
    5, "No justificación del aborto por religión del encuestado", "religion",
    "Religión",
    c("Otro", "Otro Cristiano", "Ortodoxo", "Protestante", "Catolico", "No creyente"),
    by_religion
  )
)

walk2(
  charts,
  names(charts),
  \(chart, chart_name) {
    write_json(
      chart,
      file.path(output_dir, paste0(chart_name, ".json")),
      auto_unbox = TRUE,
      pretty = TRUE,
      digits = NA
    )
  }
)
