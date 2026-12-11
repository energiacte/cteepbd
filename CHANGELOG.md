# Cambios

Los principales cambios del proyecto se reflejan en este archivo.

El formato se basa en el descrito en [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), y refleja los cambios clasificados en:

- `Novedades`: para nueva funcionalidad.
- `Cambios`: para modificaciones de funcionalidad existente.
- `Obsoleto`: para funcionalidad anteriormente estable que será eliminada en versiones futuras.
- `Eliminaciones`: para funcionalidades obsoletas que han sido eliminadas en esta versión.
- `Correcciones`: para correcciones de errores.
- `Seguridad`: para invitar a la actualización en el caso de vulnerabilidades.

Este proyecto sigue, además, el [Versionado semántico](https://semver.org/spec/v2.0.0.html).

## Unreleased

### Novedades

- Nuevos factores de paso por defecto según la tabla 1 del Documento Reconocido de la Certificación energética de los edificios "Factores de conversión entre energía primaria, final y emisiones" publicado en noviembre de 2026 y con entrada en vigor en 21 de febrero de 2027 (`cte::CTE_LOCWF_2026` y `cte::CTE_USERWF`).

  Los factores del documento reconocido del RITE de 20/07/2014 se conservan en `cte::CTE_LOCWF_RITE2014` y  `cte::CTE_USERWF_OLD`, y siguen siendo seleccionables en la CLI con `--fp_version RITE2014` (por defecto `--fp_version CEEE2026`).
- Los factores de exportación de la electricidad cogenerada (`--cogen` / `--cogennepb`, y los metadatos `CTE_COGEN` / `CTE_COGENNEPB`) pasan a ser los de un sistema alimentado con gas natural según la tabla de noviembre de 2026 (ren 0, nren 1.10, CO2e 0.22) en lugar de los genéricos del RITE 2014 (ren 0, nren 2.5, CO2e 0.3). Los recursos usados (paso A) serán los del suministro del vector que alimenta el cogenerador.
- Calcula la fracción renovable de los perímetros onsite y próximo (RER_onst y RER_nrb) y los
  muestra en la salida de texto plano. La electricidad entregada por generación in situ y de
  cogeneración se considera onsite, y los recursos renovables de la electricidad exportada se
  descuentan del perímetro próximo según el factor de exportación k_exp.
- Nuevos indicadores en balances anuales en salida JSON :`used_nEPB_an`, `produced_used_EPus_an`, `produced_used_EPus_bygen_an`, `E_EPus_cr_an`, `we_onst`, `we_nrb`, `RER_onst` y `RER_nrb`.
- Muestra `RER_onst` y `RER_nrb` en salida de consola.

### Cambios

- Los factores del paso B de la energía exportada (recursos evitados a la red) ya no se derivan de
  los factores de la electricidad de la red sino que se definen explícitamente en la tabla de factores
  de paso. Ambas tablas reglamentarias (`cte::CTE_LOCWF_RITE2014` y `cte::CTE_LOCWF_2026`) los
  incluyen.
  
  Si se usa un archivo de factores propio con exportación y faltan estos factores, el cálculo falla con
  `Factor de paso no encontrado` al ponderar la exportación.

### Correcciones

- La compensación de energía ambiente se realiza en base al total consumido, y no por servicios.
- Pondera los factores de paso de la energía exportada según la cuota de exportación de cada origen
  respecto al total exportado (EN ISO 52000-1, 9.6.6.2.4, eq. 8) y no por la fracción
  de la producción de cada origen que se exporta.

## [0.25.0] - 2026-06-19

### Novedades

- Nueva opción --xml_version para indicar si se quiere que el XML generado en el archivo sea con el formato de la versión 2.1 o 3.0

## [0.24.3] - 2026-05-29

### Correcciones

- Genera error y no panic al no localizar algunos factores de paso

## [0.24.2] - 2026-05-07

### Correcciones

- Usa factores de paso explícitamente indicados en el caso de vectores insitu (ELECTRICIDAD, MEDIOAMBIENTE) y no siempre ren 1.0, nren 0.0, co2 0.0

## [0.24.1] - 2025-05-12

### Novedades

- Introduce dependencia de cargo-dist para mejorar distribución en el futuro

## [0.24.0] - 2025-07-09

### Novedades 3c37cb1acad49d2994a1ca84c8acaa6906672208

- Posibilidad de leer el archivo de componentes usando la entrada estándar con \texttt{-c '-'}.
- Posibilidad de sacar resultados JSON por la salida estándar con opción \texttt{-J, -{}-json\_output}.
- Adaptación de la salida del fragmento XML a la versión v3.0 del Certificado de Eficiencia Energética del Edificio en Formato XML.
- Muestra en la versión, además del número, también el commit id y fecha con el que se ha compilado el programa.
- Compilación para arquitectura x86_64 (64-bit).

## [0.23.0] - 2020-10-23

### Novedades

- Posibilidad de excluir en el cálculo de la demanda renovable de ACS de
  los componentes marcados con `CTEEPBD_EXCLUYE_SCOP_ACS` en el comentario.
  Esto permite excluir los consumos de energía ambiente en casos de Bombas de calor con SCOP < 2.5
- Posibilidad de calcular la fracción renovable de la demanda de ACS con cualquier combinación con equipos de biomasa.
  Si se usan distintos tipos de biomasa sólida o se combinan con vectores distintos a la energía ambiente o de redes de distrito, es necesario indicar en los metadatos
  el porcentaje de la demanda de ACS que se cubre con `BIOMASA` (clave `CTE_DEMANDA_ACS_PCT_BIOMASA`) y/o con `BIOMASADENSIFICADA` (clave `CTE_DEMANDA_ACS_PCT_BIOMASA`).
  Así, ahora únicamente no se podría calcular la fracción renovable de la demanda de ACS de aquellos casos con consumo de electricidad cogenerada.

### Correcciones

- Corrección del cálculo de la fracción de ACS con vectores de red de distrito `RED1` y `RED2` y cálculo más preciso para los vectores `BIOMASA` y `BIOMASADENSIFICADA`.

## [0.22.0] - 2020-09-17

### Correcciones

- Corrección del fragmento XML (\<CO2> --> \<co2>)

## [0.21.0] - 2020-06-30

### Cambios

- El cálculo del porcentaje renovable de la demanda de ACS en el perímetro próximo ahora admite más casos, con las siguientes restricciones:
  - Si se produce ACS con biomasa, solo se puede combinar con otra producción in situ
  - No admite producción de ACS con electricidad cogenerada

### Correcciones

- Se corrige el cálculo del porcentaje renovable de la demanda de ACS en el perímetro próximo, que en algunos casos se reportaba superior al 100%.

## [0.20.0] - 2020-06-13

### Cambios

- El cálculo de la parte renovable de la demanda de ACS en perímetro próximo es ahora una
  operación infalible (siempre devuelve un resultado). En el caso de que el indicador no se pueda calcular, se añade en `balance.misc` una clave `error_acs` donde se dan los detalles, evitando la salida abrupta del programa.

## [0.19.0] - 2020-06-12

### Novedades

- Posibilidad de excluir en el cálculo de la demanda renovable de ACS de
  los componentes marcados con `CTEEPBD_EXCLUYE_AUX_ACS` en el comentario.
  Esto permite excluir los consumos auxiliares eléctricos, que no
  contribuyen a la demanda.
- Posiblidad de indicar la demanda anual de ACS en los metadatos con `CTE_ACS_DEMANDA_ANUAL`

## [0.18.0] - 2020-06-03

### Novedades

- Documentación de los códigos de salida de la aplicación (OK y errores)

### Correcciones

- Detalla error al recibir demanda anual de ACS nula para el cálculo de la parte renovable de la demanda (emite error)

## [0.17.0] - 2020-05-13

### Correcciones

- Corrección del reparto de la producción eléctrica por servicios en presencia de consumos No EPB

## [0.16.0] - 2020-05-06

### Novedades

- Cálculo del indicador de cobertura renovable de la demanda de ACS (HE4).
  El indicador se obtiene cuando se indica la opción --demanda_anual_acs DEMANDA_TOTAL_kWh y se cumplen las restricciones para su cálculo:
  - un solo vector no in situ consumido para producir ACS
  - no se permite el uso de electricidad cogenerada
- Posibilidad de introducir factores de paso de exportación de electricidad cogenerada a usos no EPB

### Obsoleto

- Se oculta en la ayuda la opción de cálculo del balance para el perímetro próximo y para el servicio de ACS
  Esta opción sigue, de todos modos, disponible.

### Correcciones

- Al calcular la asignación por servicios se reparte también la electricidad cogenerada, además de la producida in situ

## Versión 0.15.0 (2020-03-04)

### Correcciones

- Corrección de referencias a fracción renovable de ACS, puesto que el DB-HE final se establece la exigencia en relación a la demanda y no a la fracción renovable del consumo de energía primaria.

## [0.14.0] - 2019-10-07

### Cambios

- Reducción del tamaño de los ejecutables
- Mejoras en la documentación

## [0.13.2] - 2019-07-31

### Novedades

- Cálculo simultáneo de energía primaria y emisiones (se elimina modo de cálculo), incluyendo valores desagregados
- Infraestructura para generación de bindings Wasm.

### Cambios

- Acotar el uso de metadatos en archivos de componentes (CTE_LOCALIZACION, CTE_KEXP, CTE_AREAREF, CTE_COGEN, CTE_COGENNEPB, CTE_RED1, CTE_RED2, CTE_FUENTE) y factores de paso (CTE_FUENTE, CTE_LOCALIZACION)

## [0.12.0] - 2019-07-22

### Cambios

- Mejoras en la notificación de errores en datos de entrada
- Ejemplo actualizado

## [0.11.0] - 2019-07-03

### Novedades

- Cálculo de emisiones con --modo CO2
- Cálculo de valores (energía final e indicadores) desagregados por servicios
- Incorporación del servicio BAC para automatización y control del edificio

### Cambios

- Mejora y actualización del manual. Aclaración sobre el uso para comprobación reglamentaria
- Comprobación de la producción de electricidad con uso NDEF (no se permiten usos específicos)
- Mejoras en la estructura de la salida JSON (mejora consistencia y añade nuevos campos)
- Cambio de la salida XML para el CTE DB-HE: uso de tot y nren en lugar de ren y nren
- Optimización del tamaño de los ejecutables

### Eliminaciones

- Eliminación del vector FUELOIL (era, en la práctica, igual a GASOLEO)
- Renombrado de tipos y subtipos: input -> SUMINISTRO, to_nEPB -> A_NEPB, to_grid -> A_RED
