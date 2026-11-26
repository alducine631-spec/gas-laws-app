# Gas Laws Studio

Aplicación móvil Android desarrollada bajo principios profesionales de Ingeniería de Software (**Clean Architecture**, **SOLID**, **ISO/IEC 25010** e **ISO/IEC/IEEE 29119**) para resolver y simular problemas de las **leyes de los gases ideales** y la **ecuación de estado de Van der Waals** para gases reales.

> **Institución:** Universidad Veracruzana — Facultad de Ciencias Químicas  
> **Tecnología móvil:** Flutter `3.50.1` + Dart `3.14.0` (Android nativo, sin React / React Native)

---

## 1. Módulos termodinámicos implementados

| # | Módulo | Ecuación | Variables despejadas | Método de solución |
|---|--------|----------|----------------------|--------------------|
| 1 | **Ley de Boyle** | $P_1 \cdot V_1 = P_2 \cdot V_2$ | $P_1, V_1, P_2, V_2$ | Despeje algebraico automático |
| 2 | **Ley de Charles** | $V_1 / T_1 = V_2 / T_2$ | $V_1, T_1, V_2, T_2$ | Despeje automático con conversión obligatoria a Kelvin |
| 3 | **Ley de Gay-Lussac** | $P_1 / T_1 = P_2 / T_2$ | $P_1, T_1, P_2, T_2$ | Despeje automático con conversión obligatoria a Kelvin |
| 4 | **Ley Combinada** | $(P_1 \cdot V_1)/T_1 = (P_2 \cdot V_2)/T_2$ | $P_1, V_1, T_1, P_2, V_2, T_2$ | Despeje automático en unidades SI compatibles |
| 5 | **Ley de los Gases Ideales** | $P \cdot V = n \cdot R \cdot T$ | $P, V, n, T$ | Despeje con constante $R$ compatible en vivo |
| 6 | **Ecuación de Van der Waals** | $(P + a(n/V)^2)(V - nb) = nRT$ | $P, T$ (directo); $V, n$ (numérico) | Despeje directo + cúbica adimensional con **Newton-Raphson salvaguardado por Bisección**, biblioteca verificada de 12 gases (*CRC Handbook*) y modo manual |

### Capacidades clave
- **Conversión centralizada de unidades (`UnitConverter`):**
  - Presión: `Pa`, `kPa`, `atm`, `mmHg`, `bar`
  - Volumen: `L`, `mL`, `m³`
  - Temperatura: `°C`, `K` (conversión automática $T[\text{K}] = T[^\circ\text{C}] + 273.15$ antes de operar)
  - Cantidad de sustancia: `mol`
  - Constantes de Van der Waals: $a$ (`bar·L²/mol²`, `atm·L²/mol²`, `Pa·m⁶/mol²`) y $b$ (`L/mol`, `m³/mol`)
- **Validación física estricta (`PhysicsValidator`):** bloquea temperaturas $\le 0\text{ K}$ ($-273.15\,^\circ\text{C}$), valores negativos o nulos no válidos, divisiones entre cero, incógnitas múltiples o ausentes, violaciones de volumen excluido ($V \le nb$) y presiones inestables no positivas.
- **Procedimiento dinámico paso a paso:** cada cálculo muestra normalización de unidades, ecuación, despeje simbólico, sustitución numérica, iteraciones y residuo relativo (en Van der Waals) y advertencias en región subcrítica ($T < T_c$).
- **Historial local persistente:** almacenamiento nativo Android (`SharedPreferences` en `MODE_PRIVATE`) sin dependencias de terceros.

---

## 2. Arquitectura y estructura del proyecto

El sistema sigue **Clean Architecture** con separación estricta verificada (`core` y `domain` poseen **0 importaciones** de Flutter/UI; `presentation/screens` y `presentation/widgets` poseen **0 lógica matemática**):

```text
gas_laws_app/
├── lib/
│   ├── main.dart                     # Punto de entrada
│   ├── app/                          # app.dart, di.dart (composición), router.dart
│   ├── core/                         # Dart puro: constants/, converters/, errors/, math/, validators/
│   ├── domain/                       # Dart puro: entities/, repositories/, usecases/ (6 leyes independientes)
│   ├── data/                         # datasources/ (12 gases CRC + KeyValueStorage), models/, repositories/
│   └── presentation/                 # controllers/, screens/ (9 pantallas), states/, theme/, widgets/
├── android/                          # Proyecto nativo Android (Kotlin + puente SharedPreferences)
├── test/
│   ├── unit/                         # 11 suites (59 pruebas unitarias)
│   ├── integration/                  # Flujo completo Presentación -> Dominio -> Datos (3 pruebas)
│   └── widget/                       # Navegación, 3 resoluciones, formularios y evidencias (9 pruebas + humo)
├── docs/
│   ├── 01_arquitectura.md            # Documento de arquitectura y riesgos
│   ├── 02_plan_de_tareas.md          # Plan incremental de 7 fases
│   ├── 03_diseno_detallado.md        # Diagramas UML y responsabilidades SRP
│   ├── 04_contratos_y_casos_prueba.md# Contratos DTO y oráculos verificados
│   ├── evidencias/                   # 10 capturas reales de la aplicación
│   ├── evaluacion_usuarios/          # Cuestionario, plantilla CSV y script de análisis (15 estudiantes)
│   ├── generar_documento_tecnico.py  # Script reproducible para regenerar el PDF técnico
│   └── Documento_Tecnico_Gas_Laws.pdf# Documento técnico completo con los 8 apartados
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## 3. Dependencias documentadas

El proyecto mantiene un conjunto mínimo y auditado de dependencias (sin paquetes externos innecesarios):

| Paquete | Tipo | Versión | Propósito |
|---------|------|---------|-----------|
| `flutter` | Runtime (SDK) | `3.50.1` (Dart `3.14.0`) | Framework móvil Android y motor gráfico. |
| `material_ui` | Runtime | `^1.1.0` | Biblioteca oficial Material 3 de Flutter 3.50+. |
| `flutter_test` | Dev (SDK) | `3.50.1` | Pruebas unitarias, de integración y de widgets. |
| `flutter_lints` | Dev | `^6.0.0` | Reglas oficiales de análisis estático. |

---

## 4. Requisitos e instalación

### Requisitos del entorno (Android)
- **Flutter SDK:** `3.50.1` (estable) con **Dart `3.14.0`**
- **Java:** **OpenJDK 17** (`17.0.x`)
- **Android SDK:** `platform-tools`, `platforms;android-36`, `build-tools;36.0.0`

### Configuración e instalación
```bash
# 1. Clonar o ubicarse en el directorio del proyecto
cd gas_laws_app

# 2. Verificar el entorno Android
flutter doctor -v

# 3. Instalar dependencias declaradas
flutter pub get

# 4. Ejecutar análisis estático estricto (debe reportar 0 hallazgos)
flutter analyze
```

---

## 5. Ejecución de pruebas y compilación Android (APK)

### Ejecutar todas las pruebas automatizadas (72 pruebas)
```bash
flutter test
```

### Ejecutar por nivel de prueba (ISO/IEC/IEEE 29119)
```bash
# Pruebas unitarias (59 pruebas: conversiones, validaciones, 6 leyes, Van der Waals, datos)
flutter test test/unit

# Pruebas de integración (flujo completo Presentación -> Dominio -> Datos)
flutter test test/integration

# Pruebas de interfaz y adaptabilidad (9 pantallas en 360x640, 412x915 y 800x1280)
flutter test test/widget
```

### Regenerar capturas reales de pantalla
```bash
flutter test test/widget/capture_evidences_test.dart --dart-define=CAPTURE_EVIDENCES=true
```

### Ejecutar en dispositivo/emulador Android y compilar APK instalable
```bash
# Ejecutar en modo depuración sobre un dispositivo Android conectado
flutter run

# Compilar APK instalable en modo release
flutter build apk --release
# Salida: build/app/outputs/flutter-apk/app-release.apk
```

---

## 6. Documentación técnica y evaluación con estudiantes

- **Documento técnico en PDF:** `docs/Documento_Tecnico_Gas_Laws.pdf` (regenerable tras editar integrantes, docente o incorporar datos reales de encuestas mediante `python3 docs/generar_documento_tecnico.py`).
- **Kit de evaluación para 15 estudiantes universitarios:** ubicado en `docs/evaluacion_usuarios/`:
  - `cuestionario_evaluacion.md` — Instrumento digital estructurado (escala Likert 1–5 + preguntas abiertas).
  - `plantilla_resultados_15_estudiantes.csv` — Plantilla limpia lista para registrar respuestas reales (sin datos ficticios).
  - `analizar_encuestas.py` — Script en Python para generar tablas estadísticas, gráficas de aceptación y reporte en Markdown una vez aplicadas las encuestas reales.
