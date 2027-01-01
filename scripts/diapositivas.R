# Publica con el libro las diapositivas de cada taller.
# Se corre después de generar el libro:
#
#   Rscript -e 'babelquarto::render_book()'
#   Rscript scripts/diapositivas.R
#
# Genera solo las presentaciones que algún capítulo nombra en su encabezado,
# por ejemplo `diapositivas: mentors-slides`, y pone cada una en la carpeta
# de su idioma:
#
#   mentors-slides.qmd    -> _book/diapositivas/mentors-slides.html
#   mentors-slides.en.qmd -> _book/en/diapositivas/mentors-slides.html
#   mentors-slides.pt.qmd -> _book/pt/diapositivas/mentors-slides.html
#
# Si falta una traducción, en ese idioma se muestra la versión en castellano.

idiomas <- c("en", "pt")
libro <- "_book"
if (!dir.exists(libro)) stop("Primero hay que generar el libro: no existe la carpeta _book")

carpeta <- function(idioma) {
  if (idioma == "es") file.path(libro, "diapositivas") else file.path(libro, idioma, "diapositivas")
}

qmd <- list.files(".", pattern = "\\.qmd$", recursive = TRUE)
qmd <- qmd[!grepl("^(_book|includes)/", qmd)]

# Qué presentaciones nombran los capítulos
lineas <- unlist(lapply(qmd, readLines, warn = FALSE, encoding = "UTF-8"))
pedidas <- grep("^diapositivas:", lineas, value = TRUE, useBytes = TRUE)
pedidas <- unique(gsub("^diapositivas:|[\"' ]", "", pedidas))

for (idioma in c("es", idiomas)) {
  dir.create(carpeta(idioma), recursive = TRUE, showWarnings = FALSE)
}

for (nombre in pedidas) {
  for (idioma in c("es", idiomas)) {
    archivo <- paste0(nombre, if (idioma != "es") paste0(".", idioma), ".qmd")
    origen <- qmd[basename(qmd) == archivo]
    destino <- file.path(carpeta(idioma), paste0(nombre, ".html"))

    if (length(origen) > 1) stop("Hay más de un archivo llamado ", archivo)

    if (length(origen) == 1) {
      html <- sub("\\.qmd$", ".html", origen)
      estado <- system2("quarto", c("render", shQuote(origen), "-M", "embed-resources:true"))
      if (estado != 0 || !file.exists(html)) stop("No se pudo generar ", origen)
      file.copy(html, destino, overwrite = TRUE)
      file.remove(html)
      message(origen, " -> ", destino)
    } else if (idioma == "es") {
      stop("No se encontró ", archivo, ", que un capítulo nombra en `diapositivas:`")
    } else {
      url <- paste0("../../diapositivas/", nombre, ".html")
      writeLines(c(
        "<!DOCTYPE html>",
        "<html lang=\"es\"><head><meta charset=\"utf-8\"><title>Diapositivas</title>",
        paste0("<meta http-equiv=\"refresh\" content=\"0; url=", url, "\"></head>"),
        paste0("<body><a href=\"", url, "\">Diapositivas</a></body></html>")
      ), destino)
      message(archivo, " no existe: se usa la versión en castellano")
    }
  }
}
