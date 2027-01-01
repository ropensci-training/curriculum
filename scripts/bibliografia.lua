-- Arma las listas de la página "Bibliografía" (references.qmd) a partir de references.bib.
--
-- Uso dentro del .qmd:
--   ::: {.bibliografia grupo="libros"}
--   :::
--   ::: {.bibliografia grupo="versiones" taller="calidad"}
--   :::
--
-- El grupo, el taller y quién cita cada material se leen del campo `keywords`
-- de references.bib: "grupo:...", "taller:..." y "citado:...".

local nombres = {
  ["mentoria"] = "Mentoría",
  ["git-comunidad"] = "Git individual y en equipo",
  ["git-historial"] = "Usar y mejorar tu historial de Git",
  ["git-miercoles"] = "¡Miércoles, Git!",
  ["calidad"] = "¡Código hermoso, porque lo valemos!",
  ["mecanica"] = "Desarrollo de paquetes: manos a la obra",
  ["avanzado"] = "Desarrollo de paquetes: no es física cuántica",
  ["ia"] = "La IA en el ciclo de desarrollo de paquetes",
  ["revision"] = "Revisión de software por pares",
  ["contribuir"] = "Cómo contribuir a proyectos y comunidades abiertas",
  ["charla"] = "Creando y dando una charla inolvidable",
  ["evento"] = "Cómo organizar un evento maravilloso",
  ["issue84"] = "propuesto en el issue #84",
}

local referencias

local function cargar()
  if referencias then return referencias end
  local archivo = io.open("references.bib", "r")
  if not archivo and os.getenv("QUARTO_PROJECT_DIR") then
    archivo = io.open(os.getenv("QUARTO_PROJECT_DIR") .. "/references.bib", "r")
  end
  assert(archivo, "No se encontró references.bib en la raíz del libro")
  local texto = archivo:read("a")
  archivo:close()
  referencias = pandoc.read(texto, "bibtex").meta.references
  return referencias
end

local function etiquetas(ref)
  local campos = { grupo = {}, taller = {}, citado = {} }
  for clave, valor in pandoc.utils.stringify(ref.keyword or ""):gmatch("(%a+):([%w%-]+)") do
    if campos[clave] then table.insert(campos[clave], valor) end
  end
  return campos
end

local function contiene(lista, valor)
  for _, x in ipairs(lista) do if x == valor then return true end end
  return false
end

function Div(div)
  if not div.classes:includes("bibliografia") then return nil end
  local grupo, taller = div.attributes.grupo, div.attributes.taller
  local elegidas, citas, notas = pandoc.List(), {}, {}
  for _, ref in ipairs(cargar()) do
    local e = etiquetas(ref)
    if contiene(e.grupo, grupo) and (not taller or contiene(e.taller, taller)) then
      elegidas:insert(ref)
      local quienes = {}
      for _, c in ipairs(e.citado) do table.insert(quienes, nombres[c] or c) end
      local id = "ref-" .. pandoc.utils.stringify(ref.id)
      if ref.note then
        notas[id] = pandoc.Inlines(ref.note)
        ref.note = nil
      end
      citas[id] = table.concat(quienes, "; ")
    end
  end
  assert(#elegidas > 0, "No hay referencias para " .. tostring(grupo) .. " / " .. tostring(taller))

  local doc = pandoc.utils.citeproc(pandoc.Pandoc({}, {
    references = elegidas,
    nocite = pandoc.Inlines({
      pandoc.Cite({}, { pandoc.Citation("*", "AuthorInText") }) }),
    lang = "es",
  }))

  local items = {}
  doc.blocks:walk({
    Div = function(d)
      if citas[d.identifier] then
        local contenido = pandoc.utils.blocks_to_inlines(d.content)
        if notas[d.identifier] then
          contenido:insert(pandoc.Space())
          contenido:extend(notas[d.identifier])
          contenido:insert(pandoc.Str("."))
        end
        if citas[d.identifier] ~= "" then
          contenido:extend({ pandoc.LineBreak(), pandoc.Emph("Citado en: " .. citas[d.identifier] .. ".") })
        end
        table.insert(items, { pandoc.Plain(contenido) })
      end
    end,
  })
  return pandoc.BulletList(items)
end
