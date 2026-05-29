# LIBRERIA PARA LEER BASES DE DATOS O COLECCIONES EN MONGODB
# SE PROCEDE A COMENTAR LA INSTALACIÓN DEL PAQUETE mongolite PORQUE YA LO TENGO INSTADO
#install.packages("mongolite")

library(mongolite)
# IMPORTAR LIBRERIAS DE VISUALIZACIÓN DE DATOS
library(plotly)
library(ggplot2)

# IMPORTAR LIBRERIAS PARA MANIPULACIÓN DE DATOS
library(tidyverse)
library(dplyr)

# LIBRERIAS PARA HACER ANÁLISIS ESTADISTICOS
library(fdth)
library(agricolae)


# PROBAR SI LOS DATOS CONECTAN
data_mongo <- read_csv("UNIVERSIDAD/DIPLOMADO/1ER TRIMESTRE/Matematica para BIG DATA/Computadores.csv")

# MEDIDAS BASICAS

#Medidas de tendencia central
#Media
#el precio promedio de los computadores en el conjunto de datos.
mean(data_mongo$PRECIO_OFERTA)

#Mediana
#Indica el valor central de los precios cuando se ordenan de menor a mayor
median(data_mongo$PRECIO_OFERTA)

#Moda
#Corresponde al valor que más se repite en el conjunto de datos.
table(data_mongo$MEMORIA_RAM)

#Rango
#muestra la diferencia entre el valor máximo y mínimo de los precios
range(data_mongo$PRECIO_OFERTA)

#Varianza
#Mide qué tan dispersos están los precios respecto a la media
options(scipen = 999)  # EL CODIGO FUNCIONA PARA ELIMINAR LA NOTACIÓN CIENTÍFICA
format(
  var(data_mongo$PRECIO_OFERTA),
  scientific = FALSE,
  big.mark = ","
)

#Desviacion estandar
#Expresa, en las mismas unidades del precio, cuánto se alejan en promedio los valores respecto a la media
desviacion_estandar = sd(data_mongo$PRECIO_OFERTA)
desviacion_estandar

cat("La desviación estándar del precio de oferta es de", desviacion_estandar,
    "pesos, lo que indica una alta variabilidad en los precios de los computadores. ",
    "Esto sugiere la existencia de productos en diferentes rangos, desde opciones de bajo costo ",
    "hasta equipos de gama alta, evidenciando una amplia diversidad en el mercado.")

#Cuantiles
#Dividen los datos en proporciones
quantile(data_mongo$PRECIO_OFERTA, probs = c(0.05, 0.5, 0.8))





# ANALISIS ESTADISTICOS

# 1. INVESTIGAR CUÁL MARCA DE COMPUTADOR ES LA QUE MÁS COMERCIALIZA ALKOSTO
frecuencias_Marca <- fdt_cat(data_mongo$MARCA)
frecuencias_Marca

# SE PROCEDE A GRAFICAR LAS FRECUENCIAS
# SE VA A CREAR UN GRÁFICO CON PLOTLY PARA HACER GRAFICOS MÁS INTERACTIVOS
plot_ly(
  data = frecuencias_Marca,       # EL DATAFRAME
  x = ~reorder(Category, -f),     # EJE X O VARIABLES CATEGORICAS
  y = ~f,                         # EJE Y, ES LA FRECUENCIA
  type = "bar",                   # TIPO DE GRAFICO DE BARRA
  text = ~paste0(round(`rf(%)`, 2), "%"),     # CODIGO PARA FORMATEAR EL PORCENTAJE, EN ESE CASO LO QUEREMOS CON DOS DECIMALES Y EN PORCENTAJE
  textposition = "outside",                   # LA POSICIÓN DE LAS ETIQUETAS DE DATOS LAS QUEREMOS 
  hovertemplate = paste(
    "<b>Marca:</b> %{x}<br>",
    "<b>Cantidad:</b> %{y}<br>",
    "<b>Porcentaje:</b> %{text}<extra></extra>"
  )                                                  # EL CODIGO ANTERIOR ES FORMATO ESTILO HTML PARA LAS DESCRIPCIONES EMERGENTES CUANDO HACEMOS UN HOOVER
) %>%
  layout(
    title = "Distribución de Computadores por Marca",
    xaxis = list(title = "Marca"),
    yaxis = list(title = "Cantidad"),
    uniformtext = list(minsize = 10, mode = "hide")
  )    # FINALMENTE ALGUNOS AJUSTES COMO TITULO, LAS ETIQUETES QUE TENDRÁN LAS BARRAS EN EL EJE X y Y

print("CONCLUSIONES: Observando las frecuencia se observa que Alkosto vende más computadores de la marca ASUS, seguidos por HP y LENOVO")


# 2. INVESTIGAR SI EL PRECIO ES DIRECTAMENTE PROPORCIONAL A LA RAM DEL EQUIPO

# LIBRERIA PARA FORMATEAR LAS VARIABLES QUE REPRESENTAN DINERO
library(scales)

# SE CREA UN GRAFICO DE DISPERSION
grafico_dispersion <- ggplot(
  data = data_mongo,
  aes(
    x = MEMORIA_RAM,              # LA VARIABLE CATEGORICA VA A SER LA MEMORIA RAM
    y = PRECIO_ORIGINAL,          # LA VARIABLE A ANALIZAR VA A SER EL PRECIO ORIGINAL DEL PRODUCTO
    color = PROCESADOR,                # EN ESTE CASO EL COLOR DE LA LEYENDA SE VA A VER POR MARCA DEL COMPUTADOR
    
    # EL PRESENTE CODIGO NOS PERMITE VER LA INFORMACIÓN CUANDO POSICIONEMOS EL MOUSE SOBRE UN PUNTO
    text = paste(
      "<br>RAM:", MEMORIA_RAM,
      "<br>Procesador:", PROCESADOR,
      "<br>Precio:", scales::dollar(PRECIO_ORIGINAL)   # SE AÑADE EL FORMATO DE MONEDA AL PRECIO
    )
  )
) +
  
  # DISEÑO MINIMO O LIMPIO
  geom_point(alpha = 0.6, size = 2) +
  theme_minimal()

# FINALMENTE CONVERTIMOS EL GRÁFICO DE GGPLOT A UN GRAFICO DE PLOTLY
ggplotly(grafico_dispersion, tooltip = "text")

print("CONCLUSIÓN: SE PUDO OBSERVAR QUE EL PRECIO ES DIRECTAMENTE PROPORCIONAL A LA RAM, SIN EMBARGO, SE PUDO OBSERVAR QUE LA TENDENCIA AUMENTA NOTABLEMENTE A PARTIR DE 32 GB DE RAM")


# 3. INVESTIGAR LOS CUARTILES DE PRECIOS DE COMPUTADORES
# SE CREA UN GRAFICO DE CUARTILES (BOXPLOT) PARA ANALIZAR LA DISTRIBUCIÓN DE PRECIOS
cuartiles <- ggplot(
  data_mongo,
  aes(
    x = MARCA,                    # LA VARIABLE CATEGORICA VA A SER LA MARCA DEL COMPUTADOR
    y = PRECIO_ORIGINAL,          # LA VARIABLE NUMERICA A ANALIZAR ES EL PRECIO ORIGINAL
    
    # EL PRESENTE CODIGO NOS PERMITE VER INFORMACIÓN DETALLADA AL PASAR EL MOUSE
    text = paste(
      "<br>Marca:", MARCA,
      "<br>Precio:", PRECIO_ORIGINAL  
      # SE AÑADE EL FORMATO DE MONEDA AL PRECIO
    )
  )
) +
  
  # SE CREA EL BOXPLOT (MUESTRA CUARTILES: Q1, MEDIANA Y Q3)
  geom_boxplot(fill = "steelblue", alpha = 0.7) +
  
  # SE INVIERTEN LOS EJES PARA MEJOR VISUALIZACIÓN (HORIZONTAL)
  coord_flip() +
  
  # SE AÑADEN TITULO Y NOMBRES DE EJES
  labs(
    title = "Distribución de Precios por Marca",
    x = "Marca",
    y = "Precio (COP)"
  ) +
  
  # SE FORMATEA EL EJE Y PARA MOSTRAR LOS PRECIOS EN FORMATO MONEDA
  scale_y_continuous(
    labels = scales::dollar_format(
      prefix = "$",
      big.mark = ".",
      decimal.mark = ","
    )
  ) +
  
  # SE APLICA UN DISEÑO LIMPIO
  theme_minimal()

# FINALMENTE SE CONVIERTE EL GRAFICO DE GGPLOT A UN GRAFICO INTERACTIVO CON PLOTLY
ggplotly(cuartiles, tooltip = "text")



# 4. INVESTIGAR EL MERCADO O DISTRIBUCIÓN DE PROCESADORES

# AGRUPAR POR PROCESADOR
dist_procesador <- data_mongo %>%
  group_by(PROCESADOR) %>%
  summarise(
    CANTIDAD = n(),     # CONTEO DE REGISTROS
    .groups = "drop"
  )

dist_procesador

plot_ly(
  dist_procesador,
  labels = ~PROCESADOR,
  values = ~CANTIDAD,
  type = "pie",
  textinfo = "label+percent",
  hovertemplate = paste(
    "<b>Procesador:</b> %{label}<br>",
    "<b>Cantidad:</b> %{value}<br>",
    "<b>Porcentaje:</b> %{percent}<extra></extra>"
  )
) %>%
  layout(
    title = "Distribución de Computadores por Procesador"
  )

print("CONCLUSIÓN: SE OBSERVA QUE EN EL MERCADO LOS COMPUTADORES CON PROCESADOR DE GAMA MEDIA DOMINAN EL MERCADO: I5, R7, R5")

# 5. INVESTIGAR CUÁL MARCA OFRECE LAS MEJORES OFERTAS EN PRECIO PROMEDIO

# PRIMERO SE AGRUPAN LOS DATOS POR EL PROCESADOR
precio_promedio_procesador <- data_mongo %>%
  group_by(PROCESADOR, MARCA) %>%
  summarise(
    PRECIO_PROMEDIO_OFERTA = mean(PRECIO_OFERTA, na.rm = TRUE),  # PROMEDIO
    CANTIDAD = n(),                                       # CANTIDAD DE EQUIPOS
    .groups = "drop"
  ) %>%
  arrange(desc(PRECIO_PROMEDIO_OFERTA))  # ORDENAR DE MAYOR A MENOR

precio_promedio_procesador


# SE CREA EL GRAFICO DE BARRAS POR PROCESADOR Y MARCA
grafico_procesador <- ggplot(
  precio_promedio_procesador,
  aes(
    x = reorder(PROCESADOR, PRECIO_PROMEDIO_OFERTA),  # ORDENAR POR PRECIO
    y = PRECIO_PROMEDIO_OFERTA,
    fill = MARCA,   # REPRESENTANDO EL COLOR POR LA MARCA
    
    # INFORMACION PARA EL HOVER
    text = paste(
      "<br>Procesador:", PROCESADOR,
      "<br>Marca:", MARCA,
      "<br>Precio Promedio en oferta:", scales::dollar(PRECIO_PROMEDIO_OFERTA, big.mark = ".", decimal.mark = ","),
      "<br>Cantidad:", CANTIDAD
    )
  )
) +
  
  # BARRAS AGRUPADAS POR MARCA
  geom_bar(stat = "identity", position = "dodge") +
  
  # VOLTEAR PARA MEJOR LECTURA
  coord_flip() +
  
  # TITULOS
  labs(
    title = "Precio Promedio de Oferta por Procesador y Marca",
    subtitle = "Comparación dentro de cada gama",
    x = "Procesador",
    y = "Precio Promedio (COP)",
    fill = "Marca"
  ) +
  
  # FORMATO MONEDA
  scale_y_continuous(
    labels = scales::dollar_format(prefix = "$", big.mark = ".", decimal.mark = ",")
  ) +
  
  theme_minimal()

# CONVERTIR A INTERACTIVO (IMPORTANTE PARA EL HOVER)
ggplotly(grafico_procesador, tooltip = "text")

print("CONCLUSIÓN: EN EL MERCADO DOMINA I5, R5 y R7 PORQUE TIENEN MEJOR PRECIO DE OFERTA EN COMPARACIÓN CON OTRAS GAMAS")

# 6. CREAR UN GRAFICO DE CORRELACION

# SELECCIONAR SOLO VARIABLES NUMERICAS
datos_numericos <- data_mongo %>%
  select(
    MEMORIA_RAM,
    PRECIO_ORIGINAL,
    PRECIO_OFERTA,
    CAPACIDAD_DISCO_GB,
    TAMANIO_PANTALLA_PULGADAS
  )

# CALCULAR MATRIZ DE CORRELACION
library(corrplot)

# PARA CREAR UNA MATRIZ DE CORRELACIÓN OBLIGATORIAMENTE SE DEBEN SELECCIONAR COLUMNAS O CAMPOS NUMERICOS
matriz <- cor(data_mongo[, c("PRECIO_ORIGINAL", "PRECIO_OFERTA", "MEMORIA_RAM", "TAMANIO_PANTALLA_PULGADAS", "CAPACIDAD_DISCO_GB")], use = "complete.obs")


# VISUALIZACIÓN INTERACTIVA CON PLOTLY
plot_ly(
  x = colnames(matriz),       # NOMBRE DE LAS COLUMNAS DE LA MATRIZ
  y = rownames(matriz),       # NOMBRE DE LAS FILAS DE LA MATRIZ
  z = matriz,                 # CORRESPONDEN A LOS VALORES DE LA MATRIZ
  type = "heatmap",           # EL typoe heatmap ES UN DISEÑO QUE VA A PINTAR LA MATRIZ DE CORRELACIÓN COMO MAPA DE CALOR
  colorscale = "RdBu",        # Escala divergente (positivo vs negativo)
  zmin = -1,
  zmax = 1,
  text = round(matriz, 2),    # Mostrar valores numéricos
  texttemplate = "%{text}",
  showscale = TRUE
) %>%
  layout(
    title = "Matriz de Correlación - Características de Computadores",
    xaxis = list(title = "Variables", side = "top"),
    yaxis = list(title = "Variables", autorange = "reversed")
  )

print("CONCLUSIONES: LAS VARIABLES MEMORIA_RAM, CAPACIDAD_DISCO_GB SON SIGNIFICATIVAS E INFLUYEN EN EL PRECIO TANTO ORIGINAL COMO EN OFERTA DE UN COMPUTADOR, EN CAMBIO EL TAMAÑO DE LA PANTALLA NO TIENE RELEVANCIA PARA ESTE TIPO DE ANÁLISIS")
