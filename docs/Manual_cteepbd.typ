// Manual de `cteepbd`.
//
// Compilación:  typst compile --root=.. Manual_cteepbd.typ build/Manual_cteepbd.pdf

// ---------------------------------------------------------------------------
// Datos del informe
// ---------------------------------------------------------------------------

#let version = "1.0"
#let fecha = "diciembre de 2026"

#let authors = (
  ("Rafael Villar Burke", "pachi@ietcc.csic.es"),
  ("Daniel Jiménez González", "danielj@ietcc.csic.es"),
  ("Marta Sorribes Gil", "msorribes@ietcc.csic.es"),
)

#let year-range = "2018-2026"
#let entity = "Ministerio de Fomento"
#let institution = "Instituto de Ciencias de la Construcción Eduardo Torroja (IETcc-CSIC)"
#let group = "Grupo de Energética Edificatoria de la Unidad de Calidad en la Construcción (IETcc-CSIC)"

// ---------------------------------------------------------------------------
// Tipografía y estilo de los elementos
// ---------------------------------------------------------------------------

#set page(
  paper: "a4",
  margin: (
    top: 3.5cm,
    bottom: 2.5cm,
    x: 2cm,
    // , header: 1.5cm, footer: 0.5cm
  ),
  // header-ascent: 0pt,
  // footer-descent: 0pt,
  // header: none,
  footer: context {
    let total = counter(page).final().first()
    grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      align: (left, right),
      // vertical-alignment: bottom,
      text(size: 7.5pt, fill: gray)[Versión #version / #fecha],
      text(size: 7.5pt, fill: gray)[Página *#counter(page).display("1")* de *#total*],
    )
  },
)

#set text(
  font: ("Nimbus Sans", "Arial", "Liberation Sans"),
  size: 10pt,
  lang: "es",
  region: "es",
  // hyphenate: false,
)

#set par(
  justify: true,
  leading: 0.52em,
)

#set heading(numbering: "1.1.1.")
#show heading: set block(above: 2em, below: 1em)
#show heading.where(level: 1): set block(spacing: 2em)

#set outline(depth: 3, indent: 1.5em)
#show outline.entry.where(level: 1): set outline.entry(fill: [])
#show outline.entry.where(level: 1): set text(weight: "bold")

// Tablas: leyenda arriba, en negrita, y sin saltar de página.
#show figure.caption: set text(size: 9pt, weight: "bold")
#set figure.caption(position: top)
#show figure: set block(breakable: true)

#show table: set text(size: 9pt)
#set table(
  stroke: (x, y) => (
    left: 0pt, //if x == 0 or y > 0 { 1pt } else { 0pt },
    right: 0pt,
    top: if y == 0 { 1pt } else { if y == 1 { 0.5pt } else { 0pt } },
    bottom: 1pt,
  ),
)

// Enlaces en azul (hyperref con colorlinks).
#show ref: it => {
  set text(fill: blue)
  let el = it.element
  if el != none and el.func() == heading {
    link(el.location(), [#it (#el.body)])
  } else {
    link(el.location(), it)
  }
}
#show link: set text(fill: blue)

// Funciones auxiliares --------------------------------------------------------

/// Caja sombreada para notas y textos secundarios (equivalente a `myquote`).
#let nota(tam: 9pt, cuerpo) = align(center, block(
  width: 90%,
  inset: (x: 10pt, y: 7pt),
  fill: rgb("#f2f2f2"),
)[
  #set align(start)
  #set text(size: tam)
  #cuerpo])

/// Línea de comandos (equivalente a `Verbatim`).
#let comando(cmd) = {
  show raw: set text(ligatures: false, features: ("calt": 0))
  set text(size: 8pt, font: ("Liberation Mono", "DejaVu Sans Mono"), fill: gray.darken(75%))
  set align(start)
  set par(justify: false)
  // show "--": "-\u{200A}-"
  pad(left: 3%, right: 3%, block(
    width: 100%,
    above: 1.0em,
    below: 1.0em,
    fill: rgb("#ececec"),
    // stroke: silver,
    inset: (x: 6pt, y: 4pt),
    [\$#h(0.5em)#raw(cmd)],
  ))
}

// Rellena por la izquierda el texto de `val` con ceros hasta `ancho` caracteres
#let pad-left(val, ancho) = {
  let s = str(val)
  let n = ancho - s.len()
  if n <= 0 { return s }
  let cabecera = "0" * n
  cabecera + s
}

// Listado de archivo de texto plano
#let listado(path, heading: none, lang: "plain") = {
  set text(size: 9pt)
  set align(start)

  [
    #if heading != none { align(center, heading) }
    #block(
      fill: rgb("#fffdf0"),
      width: 100%,
      inset: 1em,
      stroke: (top: gray + 0.5pt, bottom: gray + 0.5pt),
      breakable: true,
      raw(read(path).trim(), lang: lang),
    )
  ]
}

#let texto-cteepbd(texto, heading: none, desde: 1, hasta: none, numbers: true) = {
  let lineas = texto.trim().split("\n")
  let fin = if hasta == none { lineas.len() } else { hasta }
  let ancho = str(fin).len()

  set text(size: 9pt)
  set align(start)
  show raw.line: it => if numbers {
    [#text(size: 6pt, fill: gray, pad-left(it.number + desde - 1, ancho))~~~#it.body]
  } else {
    [#it.body]
  }

  let contenido = lineas.slice(desde - 1, fin).join("\n")

  [
    #if heading != none { align(center, heading) }
    #block(
      width: 100%,
      stroke: (top: gray + 0.5pt, bottom: gray + 0.5pt),
      inset: 1em,
      fill: rgb("#fffdf0"),
      breakable: true,
      raw(
        lang: "cteepbd",
        syntaxes: "cteepbd.syn",
        block: true,
        contenido,
      ),
    )
  ]
}

// Listado de archivos cteepbd / csv
#let listado-cteepbd(path, caption: true, desde: 1, hasta: none, numbers: true) = {
  texto-cteepbd(
    read(path),
    heading: if caption == true { path } else { none },
    desde: desde,
    hasta: hasta,
    numbers: numbers,
  )
}

// ---------------------------------------------------------------------------
// Documento
// ---------------------------------------------------------------------------

// PORTADA ---------------------------------------------------------------
#v(8cm)

#align(center)[
  #text(size: 14pt, weight: "bold")[Manual de #raw("cteepbd")]
  #v(0.5cm)
  #text(size: 11.5pt)[
    Programa de cálculo de la eficiencia energética de los edificios \
    para su aplicación al CTE DB-HE (procedimiento EN ISO 52000-1) y formatos de datos
  ]
]

#v(1fr)
/// Caja de copyright y autores de la portada.
#align(center, block(
  width: 75%,
  inset: 10pt,
  stroke: 0.5pt + black,
  align(left, text(
    size: 8pt,
  )[*© #year-range #entity*\
    *#hide([© #year-range ])#institution*

    *Autores:*

    #h(1em)#group
    #for a in authors [
      \ #h(1em)#a.at(0) #link("mailto:" + a.at(1))[#raw("<")#a.at(1)#raw(">")]
    ]
  ]),
))
#v(1.5cm)

// INDICE ----------------------------------------------------------------
#pagebreak(weak: true)
#outline()
#pagebreak(weak: true)

// --------------------------------------------------------- 1 INTRODUCCION

= Introducción <sec:introduccion>

Este manual documenta el programa `cteepbd`, elaborado por el _Instituto de Ciencias de la Construcción Eduardo Torroja (IETcc-CSIC)_ en el marco del convenio vigente con el _Ministerio de Fomento_, que implementa la metodología de cálculo de la eficiencia energética de los edificios descrita en la norma _EN ISO 52000-1:2017_ de _Eficiencia energética de los edificios. Evaluación global. Parte 1: Marco general y procedimientos_ dentro del alcance de la _Directiva 2010/31/UE_ relativa a la _eficiencia energética de los edificios_ (_EPDB_).

El objetivo del programa es facilitar la aplicación de la metodología al _Documento Básico de Ahorro de Energía_ del _Código Técnico de la Edificación_ (_CTE DB-HE_) y la adaptación de las herramientas de evaluación de la eficiencia energética.

El manual describe la interfaz de usuario del programa _cteepbd_ y el formato de los archivos de datos de entrada y salida. Los datos de entrada incluyen los valores de producción y consumo energético del edificio, así como los factores de paso empleados para el cálculo, y los de salida, el consumo de energía primaria no renovable, consumo de energía primaria total, emisiones de CO2, entre otros.

El programa calcula la energía suministrada al edificio (desde redes de abastecimiento o producida _in situ_) y la energía exportada (a la red y a usos no EPB) para obtener diversos indicadores de la eficiencia energética del edificio, expresada como energía ponderada, tomando en consideración los factores de paso de los distintos vectores energéticos y el factor de exportación ($k_"exp"$).

#nota(tam: 8.5pt)[
  This manual documents the `cteepbd` application, developed under the current agreement by the _Instituto de Ciencias de la Construcción Eduardo Torroja (IETcc-CSIC)_ and the spanish _Ministerio de Fomento_, which implements the calculation methodology in the current draft of the _EN ISO 52000-1:2017_ standard, on _Energy performance of buildings - Overarching EPB assessment - Part 1: General framework and procedures_. The standard sets a consistent framework to implement the _EPB Directive recast (2010/31/UE)_ on the _energy efficiency of buildings_ and this application aims to ease the implementation of the standard in the national building regulations and the adaptation of the existing energy performance evaluation tools.

  This manual describes the user interface of the _cteepbd_ application and its input and output formats, including the building energy use and   generation.

  The application evaluates both the delivered and exported energy according to the evaluation framework, taking into consideration the weighting factors for each energy carrier as well as the exported energy factor ($k_"exp"$).
]

// -------------------------------------------------------
#pagebreak()
= Uso del programa <sec:usoprograma>

== Uso básico

La interacción con el programa (`cteepbd`, o `cteepbd.exe` en sistemas Windows) se produce a través de la línea de comandos (señalada con \$ en este texto) indicando los parámetros deseados, que han de incluir al menos el archivo con los componentes energéticos#footnote[Estos datos se obtienen a partir de los resultados de un programa de evaluación de la eficiencia energética.] y los factores de paso:

#comando("cteepbd -c test_data/cte_test_carriers.csv -l PENINSULA")

La ejecución del programa procesa el archivo de componentes energéticos (`cte_test_carriers.csv` en el ejemplo) y emite los resultados por pantalla (balance de energía primaria y emisiones (paso B) en el ejemplo):

#figure(
  caption: [ejemplo de salida de resultados de `cteepbd`],
  listado("../test_data/output/cte_test_carriers.out"),
)

De forma análoga, el programa permite obtener los resultados anteriores, incrementados con la fracción renovable de la demanda de ACS, obtenida considerando el perímetro próximo, del siguiente modo:

#comando("cteepbd -c test_data/cte_test_carriers.csv -l PENINSULA --demanda_total_acs 2800 > balance_acs.txt")

#figure(
  caption: [ejemplo de salida de resultados de `cteepbd` con fracción renovable de la demanda],
  listado("../test_data/output/cte_test_carriers_dem_ACS.out"),
)

#pagebreak()
== Uso detallado

=== Ayuda del programa

La llamada al programa sin ningún parámetro o con las opciones `-h` o `--help` muestra la ayuda:

#comando("cteepbd --help")

#figure(
  caption: [interfaz de línea de comandos de `cteepbd`],
  listado("../test_data/output/salida_ayuda.txt"),
)

#nota(tam: 8.5pt)[
  Aunque el programa está concebido para calcular la eficiencia energética con factores de paso y factor exportación arbitrarios, emplea de manera predeterminada valores normativos.

  Los resultados obtenidos solamente tienen sentido para la justificación de valores normativos si se utilizan con los parámetros adecuados.
]

=== Argumentos de definición de los datos de entrada

Algunos de los argumentos de la interfaz del programa `cteepbd` sirven para definir los datos de entrada para el cálculo del balance energético. Estos datos tienen preferencia sobre los parámetros definidos en los metadatos del archivo de definición de componentes energéticos.

*`-a`, `--arearef <AREAREF>`*

Este argumento indica el área de referencia para el cálculo de ratios por superficie. Debe tenerse en cuenta que el balance energético no se calcula repercutido por superficie, sino en valor total, y solamente algunos tipos de salida utilizan este dato para algunos indicadores de eficiencia energética.

*`-k`, `--kexp <KEXP>`*

Este argumento indica el factor de exportación $k_"exp"$ usado para calcular la eficiencia energética. En condiciones _CTE DB-HE_ toma el valor 0.0.

*`-c`, `--archivo_componentes <ARCHIVO_COMPONENTES>`*

Este argumento indica la ruta del archivo que define los componentes energéticos sobre los que se realiza el cálculo de la eficiencia energética. Tiene el formato definido en la @sec:formatocomponentes e incluye metadatos que pueden definir también algunos parámetros de cálculo, aunque con menor prioridad que las opciones definidas explícitamente a través de la interfaz del programa. El valor "-" indica la lectura de los datos desde la entrada estándar.

*`-f`, `--archivo_factores <ARCHIVO_FACTORES>`*

Este argumento indica la ruta del archivo de definición de los factores de paso para el cálculo de la eficiencia energética. Tiene el formato definido en la @sec:formatofactorespaso. Alternativamente, estos factores de paso pueden definirse mediante una localización (ver argumento `-l`).

*`-l LOCALIZACION`*

Este argumento indica los factores de paso para el cálculo de la eficiencia energética a partir de una localización. Puede tomar los valores `PENINSULA`, `CANARIAS`, `BALEARES` o `CEUTAMELILLA` para generar los factores de paso reglamentarios correspondientes a dichas zonas#footnote[El _Documento Reconocido del Reglamento de Instalaciones Térmicas en los Edificios (RITE) Factores de emisión de CO2 y coeficientes de paso a energía primaria de diferentes fuentes de energía final consumidas en el sector de edificios en España_ del 20/07/2014 y de aplicación desde el 14/01/2016 contiene los valores aplicables en cada uno de los casos.].

*`--cogen COGEN_ren COGEN_nren COGEN_co2`*

Este argumento indica los 3 factores de exportación a la red (parte renovable, parte no renovable y emisiones) de la electricidad cogenerada. Estos factores no necesariamente se definen reglamentariamente y no se pueden deducir de la localización sino que dependen de las características técnicas de la instalación de cogeneración y, por tanto, deben ser definidos por el usuario. Las unidades son $"kWh"\/"kWh"_f$ y $"kg"_"CO2e"\/"kWh"_f$ para energía primaria y emisiones, respectivamente.

El ejemplo `--cogen 0 2.5 0.3` indica que el factor de paso de exportación a la red es de 0 para la parte renovable, de 2.5 para la no renovable y de 0.3 para las emisiones.

*`--cogennepb COGENNEPB_ren COGENNEPB_nren COGENNEPB_co2`*

Este argumento indica los 3 factores de exportación a usos no EPB (parte renovable, parte no renovable y emisiones) de la electricidad cogenerada. Estos factores no necesariamente se definen reglamentariamente y no se pueden deducir de la localización sino que dependen de las características técnicas de la instalación de cogeneración y, por tanto, deben ser definidos por el usuario. Las unidades son $"kWh"\/"kWh"_f$ y $"kg"_"CO2e"\/"kWh"_f$ para energía primaria y emisiones, respectivamente.

El ejemplo `--cogennepb 0 2.5 0.3` indica que el factor de paso de exportación a usos no EPB es de 0 para la parte renovable, de 2.5 para la no renovable y de 0.3 para las emisiones.

*`--red1 RED1_ren RED1_nren RED1_co2`*

Este argumento indica los 3 factores de paso del vector energético `RED1` (paso a energía renovable, paso a energía no renovable y emisiones). Este vector resulta útil para modelizar redes de distrito de calor y/o frío y no pueden deducirse de la localización del edificio, siendo por tanto definidos por el usuario a partir de las características técnicas de la red. Las unidades son $"kWh"\/"kWh"_f$ y $"kg"_"CO2e"\/"kWh"_f$ para energía primaria y emisiones, respectivamente.

El ejemplo `--red1 0 1.3 0.3` indica que los factores de paso renovable y no renovable del vector `RED1` son 0 (parte renovable), 1.3 (parte no renovable) y 0.3 (emisiones).

*`--red2 RED2_ren RED2_nren RED2_co2`*

Este argumento indica los 3 factores de paso del vector energético `RED2` (paso a energía renovable, paso a energía no renovable y emisiones). Este vector resulta útil para modelizar redes de distrito de calor y/o frío y no pueden deducirse de la localización del edificio, siendo por tanto definidos por el usuario a partir de las características técnicas de la red. Las unidades son $"kWh"\/"kWh"_f$ y $"kg"_"CO2e"\/"kWh"_f$ para energía primaria y emisiones, respectivamente.

El ejemplo `--red2 0 1.3 0.3` indica que los factores de paso renovable y no renovable del vector `RED2` son 0 (parte renovable), 1.3 (parte no renovable) y 0.3 (emisiones).

*`--demanda_anual_acs <DEM_ACS>`*

Este argumento indica la demanda total anual para el servicio de agua caliente sanitaria (ACS), en $"kWh"$ , usado para calcular el porcentaje de la demanda de ACS de origen renovable en el perímetro próximo. Permite el cálculo del indicador de la sección 4 del DB-HE. Este cálculo puede realizarse solo en aquellos casos en los que no se utiliza para producir ACS electricidad procedente de cogeneración. En el caso de usar biomasa y esta no se combina únicamente con otros consumos de energía ambiente o de red de distrito, puede ser necesario definir el porcentaje de la demanda satisfecha por los sistemas que consumen biomasa usando los metadatos `CTE_DEMANDA_ACS_PCT_BIOMASA` y/o `CTE_DEMANDA_ACS_PCT_BIOMASADENSIFICADA`.

*`--fp_version <FP_VERSION>`*

Este argumento selecciona la tabla de factores de paso usada por defecto, bien `CEEE2026`, para los valores oficiales definidos en el documento reconocido de la certificación energética de los edificios de noviembre de 2026 o `RITE2014`, para los definidos en el documento reconocido del RITE de
20/07/2014.

=== Argumentos de salida de valores de entrada modificados

Estos argumentos permiten obtener una salida en archivos de texto del procesado inicial de los datos de entrada.

*`--oc GEN_ARCHIVO_COMPONENTES`*

Este argumento indica la ruta de salida del archivo con los componentes preprocesados para realizar el cálculo de la eficiencia energética. El preproceso de los componentes consiste en el completado de los balances definidos implícitamente, tal como la definición de las producciones del vector `MEDIOAMBIENTE` que deriven de consumos de ese vector y que no hayan sido definidas explícitamente.

*`--of GEN_ARCHIVO_FACTORES`*

Este argumento indica la ruta de salida del archivo con los factores de paso generados para el cálculo de la eficiencia energética. Los factores generados incluyen un preproceso que define a partir de la localización, los factores definidos por el usuario o un archivo de factores de paso, todos los factores necesarios para el cálculo, tanto en paso A como en paso B. Esta opción interactúa con la opción `--no_simplifica_fps`.

=== Argumentos de salida de resultados

*`--json ARCHIVO_SALIDA_JSON`*

Este argumento indica la ruta de salida de un archivo en formato JSON con la información detallada del cálculo de la eficiencia energética. Las propiedades definidas en el objeto se detallan en la @sec:formatosalida.

*`--json_output`*

Este argumento sustituye la salida de texto convencional a la salida estándar por el resultado de la evaluación en formato JSON. Esta opción es incompatible con las opciones `-v` y `--licencia`.

*`--txt ARCHIVO_SALIDA_TXT`*

Este argumento indica la ruta de salida de un archivo en formato de texto plano, con información general del cálculo de la eficiencia energética. Las propiedades definidas en el objeto se detallan en la @sec:formatosalida.

*`--xml ARCHIVO_SALIDA_XML`*

Este argumento indica la ruta de salida de un archivo en formato XML, con información básica del cálculo de la eficiencia energética. El formato se detalla en la @sec:formatosalida.

=== Otros argumentos

*`--xml_version`*

Este argumento indica la versión del formato XML a utilizar para la salida de datos. Puede adoptar los valores `2.1` o `3.0`.

*`--no_simplifica_fps`*

Este argumento evita la simplificación de los factores de paso que de forma predefinida se realiza y que elimina aquellos factores de paso que no son necesarios para evaluar los componentes energéticos de la entrada de datos.

*`--licencia`*

Este argumento muestra la licencia de distribución del programa (MIT).

== Manejo de errores

`cteepbd` informa al sistema operativo del resultado de la ejecución del programa mediante códigos de error. Usa un valor 0 cuando la ejecución es correcta (no se han producido errores) y valores distintos de 0 para informar del tipo de error genérico que se ha producido. Además, mientras que los resultados e información del programa se muestran a través de la salida estándar (`stdout`), la información de error, más detallada que los códigos de salida, se emite en la salida de error (`stderr`). Esto permite redirigir de forma separada la información de error para su procesado.

Actualmente, `cteepbd` utiliza los siguientes códigos de salida:

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (right, left, left),
    table.header([Código], [ID], [Resultado]),
    [0], [ _OK_], [El programa ha finalizado correctamente ],
    [64], [ _USAGE_], [Uso incorrecto del programa ],
    [65], [ _DATAERR_], [Datos de entrada incorrectos ],
    [73], [ _CANTCREAT_], [No se puede crear un archivo ],
    [74], [ _IOERR_], [Error en la E/S ],
  ),
  caption: [Códigos de salida del programa],
)

// --------------------------------------------- 3 FORMATOS DE ENTRADA DE DATOS
#pagebreak(weak: true)
= Formatos de entrada de datos <sec:formatosentrada>

== Archivo de definición de componentes energéticos <sec:formatocomponentes>

El archivo de definición de componentes energéticos detalla la energía
consumida y producida en el edificio en cada intervalo de cálculo, según su
origen y el uso al que se destina la energía, así como un conjunto de metadatos
asociados a dicha información.

Cada línea del archivo define un metadato o un componente energético usando una
variante del formato de _valores separados por comas_#footnote[El formato
  está documentado en el estándar RFC 4180
  (#link("https://tools.ietf.org/html/rfc4180")).]. El archivo puede incluir también
líneas en blanco y comentarios (líneas que empiezan por `#` y que no son
metadatos), que se ignoran al ser procesadas.

#figure(
  caption: [archivo de definición de componentes energéticos],
  listado-cteepbd("../test_data/cte_test_carriers.csv", caption: false, numbers: true),
)

=== Metadatos

Las líneas de metadatos asocian un valor a una clave y permiten asociar datos al
conjunto de componentes energéticos (p.ej. el área de referencia del edificio).

Su formato es: el texto `\#META`, seguido de uno o más espacios, el texto que
define la clave (sin espacios intermedios), un separador de dos puntos (`:`),
y el valor asociado (que puede contener cualquier carácter alfanumérico).

En el ejemplo, la siguiente línea define un metadato con clave
`CTE_AREAREF` y valor `200.0`:

#figure(
  caption: [línea de metadato],
  listado-cteepbd("../test_data/cte_test_carriers.csv", caption: false, desde: 5, hasta: 5, numbers: false),
)

Para el archivo de definición de los componentes energéticos se establecen las
siguientes claves conocidas de metadatos y los valores que pueden adoptar (todos
los valores numéricos usan de separador decimal el punto):

- `CTE_ACS_DEMANDA_ANUAL`: valor numérico que indica la demanda anual de ACS
  (kWh/a) para el cálculo del porcentaje de la demanda de fuentes renovables;
- `CTE_DEMANDA_ACS_PCT_BIOMASA`: valor numérico que indica el porcentaje de
  la demanda de ACS cubierto por biomasa;
- `CTE_AREAREF`: valor numérico que indica el área de referencia (superficie
  útil);
- `CTE_KEXP`: valor numérico que indica el factor de exportación;
- `CTE_LOCALIZACION`: cadena de texto que indica la localización que define
  los factores de paso reglamentarios y puede adoptar los valores: `CANARIAS`,
  `CEUTAMELILLA`, `BALEARES` o `PENINSULA`;
- `CTE_COGEN`: tres valores numéricos separados por una coma, que indican los
  factores de paso (energía primaria renovable, no renovable y emisiones) para
  exportación a la red de electricidad cogenerada;
- `CTE_RED1`: tres valores numéricos separados por una coma, que definen los
  factores de paso (energía primaria renovable, no renovable y emisiones) de la
  red de distrito 1 (vector energético `RED1`);
- `CTE_RED2`: tres valores numéricos separados por una coma, que definen los
  factores de paso (energía primaria renovable, no renovable y emisiones) de la
  red de distrito 2 (vector energético `RED2`);
- `CTE_DEMANDA_ACS_PCT_BIOMASA`: porcentaje de la demanda de ACS que se cubre
  con el consumo del vector `BIOMASA`. Puede ser necesario para el cálculo de
  la fracción renovable de la demanda de ACS cuando se genere ACS empleando
  sistemas que consumen biomasa de distinto tipo y/o vectores que no son
  `MEDIOAMBIENTE`, `RED1` o `RED2`;
- `CTE_DEMANDA_ACS_PCT_BIOMASADENSIFICADA`: porcentaje de la demanda de ACS
  que se cubre con el consumo del vector `BIOMASADENSIFICADA`. Puede ser
  necesario para el cálculo de la fracción renovable de la demanda de ACS cuando
  se genere ACS empleando sistemas que consumen biomasa de distinto tipo y/o
  vectores que no son `MEDIOAMBIENTE`, `RED1` o `RED2`;

Al hacer una llamada al programa `cteepbd` los valores definidos en los
anteriores metadatos del archivo de componentes tienen preferencia sobre los
valores por defecto, pero tienen menor precedencia que los definidos a través de
las opciones del programa. Es decir, para el área de referencia se prefiere, en
primer lugar, el valor dado a través de la opción `-a`, en segundo lugar, al
valor definido para el metadato de clave `CTE_AREAREF` y, en tercer lugar, al
valor por defecto de 1,0.

=== Componentes energéticos <sec:componentesenergeticos>

_Estructural general_

Los componentes energéticos (producción o consumo) tienen la siguiente estructura
de columnas (valores separados por comas):

- campo `vector`, de nombre del vector energético;
- campo `tipo`, que indica si se trata de energía producida o consumida;
- campo `subtipo`, que identifica el origen de la energía producida o el uso
  de la energía consumida;
- campo `servicio`, que identifica el servicio atendido;
- campos `valor`, con un valor numérico (con un punto como separador decimal)
  para cada paso de tiempo;
- un campo opcional `comentario`, que puede contener cualquier texto y no
  está precedido de una coma, sino de una almohadilla `\#`.

Las dos siguientes líneas definen un componente de producción de energía y otro
componente de consumo de energía:
#figure(
  caption: [líneas de componentes de producción y consumo de energía],
  texto-cteepbd(
    "
    ELECTRICIDAD, PRODUCCION, INSITU, NDEF, 34.21, 41.94, 64.94, 73.88, 88.44, 88.64, 91.04, 76.15, 52.84, 39.26, 27.43, 26.26 # PV 5m2 (5kWp)
    ELECTRICIDAD, CONSUMO, EPB, VEN, 98.74, 89.18, 98.74, 95.55, 98.74, 95.55, 98.74, 98.74, 95.55, 98.74, 95.55, 98.74 # VENTILACIÓN
  ",
  ),
)

#nota[
  La definición de los componentes de energía producida y consumida permite
  obtener un balance de la energía suministrada al edificio y de la energía
  exportada.

  Además del suministro de energía a través de combustibles, deben tenerse en
  cuenta otros flujos de energía que se consideran también parte de la energía
  suministrada al edificio y, por tanto, deben reflejarse en componentes de
  energía producida y/o consumida. Se detallan a continuación, estos otros
  flujos, clasificados según su perímetro de ubicación (_in situ_, próximo o
  lejano):

  - _Sistemas o componentes del perímetro in situ (on-site)_
    - Sistemas técnicos del edificio situados _in situ_ y que producen energía
      a partir de fuentes renovables;
    - energía solar capturada por paneles solares térmicos;
    - _enfriamiento gratuito_ como energía renovable;
    - _calentamiento gratuito_, como energía renovable;
    - calor del medioambiente capturado por bombas de calor;
    - electricidad producida por aerogeneradores.
  - _Sistemas o componentes del perímetro próximo (nearby)_
    - Calor suministrado a través de una red de distrito;
    - Refrigeración suministrada a través de una red de distrito;
    - Calor producido con biomasa sólida (normal o densificada).
  - _Sistemas o componentes del perímetro lejano (distant)_
    - Producción eléctrica a partir de fuentes renovables.
    - Producción de energía a partir de biogas o biocombustibles.

  *NOTA:* La energía renovable pasiva (efectos sobre la demanda) no se
  considera a estos efectos como energía suministrada.
]

_Vectores energéticos (`vector`)_

La lista de vectores energéticos posibles es la siguiente:

#columns(3, gutter: 1em)[
  - `ELECTRICIDAD`
  - `GASOLEO`
  - `GLP`
  - `GASNATURAL`
  #colbreak()
  - `CARBON`
  - `BIOMASA`
  - `BIOMASADENSIFICADA`
  - `BIOCARBURANTE`
  #colbreak()
  - `MEDIOAMBIENTE`
  - `RED1`
  - `RED2`
]

Los vectores `RED1` y `RED2` representan vectores energéticos genéricos,
cuyos factores de paso están definidos por el suministrador, y corresponden a
redes de distrito de frío y/o calor. El vector energético `MEDIOAMBIENTE`
representa la energía térmica procedente del medioambiente (capturada por bombas
de calor, paneles solares térmicos, etc).

_Tipos (`tipo`)_

El tipo de componente energético puede tomar los valores:

- `PRODUCCION` para un componente de energía producida
- `CONSUMO` para un componente de energía consumida.

_Subtipos (`subtipo`)_

Dependiendo del tipo de componente puede definir el origen de la energía
producida o el uso de la energía consumida.

- Para componentes de *producción* de energía puede adoptar los valores:
  - `INSITU`, para vectores producidos _in situ_ (energía térmica o
    electricidad de procedencia solar, electricidad generada con el viento o
    energía térmica extraída del medioambiente con bombas geotérmicas,
    aerotérmicas o hidrotérmicas);
  - `COGENERACION` para la electricidad procedente de sistemas de
    cogeneración.
- Para componentes de *consumo* de energía el subtipo puede tomar los valores:
  - `EPB`, cuando la energía consumida se destine a servicios considerados
    EPB (calefacción, refrigeración, ventilación y ACS en el caso de uso
    residencial y también la iluminación para uso terciario)#footnote[Se entienden
      incluidos también en los servicios EPB la humidificación y
      deshumidificación.];
  - `NEPB`, para el resto de servicios.

_Servicios atendidos (`servicio`)_

El servicio al que se destina la producción o que genera el consumo puede tomar
los siguientes valores:

- `ACS` - Agua caliente sanitaria
- `CAL` - Calefacción
- `REF` - Refrigeración
- `VEN` - Ventilación
- `ILU` - Iluminación
- `HU` - Humidificación
- `DHU` - Deshumidificación
- `BAC` - Automatización y control del edificio
- `NDEF` - Sin servicio de destino definido

*NOTA:* Para el caso de la producción del vector energético `ELECTRICIDAD`,
por las características de su distribución, no se contempla en la versión actual
la posibilidad de asignar un servicio específico, tomándose siempre como servicio
de destino `NDEF`, que adjudica la producción a los distintos servicios en
función del porcentaje que representan respecto al consumo total de
`ELECTRICIDAD`.

_Valores (`valor`)_

Los consumos o producciones en cada intervalo de tiempo se definen a través de
valores numéricos separados por comas, usando como separador decimal el punto.
Debe definirse un valor para cada uno de los intervalos de tiempo considerados
(12 para un periodo anual con intervalos de cálculo mensuales).

Todos los registros deben emplear número igual de pasos de tiempo.

_Comentario (`comentario`)_

Este campo, con valor descriptivo, no está delimitado por un signo de coma previo
sino precedido por un signo de almohadilla (`\#`) y puede contener un texto
arbitrario, que no se tiene en cuenta en el cálculo.

*NOTA:* En el caso de que el comentario incluya la cadena
`CTEEPBD_EXCLUYE_AUX_ACS` o `CTEEPBD_EXCLUYE_SCOP_ACS` el componente es
descartado para el cálculo de la fracción renovable de la demanda de ACS. Esto
permite descartar dichos consumos (eléctricos y de energía ambiente,
respectivamente) en la contribución a la demanda de ACS. Esto permite, por un
lado, el cálculo de más casos con generación renovable de ACS (diferente de la
electricidad), para los que no se cumpliría la restricción para el cálculo de la
fracción renovable de la demanda de ACS de que no se empleen más de dos vectores
energéticos con procedencia en la red, y, por otro lado, excluir las aportaciones
de energía ambiente de equipos con un SCOP inferior al mínimo para ser considerada
una aportación renovable.

#pagebreak()
== Archivo de definición de factores de paso <sec:formatofactorespaso>

El archivo de definición de factores de paso detalla los coeficientes de
conversión de energía final a energía primaria (parte renovable y parte no
renovable) y de energía final a emisiones, en función del paso de cálculo y el
destino de la energía, así como un conjunto de metadatos asociados a dicha
información.

Cada línea del archivo define un metadato o un trío de factores de paso (parte
renovable, parte no renovable y emisiones) usando una variante del formato de
_valores separados por comas_#footnote[El formato está documentado en el
  estándar RFC 4180 (#link("https://tools.ietf.org/html/rfc4180")).]. El archivo
puede incluir también líneas en blanco y comentarios (líneas que empiezan por
`\#` y que no son metadatos), que se ignoran al ser procesadas.

#nota[
  *NOTA:* El programa `cteepbd` está preparado para funcionar con
  cualquier conjunto de factores de paso que pueda definir el usuario, pero está
  orientado a su uso, mediante opciones, con los definidos en el _Documento
  Reconocido del Reglamento de Instalaciones Térmicas en los Edificios (RITE)
  Factores de emisión de CO2 y coeficientes de paso a energía primaria de
  diferentes fuentes de energía final consumidas en el sector de edificios en
  España_ del 20/07/2014 y de aplicación desde el 14/01/2016. Estos factores son
  los utilizados también en el DB-HE 2013.
]

A continuación se muestra el archivo que correspondería a la definición de los
factores de paso peninsulares:

#figure(
  caption: [ejemplo de archivo de definición de factores de paso],
  listado-cteepbd("../test_data/factores_paso_PENINSULA_20140203.csv", caption: false),
)

=== Metadatos

Las líneas de metadatos asocian un valor a una clave y permiten asociar datos al
conjunto de componentes energéticos (p.ej. el área de referencia del edificio).

Su formato es: el texto `#META`, seguido de uno o más espacios, el texto que
define la clave (sin espacios intermedios), un separador de dos puntos (`:`),
y el valor asociado (que puede contener cualquier carácter alfanumérico).

En el ejemplo, la siguiente línea define un metadato con clave
`CTE_LOCALIZACION` y valor `PENINSULA`:

#figure(
  caption: [línea de definición de metadato],
  listado-cteepbd(
    "../test_data/factores_paso_PENINSULA_20140203.csv",
    caption: false,
    desde: 3,
    hasta: 3,
    numbers: false,
  ),
)

Para el archivo de definición de factores de paso se establecen las siguientes
claves conocidas de metadatos y los valores que pueden adoptar (todos los valores
numéricos usan de separador decimal el punto):

- `CTE_FUENTE`: cadena de texto que define el origen de los datos de factores
  de paso (actualmente puede tomar el valor `RITE2014`);
- `CTE_FUENTE_COMENTARIO`: cadena de texto que incluye información adicional
  sobre la fuente de datos;
- `CTE_LOCALIZACION`: cadena de texto que indica la localización que define
  los factores de paso reglamentarios y puede adoptar los valores: `CANARIAS`,
  `CEUTAMELILLA`, `BALEARES` o `PENINSULA`;

=== Factores de paso

Los factores de paso tienen la siguiente estructura de columnas (valores separados por comas):

- campo `vector`, con el nombre del vector energético, y que puede tener los mismos valores que los vectores definidos para los componentes energéticos (ver sección @sec:componentesenergeticos);
- campo `origen`, que define el origen de la energía: la red de suministro (`RED`), producción _in situ_ (`INSITU`) o cogeneración (`COGENERACION`);
- campo `destino`, que identifica el destino de la energía: suministro al edificio (`SUMINISTRO`), usos no EPB (`A_NEPB`) o la red de suministro (`A_RED`);
- campo `paso`, que identifica los recursos evaluados: los recursos empleados para obtener una unidad del vector energético (paso `A`), o el impacto en la red al emplear el vector energético en lugar de usar el vector energético  desde la red de suministro (paso `B`);
- campo `parte renovable`, el factor de paso desde energía final a la parte renovable de la energía primaria utilizada;
- campo `parte no renovable`, el factor de paso desde energía final a la parte no renovable de la energía primaria utilizada;
- campo `emisiones`, el factor de paso desde energía final a emisiones de CO2;
- un campo opcional `comentario`, que puede contener cualquier texto y no está separado del contenido precedente por una coma sino por una almohadilla `\#`.

La siguiente línea define, por ejemplo, los factores de paso para la energía eléctrica obtenida desde la red de suministro, en el paso A:

#figure(
  caption: [Línea de definición de factores de paso],
  listado-cteepbd(
    "../test_data/factores_paso_PENINSULA_20140203.csv",
    caption: false,
    desde: 18,
    hasta: 18,
    numbers: false,
  ),
)

Así, el suministro de 1 kWh de electricidad procedente de la red supone el consumo 0,414 kWh de energía primaria renovable, de 1.954 kWh de energía primaria no renovable y la emisión de 0,331 kg de CO2.

// ------------------------------------------ 4 FORMATOS DE SALIDA DE RESULTADOS
#pagebreak(weak: true)
= Formatos de salida de resultados <sec:formatosalida>

== Indicadores

La norma _EN ISO 52000-1_ establece, entre otros, los indicadores de eficiencia energética de los edificios: _consumo total de energía primaria_ ($C_"ep,tot"$), _porcentaje de energía primaria renovable del consumo total de energía_ ($"RER"$) y las _emisiones de $"CO"_"2e"$_ ($"CO"_"2e"$).

El programa ofrece, además de dichos indicadores (para los pasos A y A+B), la descomposición del consumo total de energía primaria en su parte renovable ($C_"ep,ren"$) y no renovable ($C_"ep,nren"$) y las emisiones de CO2 ($E_"CO2"$), como se muestra en la @tab:indicadoresFinales.

#figure(
  caption: [Indicadores de la eficiencia energética obtenidos con el programa],
  table(
    columns: 2,
    align: left,
    [*Indicador*], [*Descripción*],
    [ $C_"ep,ren"$ ], [Parte renovable del consumo de energía primaria total],
    [ $C_"ep,nren"$ ], [Parte no renovable del consumo de energía primaria total],
    [ $C_"ep,tot"$ ], [Consumo total de energía primaria],
    [$"RER"$], [Fracción de energía primaria renovable en el consumo total],
    [$E_"CO2e"$], [Emisiones de $"CO"_"2e"$],
  ),
)<tab:indicadoresFinales>

Además de estos resultados, la salida del programa muestra datos de la entrada con
la que han sido obtenidos los resultados y otros datos intermedios (balances por
vectores energéticos, balances por servicios, energía usada en servicios EPB,
energía exportada a servicios no EPB o a la red, energía total producida, etc).

== Salida simple

Esta salida se emite siempre a través de la salida estándar y se puede redirigir a un archivo, tal como se describe en la @sec:usoprograma.

La salida muestra los datos de entrada, con un nivel de detalle dependiente de las opciones de llamada al programa pero sin datos intermedios y los resultados básicos de consumo en el paso B (energía primaria y emisiones), tanto en valor absoluto como en valor repercutido por superficie.

Además, se muestran los valores repercutidos por superficie y desglosados por servicios del consumo de energía final (solo para usos EPB) y del consumo de energía primaria y las emisiones.

A continuación se muestra un ejemplo de la salida simple que genera el ejemplo `cte_test_carriers.csv`:

#figure(
  caption: [Salida simple de `cte_test_carriers.csv`],
  listado("../test_data/output/balance.plain"),
)

== Salida en formato XML <subsec:formatoxml>

Esta salida guarda la información en el formato XML.

La salida incluye los componentes energéticos (vectores), los factores de paso (fps), el factor de exportación (kexp), el área de referencia (arearef) y el balance final en paso B (ep) en términos de energía primaria repercutida por superficie con los que se han obtenido los resultados.

A continuación se muestra la salida en el formato XML para el mismo caso anterior:

#figure(
  caption: [ejemplo de salida en formato XML],
  listado("../test_data/output/balance.xml", lang: "xml"),
)

#pagebreak()
== Salida en formato JSON <subsec:formatojson>

Esta salida guarda la información en la notación de objetos de JavaScript (JSON) y permite obtener el mayor nivel de información disponible para la aplicación.

La *estructura de salida* incluye las siguientes claves, descritas en términos de energía primaria pero que, dependiendo del tipo de factores de paso, se podrían interpretar en términos de emisiones:

- `components` - los componentes energéticos;
- `wfactors` - los factores de paso;
- `k_exp` - el factor de exportación;
- `arearef` - el área de referencia;
- `balance_cr` - el balance energético para cada intervalo de cálculo y por vector energético;
- `balance` - el balance global;
- `balance_m2` - el balance global repercutido por superficie.
- `misc` - indicadores adicionales

El *factor de exportación* y el *área de referencia* tienen una representación trivial en la salida JSON, mientras que los *componentes energéticos* y *factores de paso* tienen una representación que es una traducción directa del formato de entrada indicado en los apartados correspondientes de este manual.

El *balance energético por vector energético* (`balance_cr`) incluye, para cada vector energético:

- `carrier` - el nombre del vector energético;
- `used_EPB` - la energía destinada a usos EPB, para cada intervalo;
- `used_EPB_anbyuse` - la energía destinada a usos EPB, por servicio y en total anual;
- `used_nEPB` - la energía destinada a usos no EPB, para cada intervalo;
- `used_nEPB_an` - la energía destinada a usos no EPB, en total anual;
- `produced` - la energía producida, para cada intervalo;
- `produced_an` - la energía producida, en total anual;
- `produced_bygen` - la energía producida, por origen y para cada intervalo;
- `produced_bygen_an` - la energía producida, por origen y en total anual;
- `produced_used_EPus` - la energía producida y usada en usos EPB, para cada intervalo;
- `produced_used_EPus_an` - la energía producida y usada en usos EPB, en total anual;
- `produced_used_EPus_bygen` - la energía producida y usada en usos EPB, por origen y para cada intervalo;
- `produced_used_EPus_bygen_an` - la energía producida y usada en usos EPB, por origen, en total anual;
- `f_match` - el factor de coincidencia de cargas (producción y consumo);
- `exported` - la energía exportada, para cada intervalo;
- `exported_an` - la energía exportada anualmente, en total anual;
- `exported_bygen` - la energía exportada, por origen y para cada intervalo;
- `exported_bygen_an` - la energía exportada, por origen, en total anual;
- `exported_grid` - la energía exportada a la red, para cada intervalo;
- `exported_grid_an` - la energía exportada a la red, en total anual;
- `exported_nEPB` - la exportada a usos no EPB, para cada intervalo;
- `exported_nEPB_an` - la energía exportada a usos no EPB, en total anual;
- `delivered_grid` - la energía suministrada por la red, para cada intervalo;
- `delivered_grid_an` - la energía suministrada por la red, en total anual;
- `we_delivered_grid_an` - la energía ponderada suministrada por la red, en total anual;
- `we_delivered_prod_an` - la energía ponderada suministrada por producción, en total anual;
- `we_delivered_an` - la energía ponderada suministrada, en total anual;
- `we_exported_an_A` - la energía ponderada exportada en el paso A, en total anual;
- `we_exported_nEPB_an_AB` - la energía ponderada exportada para usos no EPB en el paso AB, en total anual;
- `we_exported_grid_an_AB` - la energía ponderada exportada a la red en el paso AB, en total anual;
- `we_exported_an_AB` - la energía ponderada exportada en el paso AB, en total anual;
- `we_exported_an` - la energía ponderada exportada en el paso B, en total anual;
- `we_an_A` - la energía ponderada en el paso A, en total anual;
- `we_an_A_byuse` - la energía ponderada en el paso A, por servicio EPB y en total anual;
- `we_an` - la energía ponderada en el paso B, en total anual;
- `we_an_byuse` - la energía ponderada en el paso B, por servicio EPB y en total anual.

#nota[
  Esta salida permite, por ejemplo, calcular la energía eléctrica producida y autoconsumida como:

  `balance_cr.ELECTRICIDAD.produced_an - balance_cr.ELECTRICIDAD.exported_grid_an`

  o, como suma de los valores de los intervalos mensuales en:

  `balance_cr.ELECTRICIDAD.produced_used_EPus`
]

El *balance global* (`balance`) y el *balance global repercutido por superficie* (`balance_m2`) contienen la siguiente información, obtenida de la agregación de los resultados parciales de cada vector energético:

- `used_EPB_byuse` - Energía usada para servicios EPB, por servicio, en total anual
- `A` - Energía ponderada en el paso A, en total anual
- `A_byuse` - Energía ponderada en el paso A, por servicio EPB y en total anual
- `B` - Energía ponderada en el paso A+B, en total anual
- `B_byuse` - Energía ponderada en el paso B, por servicio EPB y en total anual
- `we_del` - Energía ponderada suministrada, en total anual
- `we_exp_A` - Energía ponderada exportada en el paso A, en total anual
- `we_exp` - Energía ponderada exportada en el paso A+B, en total anual

En los balances globales, los indicadores de energía ponderada se expresan separando la parte renovable (`ren`) de la no renovable (`nren`).

La clave de *indicadores adicionales* (`misc`) contiene datos organizados como un diccionario (hashmap) de longitud no determinada (puede ser `null`) con clave y valor de tipo texto.

En la versión actual del programa se emiten los siguientes valores:

- `fraccion_renovable_demanda_acs_nrb` - Fracción de la demanda de ACS con origen renovable considerando el perímetro próximo. Se calcula únicamente cuando se usa la opción `--demanda_anual_acs` o se incluye el metadato `CTE_ACS_DEMANDA_ANUAL` y se cumplen las restricciones para su cálculo en cuanto al origen de la energía usada. Se almacena como un texto que contiene un número decimal y se expresa en tanto por uno.
- `demanda_anual_acs` - Demanda anual de ACS aportada con la opción `--demanda_anual_acs`. Se almacena como texto y se expresa en $"kWh"$.

=== Ejemplo de salida en formato JSON

A continuación se muestra la salida en el formato JSON, para el caso anterior, incluyendo la información adicional (clave `misc` distinta a `null`):

#figure(
  caption: [ejemplo de salida en formato JSON],
  listado("../test_data/output/balance_dem_acs.json", lang: "json"),
)

// ----------------------------------------------------------------- ANEXO A
#pagebreak(weak: true)
#set heading(
  /// Numeración de anexo: `Anexo I`, `Anexo II`... y subsecciones `I.1`, `I.2`...
  /// Se aplica con `#set heading(numbering: numeracion-anexo)` y conviene
  /// reiniciar antes el contador: `counter(heading).update(0)`.
  numbering: (..nums) => {
    let n = nums.pos()
    let roman = numbering("I", n.at(0))
    if n.len() == 1 {
      "Anexo " + roman + "."
    } else {
      roman + "." + numbering("1", ..n.slice(1)) + "."
    }
  },
)

#counter(heading).update(0)

= Ejemplos <sec:anexoejemplos>

Para ilustrar el funcionamiento del programa se han implementado algunos ejemplos del anejo J del documento _ISO/TR 52000-2:2016_ que acompaña a la norma, aunque se muestran aquí en condiciones reglamentarias (factor de exportación igual a 0 y factores de paso peninsulares). Los ejemplos usan generalmente, por simplicidad, un intervalo de cálculo anual con un solo valor, y no 12 valores correspondientes a un intervalo de cálculo mensual.

Las llamadas al programa para calcular el caso se realizarían usando:

#comando("cteepbd -c ruta/archivo_componentes_caso.csv -l PENINSULA")

== Ejemplo J1: Sistema totalmente eléctrico

El ejemplo 1 es un sistema en el que todos los sistemas del edificio funcionan con un único vector energético, la electricidad, y no hay aportes de otro tipo. Esto excluye a las bombas de calor, puesto que en ese caso se consideraría que el medioambiente aporta otro vector energético. El consumo en servicios EPB es de 100 kWh y no se considera consumo para otros usos.

#figure(
  listado-cteepbd("../test_data/ejemploJ1_base.csv", caption: false),
  caption: "componentes energéticos: ejemploJ1_base.csv",
)

#figure(
  listado("../test_data/output/ejemploJ1_base.out"),
  caption: "salida de resultados: ejemploJ1_base.out",
)

== Ejemplo J2: Sistema eléctrico con producción fotovoltaica

Este caso es una variante del caso anterior, y añade producción de energía fotovoltaica (_in situ_) por un valor de la mitad de lo consumido en usos EPB, de 50 kWh.

#figure(
  listado-cteepbd("../test_data/ejemploJ2_basePV.csv", caption: false),
  caption: "componentes energéticos: ejemploJ2_basePV.csv",
)

#figure(
  listado("../test_data/output/ejemploJ2_basePV.out"),
  caption: "salida de resultados: ejemploJ2_basePV.out",
)

== Ejemplo J3: Sistema eléctrico con producción de energía fotovoltaica y exportación a la red

Este caso también es una variante del anterior, con un sistema fotovoltaico que produce más energía de la que se demanda para cubrir los servicios EPB.

#figure(
  listado-cteepbd("../test_data/ejemploJ3_basePVexcess.csv", caption: false),
  caption: "componentes energéticos: ejemploJ3_basePVexcess.csv",
)

#figure(
  listado("../test_data/output/ejemploJ3_basePVexcess.out"),
  caption: "salida de resultados: ejemploJ3_basePVexcess.out",
)

== Ejemplo J5: Sistema de gas natural con apoyo eléctrico y producción fotovoltaica

En el ejemplo J5 la demanda energética es cubierta con una caldera que consume 190 kWh de gas natural, existiendo un consumo eléctrico auxiliar de 20 kWh. Además, existe una instalación fotovoltaica que aporta 40 kWh anuales.

#figure(
  listado-cteepbd("../test_data/ejemploJ5_gasPV.csv", caption: false),
  caption: "componentes energéticos: ejemploJ5_gasPV.csv",
)

#figure(
  listado("../test_data/output/ejemploJ5_gasPV.out"),
  caption: "salida de resultados: ejemploJ5_gasPV.out",
)

== Ejemplo J6: Sistema de bomba de calor con apoyo fotovoltaico

El ejemplo J6 recoge el caso de un sistema con bomba de calor que cubre toda la demanda de servicios EPB. Esta bomba de calor eléctrica consume 59 kWh, de los cuales 40 son de origen fotovoltaico, y permiten al equipo extraer 131 kWh de calor procedente del medio ambiente que se destinan a usos EPB.

#figure(
  listado-cteepbd("../test_data/ejemploJ6_HPPV.csv", caption: false),
  caption: "componentes energéticos: ejemploJ6_HPPV.csv",
)

#figure(
  listado("../test_data/output/ejemploJ6_HPPV.out"),
  caption: "salida de resultados: ejemploJ6_HPPV.out",
)

== Ejemplo J7: Caldera y sistema de cogeneración con combustible fósil

En el ejemplo J7 incluye una caldera de gas natural que consume 100 kWh y una máquina de cogeneración que consume 158 kWh, también de gas natural. Como resultado de la cogeneración se generan 47,4 kWh de electricidad de los cuales 27,4 kWh son exportados a la red y 20 kWh son consumidos en servicios EPB.

#figure(
  listado-cteepbd("../test_data/ejemploJ7_cogenfuelgasboiler.csv", caption: false),
  caption: "componentes energéticos: ejemploJ7_cogenfuelgasboiler.csv",
)

#figure(
  listado("../test_data/output/ejemploJ7_cogenfuelgasboiler.out"),
  caption: "salida de resultados: ejemploJ7_cogenfuelgasboiler.out",
)

== Ejemplo J8: Caldera y sistema de cogeneración con combustible renovable

Este ejemplo J8 varía respecto al anterior en que los 158 kWh que consume el sistema de cogeneración provienen de biogas.

#figure(
  listado-cteepbd("../test_data/ejemploJ8_cogenbiogasboiler.csv", caption: false),
  caption: "componentes energéticos: ejemploJ8_cogenbiogasboiler.csv",
)

#figure(
  listado("../test_data/output/ejemploJ8_cogenbiogasboiler.out"),
  caption: "salida de resultados: ejemploJ8_cogenbiogasboiler.out",
)

== Ejemplo J9: Cálculo con intervalo mensual

Este ejemplo J9 muestra un caso completamente eléctrico y con usos no EPB pero detallado con intervalo de cálculo mensual.


#figure(
  listado-cteepbd("../test_data/ejemploJ9_electr.csv", caption: false),
  caption: "componentes energéticos: ejemploJ9_electr.csv",
)

#figure(
  listado("../test_data/output/ejemploJ9_electr.out"),
  caption: "salida de resultados: ejemploJ9_electr.out",
)

// ----------------------------------------------------------------- ANEXO B
#pagebreak(weak: true)
= Integración de la herramienta `cteepbd` con programas de simulación para el cumplimiento del CTE DB-HE <sec:anexointegracion>

Este apéndice detalla aquellos aspectos más relevantes para la integración de la herramienta `cteepbd` con programas de simulación energética orientada al cumplimiento del _CTE DB-HE_.

== Preparación de los datos de entrada

Los programas de simulación energética son los responsables de realizar el cálculo de la energía final consumida por el edificio y de la energía final producida.

Además de respetar el formato descrito en @sec:formatocomponentes, el archivo de componentes energéticos debe incluir#footnote[Condiciones de acuerdo con   la propuesta de actualización del DB-HE (2018) publicada para información pública. Estas condiciones podrían variar en función de las modificaciones sufridas tras el periodo de información pública.] la producción de energía obtenida _in situ_ (solar térmica, solar fotovoltaica, minieólica, geotérmica, etc) o mediante procesos de cogeneración y el consumo de energía final de los servicios de calefacción, refrigeración, ACS, ventilación y, en el caso de edificios de uso distinto al residencial privado, iluminación.

En particular, debe recalcarse, por no ser habitual este cómputo hasta el momento, que la energía final consumida ha de incluir la energía térmica (renovable) extraída del medioambiente. Por ejemplo, en el caso de una bomba de calor de SPF 2.5, se considera que por cada kWh eléctrico consumido el equipo consume también 1.5 kWh del medioambiente#footnote[Para el cálculo de la energía renovable procedente de las   bombas de calor véase la #link("https://www.boe.es/doue/2013/062/L00027-00035.pdf")[Decisión de la Comisión, de 1 de marzo de 2013, por la que se establecen las directrices para el cálculo por los Estados miembros de la energía renovable procedente de las bombas de calor de diferentes tecnologías, conforme a lo dispuesto en el artículo 5 de la Directiva 2009/28/CE del Parlamento Europeo y del Consejo [notificada con el número C(2013) 1082]].]#footnote[En el caso de las bombas de calor, también hay que tener en cuenta que en el modo de refrigeración el equipo no extrae calor del medioambiente, sino que rechaza la transmisión del calor interno del edificio, de modo que el proceso no es simétrico en términos de energía que atraviesa la frontera de evaluación.].

En el caso de que existan equipos de cogeneración, debe tenerse en cuenta que el balance de la energía producida y consumida incluye el consumo del combustible o vector energético usado para la cogeneración y la producción eléctrica con origen en la cogeneración. Dado que la energía térmica es producida y consumida _in situ_, esta no atraviesa el perímetro de evaluación y, por tanto, no figura en el balance. En caso necesario, la imputación del consumo del combustible para la cogeneración puede realizarse a los servicios térmicos o eléctricos en función del rendimiento térmico y eléctrico, y debe reflejarse coherentemente en los factores de paso asignados a la electricidad procedente de la cogeneración#footnote[Para la asignación   de factores de paso y el cálculo de la energía eléctrica y térmica producida, véanse   los Anexos I y II de la #link("https://www.boe.es/buscar/doc.php?id=DOUE-L-2012-82191")[Directiva 2012/27/UE del Parlamento Europeo y del Consejo, de 25 de octubre de 2012, relativa a la eficiencia energética, por la que se modifican las Directivas 2009/125/CE y 2010/30/UE, y por la que se derogan las Directivas 2004/8/CE y 2006/32/CE], la   #link("https://www.boe.es/buscar/doc.php?id=DOUE-L-2008-82509")[Decisión de la Comisión, de 19 de noviembre de 2008, por la que se establecen orientaciones detalladas para la aplicación del anexo II de la Directiva 2004/8/CE del Parlamento Europeo y del Consejo [notificada con el número C(2008) 7294]], y el apartado _9.6.6 Factores de paso_ de la _UNE EN ISO 52000-1_.].

== Llamada al programa y salida de resultados

El programa está pensado para ser llamado mediante un subproceso independiente, suministrando como parámetros, al menos, el archivo de componentes energéticos (p.ej. `-c componentes.cteepbd`) y la localización (p.ej. `-l PENINSULA`) del edificio.

#comando("cteepbd -c ruta/archivo_componentes_caso.csv -l PENINSULA")

El programa genera así una salida simple que puede redirigirse a un archivo para su postproceso por la herramienta de simulación o de cumplimiento reglamentario.

#comando("cteepbd -c componentes.cteepbd -l PENINSULA > resultados_cteepbd_EP.txt")

También puede usarse la opción de guardado a un archivo de texto plano:

#comando("cteepbd -c componentes.cteepbd -l PENINSULA --txt resultados_cteepbd_EP.txt")

En general, se recomienda utilizar la salida en formato _JSON_ (@subsec:formatojson), que es la que contiene información más detallada y esta se recoge en un formato estructurado, fácil de procesar.

#comando("cteepbd -c componentes.cteepbd -l PENINSULA --json resultados_cteepbd_EP.json")

== Proceso general

Para la obtención de datos generales relativos al consumo de energía final, energía primaria y emisiones se realizaría la llamada:

#comando(
  "cteepbd -c componentes.cteepbd -l PENINSULA --json resultados_cteepbd_EP.json --xml resultados_cteepbd_EP.xml",
)

Cuando se quiera obtener, además, el dato de la fracción de la demanda de origen renovable, obtenida para el perímetro próximo, se añadiría la opción
`--demanda_anual_acs DEM_ACS`:

#comando(
  "cteepbd -c componentes.cteepbd -l PENINSULA --demanda_anual_acs 2800.0 --json resultados_cteepbd_ACS_nrb_EP.json",
)

En los siguientes subapartados se muestra cómo obtener información sobre los indicadores del _CTE DB-HE_ o la certificación energética utilizando esta salida en formato _JSON_. Se hará referencia a los valores del objeto generado usando notación de punto (p.ej., `balance.B.ren` se corresponde al valor localizado con la clave `ren` en el objeto con clave `B` en el objeto con clave `balance`, perteneciente al objeto global).

== Obtención del consumo de energía primaria no renovable y total

El consumo de energía primaria no renovable, en $"kWh"\/m²$ se obtiene como resultado directo:

$C_"ep,ren" \["kWh"\/m^2\] = $ `balance_m2.B.ren`

Mientras que el consumo de energía primaria total se obtiene a partir de la suma de la parte renovable y no renovable del consumo:

$C_"ep,tot" \["kWh"\/m^2\] = C_"ep,ren" + C_"ep,nren" = $ `balance_m2.B.ren` + `balance_m2.B.nren`

== Obtención del consumo de energía final por servicios

El consumo de energía final usada en servicios (solo servicios EPB) se localiza en el objeto:

`balance_m2.used_EPB_byuse`

donde cada clave indica el servicio y el valor asociado a la clave, el consumo de energía final de dicho servicio, expresado en $"kWh"\/m²$ .

Así, el consumo de energía final del servicio de calefacción se localizaría en:

`balance_m2.used_EPB_byuse.CAL`

*NOTA:* Debe tenerse en cuenta que únicamente se recogen los servicios para los que existe algún consumo.

== Obtención del consumo de energía primaria por servicios

El consumo de energía primaria, desagregada por servicios (solo servicios EPB), se localiza en el objeto:

`balance_m2.B_byuse`

donde cada clave indica el servicio y el valor asociado a la clave, el consumo de energía final de dicho servicio, expresado en $"kWh"\/m²$ , y en sus componentes renovable y no renovable.

Así, el consumo de energía primaria no renovable del servicio de calefacción se localizaría en:

`balance_m2.B_byuse.CAL.nren`

*NOTA:* Debe tenerse en cuenta que únicamente se recogen los servicios para los que existe algún consumo.

== Obtención de la energía eléctrica generada y autoconsumida

La energía eléctrica generada _in situ_ y autoconsumida (solo en servicios EPB) se puede obtener a partir del balance para el vector energético `ELECTRICIDAD`, en la clave de energía consumida en usos EPB:

`balance_cr.ELECTRICIDAD.used_EPB`

Dicha clave contiene los valores para cada paso de cálculo de la energía eléctrica usada en servicios EPB, de modo que el valor total anual se obtiene como suma de los valores mensuales.

== Obtención de las emisiones de CO2 y de las emisiones por servicio

Los datos relativos a emisiones totales se obtienen en las entradas:

$E_"CO2e" \["kg"_"CO2"\] $ = `balance.B.co2`

y las repercutidas por la superficie de referencia en:

$E_"CO2e" \["kg"_{"CO2e"}\/m²\] $ = `balance_m2.B.co2`

Al igual que en el caso del consumo, es posible obtener los valores desagregados por servicios EPB en los objetos:

`balance.B_byuse`

o, para valores repercutidos por la superficie útil:

`balance_m2.B_byuse`

== Obtención del porcentaje de la demanda con origen renovable, calculada para el perímetro próximo

Este dato se obtiene siempre que se invoque la aplicación usando la opción `--demanda_anual_acs DEM_ACS` o se disponga del metadato `CTE_ACS_DEMANDA_ANUAL` y se cumplan las limitaciones que actualmente tiene el programa para su obtención (si la producción de ACS se realiza mediante biomasa solamente puede tener contribución de otros vectores producidos _in situ_, y no se puede producir ACS mediante electricidad procedente de cogeneración).

El valor del porcentaje se obtiene multiplicando por 100 el dato dado como fracción:

`pct = 100 · misc.fraccion_renovable_demanda_acs_nrb`

== Obtención del fragmento XML para el Certificado energético

El programa `cteepbd` permite obtener el fragmento de _XML_ (@subsec:formatoxml) con la información relativa a los componentes de consumo y producción de energía, factores de paso y balance energético, que es necesaria para la definición del Certificado energético en formato _XML_.

Para ello basta indicar la salida _XML_:

#comando("cteepbd -c componentes.cteepbd -l PENINSULA --xml fragmentocert.xml")

En el caso de que se quiera obtener el fragmento XML de acuerdo a la versión 2.1 es necesario indicar la opción `--xml_version 2.1`:

#comando("cteepbd -c componentes.cteepbd -l PENINSULA --xml fragmentocert21.xml --xml_version 2.1")

// ----------------------------------------------------------------- ANEXO C
#pagebreak(weak: true)
= Historial de versiones <sec:anexocambios>

Este apéndice detalla los cambios realizados entre versiones.

== v.0.26.0-pre1 (diciembre 2026)

- Nuevos factores de paso según tabla 1 del Documento Reconocido de la Certificación energética de los edificios "Factores de conversión entre energía primaria, final y emisiones" publicado en noviembre de 2026 y con entrada en vigor en 21 de febrero de 2027 (`cte::CTE_LOCWF_2026` y `cte::CTE_USERWF`).

  Los factores del documento reconocido del RITE de 20/07/2014 se conservan en `cte::CTE_LOCWF_RITE2014` y `cte::CTE_USERWF_OLD`, y siguen siendo seleccionables en la CLI con `--fp_version RITE2014` (por defecto `--fp_version CEEE2026`).
- Nuevos indicadores en balances anuales en salida JSON: `used_nEPB_an`, `produced_used_EPus_an`, `produced_used_EPus_bygen_an`, `E_EPus_cr_an`, `we_onst`, `we_nrb`, `RER_onst` y `RER_nrb`.
- Muestra `RER_onst` y `RER_nrb` en salida de consola.
- Los factores del paso B de la energía exportada (recursos evitados a la red) ya no se derivan de los factores de la electricidad de la red sino que se definen explícitamente en la tabla de factores de paso. Ambas tablas reglamentarias (`cte::CTE_LOCWF_RITE2014` y `cte::CTE_LOCWF_2026`) los incluyen.
- La compensación de energía ambiente se realiza en base al total consumido, y no por servicios.
- Pondera los factores de paso de la energía exportada según la cuota de exportación de cada origen respecto al total exportado y no por la fracción de la producción de cada origen que se exporta.

== v.0.25.0 (junio 2026)

- Nueva opción `--xml_version` para indicar si se quiere que el XML generado en el archivo sea con el formato de la versión 2.1 o 3.0

== v.0.24.3 (mayo 2026)

- Corrección de panic para generar un error al no localizar algunos factores de paso

== v.0.24.2 (mayo 2026)

- Corrección de uso de factores de paso explícitamente indicados en el caso de vectores insitu (`ELECTRICIDAD`, `MEDIOAMBIENTE`) y no siempre ren 1.0, nren 0.0, co2 0.0

== v.0.24.0 (julio 2025)

- Posibilidad de leer el archivo de componentes usando la entrada estándar con `-c "-"`.
- Posibilidad de sacar resultados JSON por la salida estándar con opción `-J, --json_output`.
- Adaptación de la salida del fragmento XML a la versión v3.0 del Certificado de Eficiencia Energética del Edificio en Formato XML.
- Muestra en la versión, además del número, también el commit id y fecha con el que se ha compilado el programa.
- Compilación para arquitectura x86_64 (64-bit).

== v.0.23.0 (octubre 2020)

- Versión inicial.

== v.0.22.0 (septiembre 2020)

- Corrección del fragmento XML (`<CO2>` -> `<co2>`)

== 0.21.0 (junio 2020)

- El cálculo del porcentaje renovable de la demanda de ACS en el perímetro próximo ahora admite más casos, con las siguientes restricciones:
  - Si se produce ACS con biomasa, solo se puede combinar con otra producción in situ
  - No admite producción de ACS con electricidad cogenerada
- Se corrige el cálculo del porcentaje renovable de la demanda de ACS en el perímetro próximo, que en algunos casos se reportaba superior al 100%.

== 0.20.0 (junio 2020)

- El cálculo de la parte renovable de la demanda de ACS en perímetro próximo es ahora una operación infalible (siempre devuelve un resultado). En el caso de que el indicador no se pueda calcular, se añade en `balance.misc` una clave `error_acs` donde se dan los detalles, evitando la salida abrupta del programa.

== 0.19.0 (junio 2020)

- Posibilidad de excluir en el cálculo de la demanda renovable de ACS de los componentes marcados con `CTEEPBD_EXCLUYE_AUX_ACS` en el comentario. Esto permite excluir los consumos auxiliares eléctricos, que no contribuyen a la demanda.
- Posibilidad de indicar la demanda anual de ACS en los metadatos con `CTE_ACS_DEMANDA_ANUAL`

== 0.18.0 (junio 2020)

- Documentación de los códigos de salida de la aplicación (OK y errores)
- Detalla error al recibir demanda anual de ACS nula para el cálculo de la parte renovable de la demanda (emite error)

== 0.17.0 (mayo 2020)

- Corrección del reparto de la producción eléctrica por servicios en presencia de consumos No EPB
