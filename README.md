# Sistema de Inteligencia de Negocios y Big Data – PETYLAB

## Descripción del proyecto

Proyecto académico orientado al análisis de la demanda de servicios veterinarios y la disponibilidad de atención de la Clínica Veterinaria PETYLAB,
mediante la implementación y comparación de soluciones de Business Intelligence (BI) y Big Data.

El proyecto busca proporcionar información que facilite la toma de decisiones mediante indicadores de negocio,
visualizaciones interactivas y experimentaciones de rendimiento, escalabilidad, recuperación y consistencia de datos.

## Soluciones implementadas

### Business Intelligence (BI)

- Modelo dimensional compuesto por cinco dimensiones y dos tablas de hechos.
- Procesos ETL mediante SQL Server y automatización con SQL Server Agent.
- Validaciones de calidad e integridad de datos.
- Dashboard interactivo en Microsoft Power BI.

### Big Data

- Ingesta, análisis exploratorio, limpieza y transformación mediante Apache Spark.
- Validación de calidad y almacenamiento mediante Delta Lake.
- Generación de indicadores y dashboards en Databricks.
- Uso de Genie Code y Genie Agents como herramientas de apoyo al análisis de información.

## Experimentaciones

Se desarrollaron cinco experimentaciones individuales para evaluar el comportamiento de ambas soluciones bajo diferentes escenarios.

| ID | Experimentación | Responsable |
|---|---|---|
| OP-01 | Análisis de demanda de citas por periodo y servicio veterinario. | Fabrizzio Villanueva |
| OP-02 | Recuperación de datos ante eliminaciones accidentales. | Ángel Lozada |
| OP-03 | Análisis de demanda con volúmenes ampliados. | Leander Custodio |
| OP-04 | Evaluación del rendimiento del filtrado de citas por especie. | Diego Mauricio |
| OP-05 | Consistencia de indicadores y rendimiento de estrategias de agregación. | Diego Goicochea |

## Tecnologías utilizadas

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL Server Integration Services (SSIS)
- SQL Server Agent
- Microsoft Power BI
- Databricks
- Apache Spark / PySpark
- Delta Lake
- Python
- Git y GitHub

## Estructura del repositorio

| Directorio | Contenido |
|---|---|
| [Documentación] | Documentación del proyecto y replicación de los experimentos. |
| [Evidencias] | Capturas de apoyo en la documentción. |
| [Solución-BI] | Materiales utilizados para la solución BI (scripts, datasets, dashboard) |
| [Solución-BigData] | Materiales utilizados para la solución Big Data (notebooks, datasets, dashboard) |

## Integrantes – Grupo 5
- Custodio Collas, Leander Josué.
- Goicochea Sevillano, Diego Alexander.
- Lozada Ruiz, Ángel Víctor.
- Mauricio Calzado, Diego Said.
- Villanueva Livia, Fabrizzio Gael.

## Consideraciones

Proyecto desarrollado con fines académicos. Los conjuntos de datos ampliados son sintéticos y la capacidad de atención se encuentra parcialmente simulada.
