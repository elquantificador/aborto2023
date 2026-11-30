# Análisis Aborto 2023
# Joyce Sarmiento

# Librerías ---------------------------------------------------------------

library(tidyverse)
library(readxl)
library(ggplot2)
library(patchwork)

# Datos -------------------------------------------------------------------

# Las bases las descarga code/cleaning/00_download_wvs.R a data/raw/. El
# primer archivo del .zip es la ronda 7 (2018) y el segundo la ronda 6 (2013).

WVs.f.path <- "data/raw/F00010936-WVS_Wave_7_Ecuador_Excel_v2.0.xlsx"
WV6.f.path <- "data/raw/F00007586-WV6_Data_Ecuador_Excel_v20201117.xlsx"

data2018 <- read_excel(WVs.f.path)
data2013 <- read_excel(WV6.f.path)

# Análisis ----------------------------------------------------------------

sexo <- data2018$`Q260: Sex`
edad <- data2018$`Q262: Age`
edad_intervalos <- data2018$`X003R: Age recoded (6 intervals)`
nivel_educativo <- data2018$`Q275R: Highest educational level: Respondent (recoded into 3 groups)`
religion <- data2018$`Q289: Religious denominations - major groups`
aborto2018 <- data2018$`Q184: Justifiable: Abortion`
aborto2013 <- data2013$`V204: Justifiable: Abortion`

data_aborto2018 <- data.frame(sexo, edad, edad_intervalos, nivel_educativo, religion, aborto2018)
data_aborto2013 <- data.frame(aborto2013)

data_aborto2018 <- data_aborto2018 %>%
  filter(aborto2018 >= 1, nivel_educativo >= 0, religion >= 0)
R = length(data_aborto2018$aborto2018)
acumulador2018 <- rep(0,R)

for (i in 1:R) {
  if ((data_aborto2018$aborto2018[i] <= 6) & (data_aborto2018$aborto2018[i] >=1)) {acumulador2018[i] <- 'No justifica'}
  else if (data_aborto2018$aborto2018[i] >= 7 ) {acumulador2018[i] <- 'Justifica'}
  else if (data_aborto2018$aborto2018[i] < 1) {acumulador2018[i] <- 'No Aplica'} 
}
data_aborto2018$abortoDummy2018 <- unlist(acumulador2018)
R = length(aborto2013)
acumulador2013 <- rep(0,R)
for (i in 1:R) {
  if ((aborto2013[i] <= 6) & (aborto2013[i] >=1)) {acumulador2013[i] <- 'No justifica'}
  else if (aborto2013[i] >= 7 ) {acumulador2013[i] <- 'Justifica'}
  else if (aborto2013[i] < 1) {acumulador2013[i] <- 'No Aplica'} 
}
data_aborto2013$abortoDummy2013 <- unlist(acumulador2013)

# Gráficos ----------------------------------------------------------------

caption <-
  'Los porcentajes muestran la proporción de personas que no justifican el aborto, de acuerdo con las preguntas correspondientes de la WVS 2018, que puntúan del 1 al 10 el grado de justificación del aborto 
para los encuestados, en donde 1 es rechazo absoluto y 10 justificación absoluta. Se define la no justificación como respuestas del 1 al 6.'

caption1 <-
  'Los porcentajes muestran la proporción de personas que justifican y no justifican el aborto, de acuerdo con las preguntas correspondientes de la WVS 2013 y 2018, que puntúan del 1 al 10 el grado de justificación del aborto 
para los encuestados, en donde 1 es rechazo absoluto y 10 justificación absoluta. Se define la no justificación como respuestas del 1 al 6 y justificación del 7 al 10.'

# 2013

grafico_2013 <-
  data_aborto2013 %>% 
  ggplot(aes(x = abortoDummy2013, 
             y = (..count..)/sum(..count..), 
             fill = abortoDummy2013)) + 
  geom_bar() + 
  labs(
    caption = "Año 2013",
    x = "Respuesta"
  ) + 
  guides(fill = FALSE) + 
  geom_text(stat='count',
            aes(label = paste(round((..count..)/sum(..count..)*100), "%")),
            vjust=-0.5, 
            size = 3.5) + 
  theme_bw()+
  theme(axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title = element_blank(),
        axis.text.y = element_blank(),
        panel.grid = element_blank(),
        plot.caption = element_text(hjust = 0))

# 2018

grafico_2018 <-
  ggplot(data_aborto2018, aes(x = abortoDummy2018, y = (..count..)/sum(..count..), fill = abortoDummy2018)) + 
  geom_bar() + 
  labs(
    caption = "Año 2018",
    x = "Respuesta"
  ) + 
  guides(fill=FALSE) + 
  geom_text(stat='count',
            aes(label = paste(round((..count..)/sum(..count..)*100), "%")), 
            vjust=-0.5, 
            size = 3.5 ) +
  theme_bw()+
  theme(axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.title = element_blank(),
        axis.text.y = element_blank(),
        panel.grid = element_blank(),
        plot.caption = element_text(hjust = 0))

grafico_2013 + grafico_2018 +
  plot_layout(ncol = 2) +
  plot_annotation(title = 'Justificación y no justificación del aborto en Ecuador',
                  subtitle = 'Datos de la WVS para Ecuador, rondas 2013 y 2018',
                  caption = caption1,
                  theme = theme(plot.caption = element_text(hjust = 0)))

ggsave("outputs/graphs/fig1.png", 
       device = "png", 
       width = 12.5, 
       height = 7, 
       dpi = 900)

sexo_labs <- c("Hombre", "Mujer")

names(sexo_labs) <- c("1", "2")

# prop.table(table(data_aborto2018 %>% 
#                  select(abortoDummy2018, sexo)), 
#            margin = 2) %>% 
#   as.data.frame() %>% 
#   filter(abortoDummy2018 == "No justifica")

# Figura 2

fig2 <-
prop.table(table(data_aborto2018 %>% select(abortoDummy2018, sexo)), margin = 2) %>% 
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = sexo, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") +
  coord_flip() +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), 
            size = 4,
            hjust = 2) + 
  scale_x_discrete(labels = sexo_labs) + 
  theme_bw() + 
  theme(axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.text.x = element_blank(),
        panel.grid = element_blank(),
        plot.caption = element_text(hjust = 0),
        legend.position = 'none') + 
  labs(
    x = 'Sexo',
    y = '% de la población',
    title = 'No justificación del aborto por sexo del encuestado',
    subtitle = 'Encuestra Mundial de Valores 2018',
    caption = caption
  )

ggsave("outputs/graphs/fig2.png", device = "png", 
       width = 12.5, 
       height = 7, 
       dpi = 900)

data_aborto2018_Man <- data_aborto2018 %>%
  filter(sexo == 1)
data_aborto2018_Woman <- data_aborto2018 %>%
  filter(sexo == 2)

nivel_educativo_labs <- c("Inferior", "Medio", "Superior")
names(nivel_educativo_labs) <- c("1", "2", "3")

# prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, nivel_educativo)), margin = 2) %>% as.data.frame() %>% filter(abortoDummy2018 == "No justifica")

fig3a <-
prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, nivel_educativo)), margin = 2) %>%
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = nivel_educativo, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") + 
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), 
            size = 4,
            hjust = 2) + 
  scale_x_discrete(labels = nivel_educativo_labs) + 
  theme_bw() + 
  theme(axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.text.x = element_blank(),
        panel.grid = element_blank(),
        plot.caption = element_text(hjust = 0.5),
        legend.position = 'none') + 
  labs(title = 'Encuestados hombres',
       x = 'Nivel educativo', 
       y = '% del Total') +
  coord_flip()

# prop.table(table(data_aborto2018_Woman %>% select(abortoDummy2018, nivel_educativo)), margin = 2) %>% as.data.frame() %>% filter(abortoDummy2018 == "No justifica")

fig3b <-
prop.table(table(data_aborto2018_Woman %>% select(abortoDummy2018, nivel_educativo)), margin = 2) %>%
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = nivel_educativo, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") + 
  labs(title = 'Encuestadas mujeres',
       x = 'Nivel educativo', 
       y = '% del Total') +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), 
            size = 4,
            hjust = 2) + 
  scale_x_discrete(labels = nivel_educativo_labs) + 
  theme_bw() + 
  theme(axis.ticks.x = element_blank(),
        axis.ticks.y = element_blank(),
        axis.text.x = element_blank(),
        panel.grid = element_blank(),
        plot.caption = element_text(hjust = 0.5),
        legend.position = 'none') + 
  coord_flip()

fig3a + fig3b +
  plot_layout(ncol = 2) +
  plot_annotation(title = 'No justificación del aborto por nivel educativo',
                  subtitle = 'Datos de la WVS 2018',
                  caption = caption,
                  theme = theme(plot.caption = element_text(hjust = 0)))

ggsave("outputs/graphs/fig3.png", device = "png", width = 12.5, height = 7, dpi = 900)

edad_intervalos_labs <- 
  c("16 a 24 años", "25 a 34 años", "35 a 44 años", "45 a 54 años", "55 a 64 años", "Mayor a 65 años")
names(edad_intervalos_labs) <- 
  c("1", "2", "3", "4", "5", "6")

# prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, edad_intervalos)), margin = 2) %>% as.data.frame() %>% filter(abortoDummy2018 == "No justifica")

fig4a <-
prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, edad_intervalos)), margin = 2) %>%
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = edad_intervalos, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") + 
  labs(title = 'Encuestados hombres',
       x = 'Grupo etario', 
       y = '% del total') +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), 
            size = 4,
            hjust = 2) + 
  scale_x_discrete(labels = edad_intervalos_labs) +
  theme_bw() + 
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.ticks.x = element_blank(),
        axis.text.x = element_blank()) + 
  coord_flip()

# prop.table(table(data_aborto2018_Woman %>% select(abortoDummy2018, edad_intervalos)), margin = 2) %>% as.data.frame() %>% filter(abortoDummy2018 == "No justifica")

fig4b<-
prop.table(table(data_aborto2018_Woman %>% select(abortoDummy2018, edad_intervalos)), margin = 2) %>%
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = edad_intervalos, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") +
  labs(title = 'Encuestadas mujeres',
       x = 'Grupo etario', 
       y = '% del total') +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), size=4) + 
  scale_x_discrete(labels = edad_intervalos_labs) + 
  theme_bw() + 
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.ticks.x = element_blank(),
        axis.text.x = element_blank()) + 
  coord_flip()

fig4a + fig4b +
  plot_layout(ncol = 2) +
  plot_annotation(title = 'No justificación del aborto por edad del encuestado',
                  subtitle = 'Datos de la WVS 2018',
                  caption = caption,
                  theme = theme(plot.caption = element_text(hjust = 0)))

ggsave("outputs/graphs/fig4.png", device = "png", width = 12.5, height = 7, dpi = 900)

religion_labs <- c("No creyente", "Catolico", "Protestante", "Ortodoxo", "Otro Cristiano", "Otro")
names(religion_labs) <- c("0", "1", "2", "3", "8", "9")

# prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, religion)), margin = 2) %>% as.data.frame() %>% filter(abortoDummy2018 == "No justifica")

fig5a <-
prop.table(table(data_aborto2018_Man %>% select(abortoDummy2018, religion)), margin = 2) %>% 
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = religion, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") + 
  labs(title = 'Encuestados hombres',
       x = 'Religión', 
       y = '% del total') +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), 
            size = 4,
            hjust = 2) + 
  scale_x_discrete(labels = religion_labs) + 
  theme_bw() + 
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.ticks.x = element_blank(),
        axis.text.x = element_blank()) + 
  coord_flip()

fig5b <-
prop.table(table(data_aborto2018_Woman %>% select(abortoDummy2018, religion)), margin = 2) %>%
  as.data.frame() %>% 
  filter(abortoDummy2018 == "No justifica") %>% 
  ggplot(aes(x = religion, y = Freq, fill = abortoDummy2018)) + 
  geom_bar(position = "stack", stat = "identity") + 
  labs(title = 'Encuestadas mujeres',
       x = 'Religión', 
       y = '% del total') +
  geom_text(aes(label = paste(round(Freq * 100, 2), "%")), size = 4, hjust = 2) + 
  scale_x_discrete(labels = religion_labs) + 
  theme_bw() + 
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.ticks.x = element_blank(),
        axis.text.x = element_blank()) + 
  coord_flip()

fig5a + fig5b +
  plot_layout(ncol = 2) +
  plot_annotation(title = 'No justificación del aborto por religión del encuestado',
                  subtitle = 'Datos de la WVS 2018',
                  caption = caption,
                  theme = theme(plot.caption = element_text(hjust = 0)))

ggsave("outputs/graphs/fig5.png", device = "png", width = 12.5, height = 7, dpi = 900)

