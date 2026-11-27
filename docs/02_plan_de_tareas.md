# Plan de Tareas por Fases — Gas Laws Studio

Este plan sigue la metodología incremental de 7 fases. Ninguna fase avanzará a la siguiente sin verificar sus criterios de aceptación.

---

## Fase 1 — Análisis y planificación *(Completada)*
- [x] Auditar entorno local de desarrollo (macOS arm64, Homebrew, Git, espacio en disco, estado de SDKs).
- [x] Analizar requisitos funcionales, matemáticos y no funcionales (ISO/IEC 25010).
- [x] Justificar selección tecnológica (Flutter + Dart 3, sin React/React Native).
- [x] Definir Clean Architecture (`core`, `domain`, `data`, `presentation`) y estructura de carpetas.
- [x] Identificar módulos, entidades, contratos, dependencias mínimas y riesgos técnicos.
- [x] Inicializar repositorio Git en `gas_laws_app/` y entregar `docs/01_arquitectura.md` y `docs/02_plan_de_tareas.md`.

**Criterio de salida:** Documentos de arquitectura y plan de tareas versionados en Git, con riesgos y plan de pruebas definidos.

---

## Fase 2 — Diseño detallado y preparación del entorno *(Completada)*
- [x] Verificar compatibilidad e instalar toolchain estable para Android (Flutter 3.50.1, Dart 3.14.0, OpenJDK 17.0.21.1, Android Command-Line Tools 15859902) sin herramientas innecesarias de iOS.
- [x] Instalar componentes mínimos de Android SDK (`platform-tools` 37.0.3, `platforms;android-36`, `build-tools;36.0.0`), aceptar licencias y ejecutar diagnósticos (`flutter doctor -v`, `dart --version`, `java -version`).
- [x] Inicializar el proyecto Flutter limpio orientado a Android (`pubspec.yaml`, `analysis_options.yaml`, estructura Android/Gradle) y comprobar `flutter analyze` (0 issues) y `flutter test` (verde).
- [x] Diseñar formalmente en `docs/03_diseno_detallado.md`:
  - Diagramas UML completos (casos de uso, componentes/capas, clases por capa y diagrama de secuencia).
  - Responsabilidades detalladas de cada clase y separación estricta `Presentation / Domain / Data / Core`.
  - Especificación matemática y termodinámica (22 despejes + método numérico híbrido de Van der Waals + constantes CRC verificadas).
  - Mapa de navegación y sistema de diseño visual Material 3.
- [x] Definir contratos de entrada/salida y oráculos matemáticos verificados en `docs/04_contratos_y_casos_prueba.md`.

**Criterio de salida:** Proyecto Flutter inicializado, `flutter analyze` en verde y especificación de diseño lista para codificar Fase 3.

---

## Fase 3 — Desarrollo del núcleo matemático y dominio (TDD) *(Completada)*
- [x] Implementar capa `core/`:
  - `PhysicalConstants` ($R$ CODATA/SI, $273.15\text{ K}$, tolerancias).
  - `PhysicalUnits` y `UnitConverter` (Pa, kPa, atm, mmHg, bar; L, mL, m³; °C, K; mol; $a, b$).
  - `GasLawException` (jerarquía `sealed`).
  - `PhysicsValidator` (validación física estricta y control de incógnita única).
  - `HybridRootFinder` (aislamiento por derivada + Newton-Raphson salvaguardado con Bisección) y `NumberFormatter`.
- [x] Implementar capa `domain/`:
  - Entidades inmutables y contratos de repositorios.
  - Los 6 casos de uso (`Boyle`, `Charles`, `Gay-Lussac`, `Combinada`, `Gases Ideales`, `Van der Waals`) con generación dinámica de procedimiento paso a paso.
- [x] Implementar capa `data/`:
  - `LocalGasDataSource` y `GasRepositoryImpl` con biblioteca verificada de 12 gases reales (CRC Handbook).
  - `KeyValueStorage` (`AndroidKeyValueStorage` + puente nativo Kotlin `SharedPreferences` + `InMemoryKeyValueStorage`), `LocalHistoryDataSource` y `CalculationHistoryRepositoryImpl`.
- [x] Desarrollar y ejecutar suite completa de pruebas unitarias (`test/unit/`).

**Criterio de salida:** 100 % de pruebas unitarias pasando, cobertura total de despejes, conversiones, validaciones y casos límite de Van der Waals, y `flutter analyze` sin advertencias.

---

## Fase 4 — Desarrollo de la interfaz de usuario (UI/UX) *(Completada)*
- [x] Implementar identidad visual Material 3 (`app_theme.dart`) inspirada en ciencia y termodinámica.
- [x] Construir widgets reutilizables (`ResponsiveBody`, `FormulaBanner`, `QuantityInputField`, `CalculationActionBar`, `LawMenuCard`, `ResultProcedureCard`, `VanDerWaalsGasSelector`).
- [x] Implementar estados inmutables (`CalculationState`), controladores (`GasCalculatorController`, `VanDerWaalsController`, `HistoryController`), `InputParser`, inyección de dependencias (`di.dart`) y enrutador (`router.dart`).
- [x] Construir las 9 pantallas funcionales y adaptables: Bienvenida, Menú principal, 6 pantallas de cálculo e Historial local de cálculos.
- [x] Garantizar adaptabilidad, accesibilidad, botón *Limpiar*, validaciones visuales claras, navegación de regreso y 0 lógica matemática en vistas.

**Criterio de salida:** Interfaz completa conectada al dominio real, sin botones inactivos, sin lógica matemática en widgets, y `flutter analyze` limpio.

---

## Fase 5 — Integración y pruebas (QA) *(Completada)*
- [x] Desarrollar y ejecutar pruebas de integración (`test/integration/calculation_flow_integration_test.dart`) verificando el flujo extremo a extremo entre presentación, dominio y datos.
- [x] Desarrollar y ejecutar pruebas de interfaz (`test/widget/navigation_and_screens_test.dart` y `test/widget/gas_calculators_widget_test.dart`) cubriendo navegación a las 9 pantallas, 3 resoluciones (`360x640`, `412x915`, `800x1280`), formularios, errores, resultados y limpieza.
- [x] Generar y verificar visualmente 10 capturas reales de pantalla de todos los módulos en `docs/evidencias/` mediante `test/widget/capture_evidences_test.dart`.
- [x] Corregir defectos reales de adaptabilidad/tipografía detectados por QA (`RenderFlex` en `360x640`, respaldo Unicode matemático, alineación superior y etiquetas).

**Criterio de salida:** Todas las pruebas (unitarias, integración y widget) en verde, evidencia visual real capturada y cero advertencias del analizador.

---

## Fase 6 — Documentación técnica y kit de evaluación con usuarios *(Completada)*
- [x] Redactar `README.md` profesional (instalación, ejecución, arquitectura, dependencias, pruebas).
- [x] Preparar kit de evaluación para los 15 estudiantes universitarios:
  - Cuestionario digital estructurado (`docs/evaluacion_usuarios/cuestionario_evaluacion.md`).
  - Plantilla de captura de respuestas (`docs/evaluacion_usuarios/plantilla_resultados_15_estudiantes.csv`) sin datos inventados.
  - Script de análisis estadístico y generación de gráficas (`docs/evaluacion_usuarios/analizar_encuestas.py`) verificado sobre plantilla vacía y datos aislados temporales.
- [x] Elaborar, compilar y revisar visualmente página por página el documento técnico profesional en PDF (`docs/Documento_Tecnico_Gas_Laws.pdf`, 16 páginas) con los 8 apartados obligatorios, portada institucional (Universidad Veracruzana — Facultad de Ciencias Químicas, con marcadores explícitos para integrantes/docente/materia), capturas reales, resultados técnicos verificados, sección preparada para evaluación estudiantil y bibliografía en formato APA.

**Criterio de salida:** `README.md`, kit de evaluación y documento técnico PDF compilado y revisado visualmente.

---

## Fase 7 — Compilación y entrega final *(Completada)*
- [x] Compilar la aplicación móvil instalable (`flutter build apk --release`) generando `build/app/outputs/flutter-apk/app-release.apk` (copia en `releases/GasLawsStudio-v1.0.0-android-release.apk`, 48.9 MB universal `arm64-v8a`/`armeabi-v7a`/`x86_64`).
- [x] Verificar integridad estructural del APK con `apkanalyzer` y `apksigner verify` (`com.gaslaws.studio.gas_laws_app`, `minSdk 24`, `targetSdk 36`, cero permisos invasivos, firma válida, SHA-256 verificado) y ejecutar regresión final (`flutter analyze`: 0 hallazgos; `flutter test`: 72/72 aprobadas).
- [x] Revisar organización del repositorio Git (commits limpios por fase 1–7) y confirmar el inventario completo de los 8 entregables finales.

**Criterio de salida:** APK instalable generado, repositorio limpio, pruebas 100 % exitosas y todos los entregables verificados.
