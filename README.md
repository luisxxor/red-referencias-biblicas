# Red de Referencias Bíblicas

Grafo interactivo de referencias cruzadas de la Biblia, en español, con el texto de la
**Reina-Valera 1909** (dominio público).

**En línea:** <https://luisxxor.github.io/red-referencias-biblicas/>

- **Vista general:** diagrama de arcos animado con los 1189 capítulos, de Génesis a Apocalipsis;
  cada arco une dos capítulos que se citan entre sí.
- **Explorador de versículos:** busca "Juan 3:16", "jn 3 16" o "1 Co 13:4" y navega un grafo de
  fuerzas con las referencias y los versículos que lo citan, junto con el texto de cada uno.
- Filtros por testamento y género, tema claro y oscuro, y diseño adaptado a celular.

## Cómo abrirlo

La página carga sus datos con `fetch`, así que necesita servirse por HTTP: no funciona abriendo
`index.html` con doble clic. En Windows:

```powershell
cd site
powershell -NoProfile -ExecutionPolicy Bypass -File abrir.ps1
```

Eso abre `http://localhost:8765/`. Sirve también cualquier servidor estático
(por ejemplo `python -m http.server` dentro de `site/`) o GitHub Pages.

## Estructura

```
site/
  index.html        la aplicación (HTML, CSS y JS en un solo archivo; usa D3 desde cdnjs)
  abrir.ps1         servidor local mínimo para Windows
  data/
    books.json      66 libros: nombre, abreviatura, testamento, género, versículos por capítulo
    refs.json       referencias versículo a versículo (votos >= 4)
    chapters.json   conexiones agregadas capítulo a capítulo (todas las referencias)
    meta.json       fuentes, licencias y conteos
    text/*.json     texto RV 1909 por libro
tools/
  build_data.ps1    genera site/data/ a partir de las fuentes
CONTRACT.md         formato de los datos
```

## Regenerar los datos

1. Descarga las referencias: <https://a.openbible.info/data/cross-references.zip>
2. Descarga el texto USFM: <https://ebible.org/Scriptures/spaRV1909_usfm.zip>
3. Descomprime ambos y ejecuta:

```powershell
powershell -NoProfile -File tools\build_data.ps1 -RefsFile <ruta>\cross_references.txt -UsfmDir <carpeta-usfm> -OutDir site\data
```

`-MinVotes N` fija el umbral de votos; si se omite, se elige el menor que deja `refs.json` en unos 4 MB.

## Créditos y licencias

- **Texto bíblico:** Reina-Valera 1909, dominio público. Fuente: [eBible.org](https://ebible.org/find/details.php?id=spaRV1909).
- **Referencias cruzadas:** [OpenBible.info](https://www.openbible.info/labs/cross-references/),
  bajo licencia [CC BY](https://creativecommons.org/licenses/by/4.0/). Derivadas del
  *Treasury of Scripture Knowledge*.
- **Código:** licencia MIT (ver [LICENSE](LICENSE)). La licencia MIT cubre solo el código; los datos
  conservan las licencias indicadas arriba.
