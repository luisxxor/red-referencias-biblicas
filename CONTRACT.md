# Contrato de datos — Grafo de referencias cruzadas (RV 1909)

Todos los archivos viven en `site/data/`. UTF-8, JSON válido, sin BOM.
La página (`site/index.html`) los carga con `fetch('data/...')`.

## Identificadores

- **Libro**: índice canónico `b` = 1..66 (Génesis=1 … Apocalipsis=66), orden protestante.
- **Versículo**: entero `id = b*1000000 + c*1000 + v` (ej. Juan 3:16 = 43003016).
- **Capítulo global**: índice `g` = 0..1188, todos los capítulos en orden canónico
  (Génesis 1 = 0, Génesis 2 = 1, … Apocalipsis 22 = 1188).

## `books.json`
Arreglo de 66 objetos, en orden:
```json
{"b":1,"osis":"Gen","name":"Génesis","abbr":"Gn","t":"AT","genre":"Pentateuco","ch":[31,25,24,...]}
```
- `t`: `"AT"` | `"NT"`
- `genre` (exactamente uno de): `Pentateuco`, `Históricos`, `Poéticos`, `Profetas mayores`,
  `Profetas menores`, `Evangelios`, `Hechos`, `Epístolas paulinas`, `Epístolas generales`, `Apocalipsis`
- `ch`: número de versículos de cada capítulo **según el texto RV 1909** (longitud = nº de capítulos).
- Nombres en español con tildes (Génesis, Éxodo, Levítico, Números, Deuteronomio, Josué, Jueces, Rut,
  1 Samuel, …, Cantares, Isaías, …, Apocalipsis). `abbr` corta estilo español (Gn, Ex, Lv, Nm, Dt, …, Ap).

## `refs.json`
Referencias a nivel de versículo. Un arreglo de arreglos, **un registro por línea**:
```
[
[1001001,43001001,43001003,372],
[1001001,19033006,0,180],
...
]
```
Cada registro: `[from, to, toEnd, votes]`
- `toEnd` = id final si el destino es un rango (mismo libro), si no `0`.
- Solo `votes >= minVotes` (umbral elegido para que el archivo pese ≈ 3–5 MB; documentarlo en `meta.json`).
- Ordenado por `from`, luego `votes` descendente.
- Descartar referencias cuyo origen o destino no exista en el texto RV 1909.

## `chapters.json`
Agregado capítulo↔capítulo para el diagrama de arcos general (usa **todas** las refs con votes > 0, no solo las filtradas).
Un registro por línea:
```
[
[0,1031,12,840],
...
]
```
Cada registro: `[gFrom, gTo, count, sumVotes]` con `gFrom < gTo` (no dirigido; sumar ambas direcciones).
Excluir pares del mismo capítulo.

## `text/{osis}.json` (66 archivos, p. ej. `text/John.json`)
Arreglo de capítulos; cada capítulo es un arreglo de strings (versículos 1..n), texto plano
sin marcas, números de Strong, notas ni etiquetas:
```json
[["En el principio era el Verbo, y el Verbo era con Dios, y el Verbo era Dios.", "..."], [...]]
```

## `meta.json`
```json
{
  "text": {"name":"Reina-Valera 1909","license":"Dominio público","source":"<URL>"},
  "refs": {"name":"OpenBible.info Cross References","license":"CC BY","source":"https://www.openbible.info/labs/cross-references/","note":"Derivado del Treasury of Scripture Knowledge"},
  "minVotes": 0, "refsTotal": 0, "refsIncluded": 0, "refsDropped": 0, "chapterLinks": 0,
  "generated": "YYYY-MM-DD"
}
```
