## Track Técnica - La IA en el ciclo de desarrollo de paquetes

Documento compartido para ejercicios, notas y preguntas.

### Participantes

* 
* 
* 

### Links utiles

* CoC: https://ropensci.org/es/código-de-conducta/
* Slides: _agregar el link a las slides_
* Encuesta anonima: _agregar el link a la encuesta_
* Pautas de rOpenSci sobre el uso de IA (guía de desarrollo de paquetes): https://devguide.ropensci.org
* Artículo del blog sobre el uso de IA: https://ropensci.org/blog/2026/02/26/ropensci-ai-policy/
* GitHub Copilot: https://github.com/copilot
* Paquete de los ejemplos (minipkg): _agregar el link al repositorio_

### Preguntas

* 
* 
* 

### Notas

### Ejercicio 1: ¿Dónde sí y dónde no? (en parejas)

**Tiempo:** _completar antes del ejercicio_

Para cada tarea: ¿se la darías a la IA, le pedirías un borrador o la harías vos? ¿Por qué?

| Tarea | Pareja 1 | Pareja 2 | Pareja 3 |
| ----- | -------- | -------- | -------- |
| 1. Elegir el nombre del paquete | | | |
| 2. Escribir el código de `what_time_in()`, que da la hora en otra zona horaria | | | |
| 3. Escribir la frase de `what_time()` en un idioma que no hablás | | | |
| 4. Escribir los tests de `what_time()` | | | |
| 5. Arreglar el WARNING por usar «¡» en el código | | | |
| 6. Escribir el README | | | |
| 7. Responder un issue de otra persona | | | |

### Ejercicio 2: Revisá lo que escribió la IA

**Tiempo:** _completar antes del ejercicio_

Encontrá al menos cinco problemas en este código.

```r
library(praise)

# Esta función recibe una zona horaria y devuelve la hora en ese lugar.
# Primero obtiene la hora y después arma la frase.
what_time_in <- function(timezone, language = "es") {
  if (!timezone %in% OlsonNames()) {
    stop("Zona horaria inválida. Probá con otra.")
  }

  time <- format(Sys.time(), "%H:%M")

  exclamation <- praise("${Exclamation}")

  switch(
    language,
    es = sprintf("%s! Ahora son las %s!", exclamation, time),
    en = sprintf("%s! It is %s now!", exclamation, time)
  )
}
```

```r
test_that("what_time_in() funciona", {
  expect_true(TRUE)
  resultado <- what_time_in("America/Lima")
  expect_type(resultado, "character")
  expect_length(resultado, 1)
  hora <- format(Sys.time(), "%H:%M")
  expect_equal(resultado, paste0("Wow! Ahora son las ", hora, "!"))
  expect_error(what_time_in("Narnia"))
})
```

Problemas que encontramos:

* 
* 
* 
* 
* 

### Ejercicio 3: Pedilo bien

**Tiempo:** _completar antes del ejercicio_

Escribí un pedido corto y preciso para agregar una función a tu paquete o a minipkg. Pedí un plan antes del código y revisalo.

Compartí tu pedido y qué hizo distinto a lo que habrías hecho vos.

* 
* 

_Licencia: CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/deed.es). Adaptado de Modern R Workflow (ft. Positron and AI), de Hadley Wickham y Jenny Bryan (posit::conf 2026): https://github.com/posit-conf-2026/modern-r-workflow_
