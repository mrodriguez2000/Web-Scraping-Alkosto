# SCRAPEAR WEB DE ALKOSTO
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException

import time
import pandas as pd

url = "https://www.alkosto.com/computadores-tablet/c/BI_COMP_ALKOS"

driver = webdriver.Chrome()
driver.get(url)
driver.maximize_window()

time.sleep(5)

# COOKIES
try:
    cookies_btn = WebDriverWait(driver, 5).until(
        EC.element_to_be_clickable((By.XPATH, "//button[@class='button-primary js-cookie-notification-accept']"))
    )
    cookies_btn.click()
    print("Cookies aceptadas")
except TimeoutException:
    print("No apareció el botón de cookies")

time.sleep(3)

# LISTAS
descripcion_computador, marca_computador, capacidad_disco, memoria_ram, tamanio_pantalla, precio_original, precio_oferta, procesador = [], [], [], [], [], [], [], []

contador_clicks = 0
max_clicks = 30

while contador_clicks < max_clicks:

    # SCROLL
    driver.execute_script("window.scrollBy(0, 500);")
    time.sleep(2)

    # PRODUCTOS
    computadores = WebDriverWait(driver, 10).until(
        EC.presence_of_all_elements_located((
            By.XPATH, "//li[contains(@class,'product__item')]"
        ))
    )

    print(f"Productos encontrados: {len(computadores)}")

    for computador in computadores:

        # DESCRIPCIÓN
        try:
            descripcion_pc = computador.find_element(
                By.XPATH,
                ".//h3[contains(@class,'product__item__top__title')]"
            ).text
        except:
            descripcion_pc = None

        # MARCA
        try:
            marca_pc = computador.find_element(
                By.XPATH,
                ".//div[contains(@class,'product__item__information__brand')]"
            ).text
        except:
            marca_pc = None

        # DISCO
        try:
            capacidad_pc = computador.find_element(
                By.XPATH,
                ".//div[contains(text(),'Disco')]/following-sibling::div"
            ).text
        except:
            capacidad_pc = None

        # RAM
        try:
            memoria_ram_pc = computador.find_element(
                By.XPATH,
                ".//div[contains(text(),'Memoria RAM')]/following-sibling::div"
            ).text
        except:
            memoria_ram_pc = None

        # PANTALLA
        try:
            tamanio_pantalla_pc = computador.find_element(
                By.XPATH,
                ".//div[contains(text(),'Pantalla')]/following-sibling::div"
            ).text
        except:
            tamanio_pantalla_pc = None

        # PRECIO ORIGINAL
        try:
            precio_original_pc = computador.find_element(
                By.XPATH,
                ".//p[contains(@class,'discounts__old')]"
            ).text
        except:
            precio_original_pc = None

        # PRECIO OFERTA
        try:
            precio_oferta_pc = computador.find_element(
                By.XPATH,
                ".//p[contains(@class,'discounts__price')]"
            ).text
        except:
            precio_oferta_pc = None

        # PROCESADOR
        try:
            procesador_pc = computador.find_element(
            By.XPATH,
             ".//div[text()='Procesador']/following-sibling::div"
            ).text

        except:
            procesador_pc = None

        # GUARDAR
        descripcion_computador.append(descripcion_pc)
        marca_computador.append(marca_pc)
        capacidad_disco.append(capacidad_pc)
        memoria_ram.append(memoria_ram_pc)
        tamanio_pantalla.append(tamanio_pantalla_pc)
        precio_original.append(precio_original_pc)
        precio_oferta.append(precio_oferta_pc)
        procesador.append(procesador_pc)

    # BOTÓN "CARGAR MÁS"
    try:
        boton = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((
                By.XPATH, "//button[contains(@class,'ais-InfiniteHits-loadMore')]"
            ))
        )

        driver.execute_script("arguments[0].scrollIntoView();", boton)
        time.sleep(2)

        boton.click()
        contador_clicks += 1

        print(f"Click {contador_clicks} de {max_clicks}")

    except:
        print("No hay más páginas disponibles")
        break

    time.sleep(3)

print("FIN DE LA EXTRACCIÓN")

# CREAR DATAFRAME
df = pd.DataFrame({
    "DESCRIPCION": descripcion_computador,
    "MARCA": marca_computador,
    "CAPACIDAD_DISCO": capacidad_disco,
    "MEMORIA_RAM": memoria_ram,
    "TAMANIO_PANTALLA": tamanio_pantalla,
    "PRECIO_ORIGINAL": precio_original,
    "PRECIO_OFERTA": precio_oferta,
    "PROCESADOR": procesador
})

# VERIFICAR
print(df.head())
print(f"\nTotal registros: {len(df)}")

# EXPORTAR A CSV
df.to_csv("productos_tecnologicos_alkosto.csv", index=False, encoding="utf-8-sig")

# EXPORTAR A JSON
df.to_json("productos_tecnologicos_alkosto.json", orient="records", force_ascii=False, indent=4)

print("Archivos exportados correctamente")