# Documento de Arquitectura de Software — Gas Laws Studio

**Proyecto:** Aplicación móvil para resolución y simulación de leyes de los gases y ecuación de Van der Waals  
**Fase:** Fase 1 — Análisis y Planificación  
**Estándares de referencia:** Clean Architecture, SOLID, ISO/IEC 25010 (Calidad de producto), ISO/IEC/IEEE 29119 (Pruebas de software)

---

## 1. Análisis de requisitos

### 1.1 Requisitos funcionales (RF)
| ID | Módulo / Capacidad | Descripción resumida |
|----|--------------------|----------------------|
| RF-01 | Ley de Boyle | Resolver $P_1 V_1 = P_2 V_2$ despejando automáticamente la única variable desconocida ($P_1, V_1, P_2$ o $V_2$) con $T$ y $n$ constantes. |
| RF-02 | Ley de Charles | Resolver $V_1/T_1 = V_2/T_2$ despejando automáticamente la variable desconocida, trabajando internamente en Kelvin. |
| RF-03 | Ley de Gay-Lussac | Resolver $P_1/T_1 = P_2/T_2$ despejando automáticamente la variable desconocida, trabajando internamente en Kelvin. |
| RF-04 | Ley combinada | Resolver $(P_1 V_1)/T_1 = (P_2 V_2)/T_2$ despejando cualquiera de las 6 variables físicas. |
| RF-05 | Ley de gases ideales | Resolver $PV = nRT$ para $P, V, n$ o $T$, empleando la constante $R$ exacta y compatible con las unidades seleccionadas. |
| RF-06 | Ecuación de Van der Waals | Resolver $(P + a(n/V)^2)(V - nb) = nRT$ con biblioteca verificada de gases e ingreso manual de $a, b$; despeje directo para $P, T$ y resolución numérica salvaguardada para $V, n$, mostrando método, iteraciones y advertencias físicas. |
| RF-07 | Conversión de unidades | Conversión centralizada: Presión (`Pa`, `kPa`, `atm`, `mmHg`, `bar`), Volumen (`L`, `mL`, `m³`), Temperatura (`°C`, `K`), Sustancia (`mol`) y constantes $a, b$ de Van der Waals. |
| RF-08 | Procedimiento dinámico | Mostrar explicación breve, fórmula base, despeje simbólico, conversiones previas, sustitución numérica paso a paso y resultado final con unidades. |
| RF-09 | Validación física y matemática | Impedir temperaturas $\le 0\text{ K}$ ($-273.15\,^\circ\text{C}$), valores negativos o cero no válidos, divisiones entre cero, datos insuficientes/sobrantes, $V \le nb$ en Van der Waals y errores de convergencia numérica. |
| RF-10 | Experiencia de usuario e historial | Bienvenida, menú con 6 leyes, formularios adaptativos, selectores de unidades, limpieza rápida, historial local de cálculos y navegación fluida. |

### 1.2 Requisitos no funcionales (ISO/IEC 25010)
- **Adecuación funcional:** Precisión en doble precisión IEEE 754 (`double`, 64 bits), constantes CODATA/SI exactas, tolerancia numérica $\le 10^{-12}$ en métodos iterativos.
- **Confiabilidad:** Manejo centralizado de excepciones tipadas; cero fallos silenciosos ante entradas inválidas o regiones subcríticas ($T < T_c$).
- **Usabilidad:** Jerarquía visual clara, diseño científico Material 3, contraste accesible, retroalimentación inmediata en formularios.
- **Mantenibilidad y portabilidad:** Separación estricta en capas (`core`, `domain`, `data`, `presentation`), alta cohesión, bajo acoplamiento y pruebas automatizadas en los tres niveles.
- **Seguridad:** Validación exhaustiva de entradas, ausencia de secretos/credenciales, mínimo conjunto de dependencias auditables, almacenamiento estrictamente local y mínimo.

---

## 2. Tecnología seleccionada y justificación

**Tecnología elegida:** **Flutter (SDK estable) con Dart 3 (Sound Null Safety)** — descartando estrictamente React, React Native, Next.js y frameworks basados en React.

### Justificación técnica frente a Kotlin + Jetpack Compose
| Criterio | Flutter + Dart 3 (Seleccionado) | Kotlin + Jetpack Compose |
|----------|----------------------------------|--------------------------|
| **Portabilidad móvil** | Compila a código nativo ARM para **Android (APK/AAB)** e **iOS** desde una sola base de código. | Solo Android nativo (salvo Compose Multiplatform, aún con mayor complejidad de configuración). |
| **Clean Architecture y POO** | Dart 3 ofrece `abstract interface class`, `sealed class` para estados/errores exhaustivos, inmutabilidad y separación pura en capas independientes de `package:flutter`. | Excelente soporte OOP/FP, pero estrechamente ligado a ecosistema Gradle/Android SDK. |
| **Pruebas automatizadas** | `flutter test` ejecuta pruebas unitarias, de integración y de widgets/interfaz en modo headless sin requerir emulador para validar la UI ni el núcleo matemático. | Las pruebas instrumentadas de Compose requieren emulador o Robolectric con sobrecarga de configuración. |
| **UI científica y adaptativa** | Motor gráfico propio (Impeller/Skia) que garantiza renderizado consistente de fórmulas, tarjetas y animaciones discretas en cualquier pantalla. | Dependiente de versiones de Android/fabricante en ciertos comportamientos visuales. |
| **Compilación en el entorno actual (macOS arm64)** | Permite compilar un `.apk` instalable con Flutter + OpenJDK 17 + Android CLI SDK sin instalar Android Studio completo ni Xcode completo. | Requiere toolchain completo de Android/Gradle más pesado para pruebas de UI. |

---

## 3. Arquitectura propuesta (Clean Architecture)

La aplicación aplica **Clean Architecture** organizada en cuatro módulos/capas con **Regla de Dependencias estricta** hacia el interior:

```text
Presentation  ──►  Domain  ◄──  Data
      │              ▲            │
      └──────────────┴────────────┘
                     │
                    Core
```

- **Core (`lib/core/`):** Independiente de Flutter UI. Contiene constantes físicas (CODATA/SI), definiciones de unidades físicas, servicio centralizado de conversión, validadores de dominio físico, excepciones/errores tipados y algoritmos numéricos puros (solucionador híbrido Newton-Raphson + Bisección).
- **Domain (`lib/domain/`):** 100 % Dart puro (sin importar `package:flutter`). Contiene entidades inmutables (`PhysicalQuantity`, `GasSubstance`, `CalculationStep`, `CalculationResult`, `CalculationRecord`), contratos de repositorios (`GasRepository`, `CalculationHistoryRepository`) y casos de uso dedicados por cada ley física.
- **Data (`lib/data/`):** Implementa los contratos del dominio. Gestiona la biblioteca curada de gases reales (`LocalGasDataSource`, `GasRepositoryImpl`) y la persistencia local del historial (`LocalHistoryDataSource`, `CalculationHistoryRepositoryImpl`).
- **Presentation (`lib/presentation/`):** Única capa acoplada a Flutter y Material 3. Incluye tema visual científico, rutas, pantallas, componentes reutilizables (tarjetas de fórmula, campos con selector de unidad, visor paso a paso), controladores (`ChangeNotifier`) y estados inmutables (`sealed class CalculationState`).
- **Inyección de dependencias (`lib/app/di.dart`):** Contenedor explícito basado en composición por constructor (sin `Service Locator` oculto), lo que permite sustituir repositorios reales por implementaciones en memoria en las pruebas unitarias y de integración.

### Principios de ingeniería aplicados
- **SOLID:** Un caso de uso por ley (SRP); nuevas leyes o gases se agregan sin modificar el motor existente (OCP); implementaciones intercambiables de repositorios y resolvedores numéricos (LSP/DIP); interfaces acotadas por capacidad (ISP).
- **DRY y KISS:** Una única fuente de verdad para conversiones (`UnitConverter`) y validaciones (`PhysicsValidator`); sin patrones innecesarios ni dependencias infladas.
- **Composición sobre herencia:** Los casos de uso componen `UnitConverter`, `PhysicsValidator` y `RootFinder` en lugar de crear jerarquías profundas de herencia.

---

## 4. Estructura de carpetas propuesta

```text
gas_laws_app/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                      # MaterialApp, tema y enrutamiento
│   │   ├── di.dart                       # Composición e inyección de dependencias
│   │   └── router.dart                   # Rutas nombradas y navegación centralizada
│   ├── core/
│   │   ├── constants/
│   │   │   └── physical_constants.dart   # Constante R (SI y equivalentes), 273.15 K
│   │   ├── converters/
│   │   │   ├── physical_units.dart       # Enumeraciones de unidades (P, V, T, n, a, b)
│   │   │   └── unit_converter.dart       # Servicio centralizado de conversión a/desde SI
│   │   ├── errors/
│   │   │   └── gas_law_exception.dart    # Jerarquía sealed de excepciones de dominio
│   │   ├── math/
│   │   │   ├── number_formatter.dart     # Formato científico/decimal limpio sin ruido FP
│   │   │   └── root_finder.dart          # Híbrido Newton-Raphson + Bisección con trazabilidad
│   │   └── validators/
│   │       └── physics_validator.dart    # Validaciones físicas (T > 0 K, V > nb, != 0, etc.)
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── calculation_record.dart   # Registro para historial local
│   │   │   ├── calculation_result.dart   # Resultado, unidad, pasos y advertencias físicas
│   │   │   ├── calculation_step.dart     # Paso dinámico (título, fórmula, detalle)
│   │   │   ├── gas_law_type.dart         # Catálogo de las 6 leyes y metadatos
│   │   │   ├── gas_substance.dart        # Entidad de gas real (fórmula, a, b, fuente)
│   │   │   └── physical_quantity.dart    # Par inmutable valor + unidad
│   │   ├── repositories/
│   │   │   ├── calculation_history_repository.dart
│   │   │   └── gas_repository.dart
│   │   └── usecases/
│   │       ├── calculate_boyle_usecase.dart
│   │       ├── calculate_charles_usecase.dart
│   │       ├── calculate_gay_lussac_usecase.dart
│   │       ├── calculate_combined_gas_usecase.dart
│   │       ├── calculate_ideal_gas_usecase.dart
│   │       ├── calculate_van_der_waals_usecase.dart
│   │       ├── get_gas_library_usecase.dart
│   │       └── manage_history_usecase.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   ├── local_gas_datasource.dart       # Biblioteca verificada de gases (CRC/Atkins)
│   │   │   └── local_history_datasource.dart   # Almacenamiento JSON local (SharedPreferences)
│   │   ├── models/
│   │   │   ├── calculation_record_model.dart
│   │   │   └── gas_substance_model.dart
│   │   └── repositories/
│   │       ├── calculation_history_repository_impl.dart
│   │       └── gas_repository_impl.dart
│   └── presentation/
│       ├── controllers/
│       │   ├── gas_calculator_controller.dart
│       │   ├── history_controller.dart
│       │   └── van_der_waals_controller.dart
│       ├── screens/
│       │   ├── welcome_screen.dart
│       │   ├── home_menu_screen.dart
│       │   ├── boyle_screen.dart
│       │   ├── charles_screen.dart
│       │   ├── gay_lussac_screen.dart
│       │   ├── combined_gas_screen.dart
│       │   ├── ideal_gas_screen.dart
│       │   ├── van_der_waals_screen.dart
│       │   └── history_screen.dart
│       ├── states/
│       │   └── calculation_state.dart    # sealed: Initial, Loading, Success, ValidationError
│       ├── theme/
│       │   └── app_theme.dart            # Identidad visual termodinámica (Material 3)
│       └── widgets/
│           ├── formula_banner.dart
│           ├── law_menu_card.dart
│           ├── quantity_input_field.dart
│           ├── result_procedure_card.dart
│           └── van_der_waals_gas_selector.dart
├── test/
│   ├── unit/                             # Fórmulas, despejes, conversiones, validaciones, VdW
│   ├── integration/                      # Flujo completo Presentación -> Dominio -> Datos
│   └── widget/                           # Navegación, formularios, validaciones, resultados
├── docs/                                 # Arquitectura, diseño, evaluación 15 estudiantes, PDF
├── assets/                               # Recursos gráficos/íconos científicos
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## 5. Módulos y responsabilidades principales

### 5.1 Módulos de cálculo
1. **Ley de Boyle** ($P_1 V_1 = P_2 V_2$): Proceso isotérmico ($T, n$ constantes). Despeje automático de $P_1, V_1, P_2$ o $V_2$.
2. **Ley de Charles** ($V_1/T_1 = V_2/T_2$): Proceso isobárico ($P, n$ constantes). Conversión automática $^\circ\text{C} \to \text{K}$.
3. **Ley de Gay-Lussac** ($P_1/T_1 = P_2/T_2$): Proceso isocórico ($V, n$ constantes). Conversión automática $^\circ\text{C} \to \text{K}$.
4. **Ley Combinada** ($(P_1 V_1)/T_1 = (P_2 V_2)/T_2$): Relación simultánea de $P, V, T$ ($n$ constante) con 6 despejes.
5. **Ley de los Gases Ideales** ($PV = nRT$): Resolución de $P, V, n, T$ con constante $R$ coherente con las unidades seleccionadas.
6. **Ecuación de Van der Waals** ($(P + a(n/V)^2)(V - nb) = nRT$): Gas real con biblioteca de gases e ingreso manual de $a, b$. Despeje directo para $P, T$; solución numérica híbrida (aislamiento de raíces por derivada + Newton-Raphson salvaguardado con Bisección) para las cúbicas en $V > nb$ y $0 < n < V/b$, detectando regiones subcríticas ($T < T_c$) y reportando advertencias termodinámicas explícitas.

### 5.2 Responsabilidad de las clases principales
| Clase | Capa | Responsabilidad única |
|-------|------|-----------------------|
| `PhysicalConstants` | Core | Define constantes físicas exactas ($R$ en SI y equivalentes, $273.15\text{ K}$, tolerancias numéricas). |
| `UnitConverter` | Core | Convierte presiones, volúmenes, temperaturas, moles y constantes $a, b$ hacia y desde el sistema canónico SI (`Pa`, `m³`, `K`, `mol`). |
| `PhysicsValidator` | Core | Valida dominio físico (estrictamente positivo, $T > 0\text{ K}$, $V > nb$, exactamente una incógnita, finitud numérica). |
| `HybridRootFinder` | Core | Resuelve ecuaciones no lineales en intervalos acotados combinando Newton-Raphson y Bisección, guardando el registro real de iteraciones y residuales. |
| `GasLawException` | Core | Modela errores tipados (`InvalidInputError`, `AbsoluteZeroError`, `ExcludedVolumeError`, `NumericalConvergenceError`, `UnknownSelectionError`). |
| `Calculate*UseCase` (6 clases) | Domain | Encapsula la lógica física/matemática de cada ley y construye el `CalculationResult` con pasos dinámicos y advertencias. |
| `GasRepository` / `GasRepositoryImpl` | Domain / Data | Provee la biblioteca curada de gases reales con constantes $a, b$ referenciadas. |
| `CalculationHistoryRepository` / `Impl` | Domain / Data | Persiste y consulta el historial local de cálculos recientes. |
| `GasCalculatorController` | Presentation | Orquesta la interacción entre formularios, validaciones visuales, casos de uso y estado reactivo (`CalculationState`). |
| `VanDerWaalsController` | Presentation | Extiende la coordinación de estado para la selección de gases de biblioteca o modo manual de constantes $a, b$. |

---

## 6. Dependencias necesarias (mínimas y justificadas)

| Paquete | Tipo | Versión verificada | Justificación técnica |
|---------|------|--------------------|-----------------------|
| `flutter` | Runtime (SDK) | `3.50.1` (Dart `3.14.0`) | Framework móvil multiplataforma con compilación nativa Android (APK). |
| `material_ui` | Runtime | `^1.1.0` | Biblioteca oficial de componentes Material 3 en Flutter 3.50+. |
| `flutter_test` | Dev (SDK) | `3.50.1` | Suite oficial para pruebas unitarias, de integración y de widgets. |
| `flutter_lints` | Dev | `^6.0.0` | Reglas oficiales de análisis estático y estilo de Dart/Flutter. |

> **Decisión técnica verificada en Fase 2 (cero dependencias innecesarias):** Al evaluar `shared_preferences: 2.5.6` con `flutter pub add --dry-run`, se comprobó que introduce 29 dependencias transitivas (incluyendo `jni`, `objective_c`, `hooks` y `code_assets` que demandan compilación nativa/NDK). Además, `cupertino_icons` es innecesario para una entrega enfocada en Android Material 3. Por ello, ambos fueron descartados y el historial local se implementará sobre una abstracción `KeyValueStorage` respaldada en Android por `SharedPreferences` nativo (`MODE_PRIVATE`) vía `MethodChannel` (y `InMemoryKeyValueStorage` en pruebas), manteniendo **cero paquetes externos innecesarios**.

---

## 7. Plan de pruebas (ISO/IEC/IEEE 29119)

1. **Pruebas unitarias (`test/unit/`):**
   - Conversiones de unidades (ida y vuelta, precisión exacta en `Pa/kPa/atm/mmHg/bar`, `L/mL/m³`, `°C/K`, constantes $a, b$).
   - Validaciones físicas (cero absoluto, valores negativos, cero en denominador, múltiples incógnitas, sin incógnita, $V \le nb$, entradas no numéricas o `NaN/Infinity`).
   - Cada uno de los 6 casos de uso comprobando **todos los despejes posibles** (22 despejes en total), casos límite y concordancia dimensional.
   - Algoritmo numérico de Van der Waals: convergencia en gas ideal límite ($a=0, b=0$), gases reales a condiciones estándar y altas presiones, región subcrítica ($T < T_c$) con múltiples raíces, y detección de no convergencia/estado inválido.
2. **Pruebas de integración (`test/integration/`):**
   - Flujo completo desde controladores de presentación $\to$ casos de uso de dominio $\to$ conversores/validadores $\to$ repositorios de gases e historial.
   - Verificación de persistencia y lectura de historial, cambio de unidades en caliente y selección de gas de biblioteca frente a constantes manuales.
3. **Pruebas de interfaz (`test/widget/`):**
   - Navegación completa: Bienvenida $\to$ Menú principal $\to$ cada una de las 6 leyes $\to$ Historial $\to$ Regreso al menú.
   - Llenado de formularios, cambio de selectores de unidad, ejecución de botón *Calcular*, verificación de mensajes de error ante datos inválidos, visualización de procedimiento dinámico y botón *Limpiar*.
4. **Evaluación con usuarios (15 estudiantes universitarios):**
   - Se entregará un cuestionario digital estructurado (escala Likert 1–5 + preguntas abiertas) y una plantilla de registro (`.csv` / `.md`) acompañada de un script reproducible en Python para generar tablas, gráficas y análisis de aceptación **únicamente con datos reales recopilados por el equipo** (sin datos ficticios).

---

## 8. Registro de riesgos técnicos y mitigaciones

| ID | Riesgo identificado | Impacto | Mitigación propuesta |
|----|---------------------|---------|----------------------|
| R-01 | **SDKs no instalados en el entorno local:** La inspección inicial de este Mac (macOS arm64, 105 GB libres, Homebrew 7.0.9) confirmó que actualmente no están instalados Flutter SDK, OpenJDK ni Android SDK. | Alto (bloquea pruebas ejecutables y compilación APK) | Instalar Flutter SDK, OpenJDK 17 y Android Command-Line Tools vía Homebrew antes de iniciar Fase 3, verificando `flutter doctor`. |
| R-02 | **Múltiples raíces reales en Van der Waals ($T < T_c$):** Por debajo de la temperatura crítica la cúbica en $V$ posee hasta 3 raíces en $(nb, \infty)$; un Newton-Raphson simple puede divergir o devolver la fase líquida o la raíz inestable. | Alto (error termodinámico) | Implementar aislamiento analítico de intervalos mediante los ceros de la derivada $f'(V) = 0$ + Newton-Raphson salvaguardado con Bisección, reportando la raíz gaseosa principal, las raíces adicionales y una advertencia termodinámica clara. |
| R-03 | **Inconsistencia de unidades en tablas de literatura de $a$ y $b$:** Algunas tablas usan $\text{bar}\cdot\text{L}^2/\text{mol}^2$ y otras $\text{atm}\cdot\text{L}^2/\text{mol}^2$ ($\approx 1.3\,\%$ de diferencia). | Medio | Verificar todas las constantes contra fuente primaria (CRC Handbook / Atkins), etiquetar explícitamente su unidad y convertir exactamente a SI antes de calcular. |
| R-04 | **Ruido de punto flotante (IEEE 754):** Resultados como `298.15000000000003` deterioran la legibilidad pedagógica. | Bajo | Centralizar el formateo en `NumberFormatter` (notación decimal limpia o científica automática para magnitudes extremas) manteniendo precisión completa internamente. |
| R-05 | **Datos institucionales faltantes para portada del PDF:** No se deben inventar institución, materia, integrantes, docente ni fecha. | Bajo | Dejar marcadores explícitos o solicitar al usuario los datos reales antes de la Fase 6 para emitir el PDF final listo para entrega. |
