# FIJANDO EL DIRECTORIO DE TRABAJO
setwd("C:/Users/rodri/OneDrive - Campus ESEIT/MATERIAS/Matemáticas para Big Data/Scraping Alkosto")

# LIBRERIAS
library(readr)

# INSTALAR PLOTLY PARA HACER GRAFICOS INTERACTIVOS
# SOLAMENTE LO EJECUTARÉ UNA VEZ, EL CÓDIGO ESTÁ COMENTADO

# LIBRERIAS PARA CREAR GRAFICOS
#install.packages("plotly")
library(plotly)
library(ggplot2)

# LIBRERIAS PARA ANÁLISIS ESTADISTICOS
library(fdth)
library(agricolae)

# TRAER LOS DATOS DE PRECIOS DE COMPUTADORES
df_computadores <- read.csv("Productos/Computadores.csv")


# PRIMER SE VAN A REALIZAR VISUALIZACIONES DE DATOS
grafico_barras <- geom