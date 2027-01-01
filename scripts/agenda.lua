-- Completa las agendas de las notas para docentes.
--
-- En el .qmd se escriben solo los minutos y el tema de cada bloque:
--
--   ::: {.agenda}
--   | Minutos | Tema |
--   |---:|:---|
--   | -10 | Hora de conectarse |
--   | 5 | Bienvenida |
--   | 10 | Ejercicio 1 |
--   :::
--
-- Al compilar el libro, este filtro agrega una columna con los minutos
-- acumulados desde el inicio (0–5, 5–15...) y una línea con la duración total.
-- Para cambiar una agenda alcanza con corregir los minutos. Los minutos
-- negativos son para lo que pasa antes de empezar y no suman al total.

local textos = {
  ["Tema"] = { desde = "Desde el inicio", antes = "Antes", total = "Duración total: %d minutos." },
  ["Topic"] = { desde = "From the start", antes = "Before", total = "Total length: %d minutes." },
  ["Tópico"] = { desde = "Desde o início", antes = "Antes", total = "Duração total: %d minutos." },
}

local function celda(texto)
  return pandoc.Cell({ pandoc.Plain({ pandoc.Str(texto) }) })
end

local function texto_de(fila, n)
  return pandoc.utils.stringify(fila.cells[n].contents)
end

function Div(div)
  if not div.classes:includes("agenda") then return nil end
  local total, t = 0, textos["Tema"]

  local resultado = div:walk({
    Table = function(tabla)
      local encabezado = tabla.head.rows[1]
      t = textos[texto_de(encabezado, 2)] or t
      table.insert(encabezado.cells, 1, celda(t.desde))
      for _, cuerpo in ipairs(tabla.bodies) do
        for _, fila in ipairs(cuerpo.body) do
          local escrito = texto_de(fila, 1):gsub("−", "-"):gsub("–", "-")
          local min = math.tointeger(tonumber(escrito))
          assert(min, "Agenda: «" .. escrito .. "» no es una cantidad de minutos")
          if min < 0 then
            fila.cells[1] = celda(tostring(-min))
            table.insert(fila.cells, 1, celda(t.antes))
          else
            table.insert(fila.cells, 1, celda(total .. "–" .. total + min))
            total = total + min
          end
        end
      end
      tabla.colspecs = {
        { pandoc.AlignLeft, 0.2 }, { pandoc.AlignRight, 0.12 }, { pandoc.AlignLeft, 0.68 },
      }
      return tabla
    end,
  })
  resultado.content:insert(pandoc.Para({
    pandoc.Strong({ pandoc.Str(string.format(t.total, total)) }),
  }))
  return resultado
end
