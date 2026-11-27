# Diseño Detallado de Software — Gas Laws Studio

**Proyecto:** Aplicación móvil Android para resolución y simulación de leyes de los gases y ecuación de Van der Waals  
**Fase:** Fase 2 — Diseño detallado y preparación del entorno  
**Estándares:** Clean Architecture, SOLID, UML 2.5, ISO/IEC 25010, ISO/IEC/IEEE 29119

---

## 1. Diagrama de Casos de Uso (UML)

```mermaid
flowchart LR
    Estudiante(("Estudiante / Ingeniero"))

    subgraph Sistema["Gas Laws Studio (App Android)"]
        UC1["UC-01: Calcular Ley de Boyle"]
        UC2["UC-02: Calcular Ley de Charles"]
        UC3["UC-03: Calcular Ley de Gay-Lussac"]
        UC4["UC-04: Calcular Ley Combinada"]
        UC5["UC-05: Calcular Gases Ideales"]
        UC6["UC-06: Calcular Van der Waals"]
        UC7["UC-07: Seleccionar gas de biblioteca o constantes manuales"]
        UC8["UC-08: Convertir unidades físicas"]
        UC9["UC-09: Consultar procedimiento paso a paso"]
        UC10["UC-10: Consultar o limpiar historial local"]
    end

    Estudiante --> UC1
    Estudiante --> UC2
    Estudiante --> UC3
    Estudiante --> UC4
    Estudiante --> UC5
    Estudiante --> UC6
    Estudiante --> UC10

    UC1 -. "<<include>>" .-> UC8
    UC2 -. "<<include>>" .-> UC8
    UC3 -. "<<include>>" .-> UC8
    UC4 -. "<<include>>" .-> UC8
    UC5 -. "<<include>>" .-> UC8
    UC6 -. "<<include>>" .-> UC8

    UC1 -. "<<include>>" .-> UC9
    UC2 -. "<<include>>" .-> UC9
    UC3 -. "<<include>>" .-> UC9
    UC4 -. "<<include>>" .-> UC9
    UC5 -. "<<include>>" .-> UC9
    UC6 -. "<<include>>" .-> UC9

    UC6 -. "<<include>>" .-> UC7
```

---

## 2. Diagrama de Componentes y Dependencias (Clean Architecture)

La regla de dependencias garantiza que **`Domain`** y **`Core`** no dependen de `package:flutter` ni de detalles de persistencia.

```mermaid
flowchart TB
    subgraph App["Composition Root (lib/app)"]
        DI["AppDependencies (di.dart)"]
        Router["AppRouter (router.dart)"]
        Root["GasLawsApp (app.dart)"]
    end

    subgraph Presentation["Capa Presentation (lib/presentation)"]
        Screens["9 Pantallas Material 3"]
        Widgets["Widgets Reutilizables"]
        Controllers["Controladores ChangeNotifier"]
        States["CalculationState (sealed)"]
    end

    subgraph Domain["Capa Domain (lib/domain — Dart puro)"]
        UseCases["6 Casos de Uso de Leyes + Biblioteca + Historial"]
        Entities["Entidades Inmutables"]
        RepoContracts["Contratos: GasRepository, CalculationHistoryRepository"]
    end

    subgraph Data["Capa Data (lib/data)"]
        RepoImpls["GasRepositoryImpl, CalculationHistoryRepositoryImpl"]
        Models["GasSubstanceModel, CalculationRecordModel"]
        DataSources["LocalGasDataSource, LocalHistoryDataSource"]
    end

    subgraph Core["Capa Core (lib/core — Dart puro)"]
        Constants["PhysicalConstants (CODATA/SI)"]
        Converter["UnitConverter + PhysicalUnits"]
        Validator["PhysicsValidator"]
        MathEngine["HybridRootFinder + NumberFormatter"]
        Errors["GasLawException (sealed)"]
    end

    Root --> Router
    Root --> DI
    DI --> Controllers
    DI --> UseCases
    DI --> RepoImpls

    Screens --> Widgets
    Screens --> Controllers
    Controllers --> States
    Controllers --> UseCases

    UseCases --> Entities
    UseCases --> RepoContracts
    UseCases --> Constants
    UseCases --> Converter
    UseCases --> Validator
    UseCases --> MathEngine
    UseCases --> Errors

    RepoImpls ..|> RepoContracts
    RepoImpls --> Models
    RepoImpls --> DataSources
    Models --> Entities
    DataSources --> Constants
```

---

## 3. Diagramas de Clases (UML)

### 3.1 Capa Core (Núcleo matemático, unidades, validación y errores)

```mermaid
classDiagram
    class PhysicalConstants {
        +double rSi$
        +double rLAtm$
        +double rLBar$
        +double rLKPa$
        +double rLMmHg$
        +double kelvinOffset$
        +double paPerAtm$
        +double paPerBar$
        +double paPerKPa$
        +double paPerMmHg$
        +double m3PerLiter$
        +double m3PerMilliliter$
        +double numericalTolerance$
        +int maxNumericalIterations$
        +double gasConstantFor(PressureUnit, VolumeUnit)$
    }

    class PressureUnit {
        <<enumeration>>
        pa
        kPa
        atm
        mmHg
        bar
        +String symbol
        +String label
    }

    class VolumeUnit {
        <<enumeration>>
        liter
        milliliter
        cubicMeter
        +String symbol
        +String label
    }

    class TemperatureUnit {
        <<enumeration>>
        kelvin
        celsius
        +String symbol
        +String label
    }

    class AmountUnit {
        <<enumeration>>
        mol
        +String symbol
        +String label
    }

    class VanDerWaalsAUnit {
        <<enumeration>>
        barL2PerMol2
        atmL2PerMol2
        paM6PerMol2
        +String symbol
    }

    class VanDerWaalsBUnit {
        <<enumeration>>
        literPerMol
        cubicMeterPerMol
        +String symbol
    }

    class UnitConverter {
        +double pressureToSi(double value, PressureUnit unit)
        +double pressureFromSi(double pascals, PressureUnit target)
        +double volumeToSi(double value, VolumeUnit unit)
        +double volumeFromSi(double cubicMeters, VolumeUnit target)
        +double temperatureToKelvin(double value, TemperatureUnit unit)
        +double temperatureFromKelvin(double kelvin, TemperatureUnit target)
        +double amountToSi(double value, AmountUnit unit)
        +double amountFromSi(double moles, AmountUnit target)
        +double vdwAToSi(double value, VanDerWaalsAUnit unit)
        +double vdwAFromSi(double paM6PerMol2, VanDerWaalsAUnit target)
        +double vdwBToSi(double value, VanDerWaalsBUnit unit)
        +double vdwBFromSi(double m3PerMol, VanDerWaalsBUnit target)
    }

    class PhysicsValidator {
        +void requireFinite(double value, String fieldName)
        +void requireStrictlyPositive(double value, String fieldName)
        +void requireNonNegative(double value, String fieldName)
        +void requireValidKelvin(double kelvin, String fieldName)
        +void requireExactlyOneUnknown(Map~String, Object?~ values)
        +void requireVolumeGreaterThanExcluded(double volumeM3, double moles, double bSi)
        +void requireNonZeroDenominator(double value, String expression)
    }

    class NumericalIteration {
        +int iteration
        +double x
        +double fx
        +double stepSize
        +String methodUsed
    }

    class RootFinderResult {
        +double root
        +double residual
        +int iterationsCount
        +bool converged
        +List~NumericalIteration~ trace
    }

    class HybridRootFinder {
        +RootFinderResult findRootInBracket(f, df, lower, upper, initialGuess)
        +List~RootFinderResult~ findAllRootsInDomain(f, df, domainMin, domainMax, criticalPoints)
    }

    class NumberFormatter {
        +String format(double value, int significantDigits)
        +String formatSigned(double value)
    }

    class GasLawException {
        <<sealed>>
        +String code
        +String message
        +String? technicalDetail
    }
    class InvalidInputException
    class UnknownSelectionException
    class AbsoluteZeroException
    class PhysicalDomainException
    class DivisionByZeroException
    class NumericalConvergenceException

    GasLawException <|-- InvalidInputException
    GasLawException <|-- UnknownSelectionException
    GasLawException <|-- AbsoluteZeroException
    GasLawException <|-- PhysicalDomainException
    GasLawException <|-- DivisionByZeroException
    GasLawException <|-- NumericalConvergenceException

    UnitConverter --> PhysicalConstants
    UnitConverter --> PressureUnit
    UnitConverter --> VolumeUnit
    UnitConverter --> TemperatureUnit
    UnitConverter --> VanDerWaalsAUnit
    UnitConverter --> VanDerWaalsBUnit
    PhysicsValidator --> GasLawException
    HybridRootFinder --> RootFinderResult
    RootFinderResult --> NumericalIteration
    HybridRootFinder --> NumericalConvergenceException
```

### 3.2 Capa Domain (Entidades, Repositorios y Casos de Uso independientes por ley)

```mermaid
classDiagram
    class GasLawType {
        <<enumeration>>
        boyle
        charles
        gayLussac
        combined
        idealGas
        vanDerWaals
        +String title
        +String formulaText
        +String shortDescription
    }

    class PhysicalQuantity~U~ {
        +double value
        +U unit
    }

    class CalculationStep {
        +int order
        +String title
        +String expression
        +String explanation
    }

    class CalculationResult {
        +GasLawType lawType
        +String targetVariable
        +String targetLabel
        +double value
        +String unitSymbol
        +double siValue
        +String siUnitSymbol
        +List~CalculationStep~ steps
        +List~String~ warnings
        +Map~String, String~ metadata
    }

    class GasSubstance {
        +String id
        +String name
        +String formula
        +double aBarL2PerMol2
        +double bLPerMol
        +String sourceReference
    }

    class CalculationRecord {
        +String id
        +DateTime timestamp
        +GasLawType lawType
        +String summary
        +String targetVariable
        +String formattedResult
        +Map~String, String~ inputsSummary
    }

    class GasRepository {
        <<interface>>
        +List~GasSubstance~ getAllGases()
        +GasSubstance? findById(String id)
    }

    class CalculationHistoryRepository {
        <<interface>>
        +Future~List~CalculationRecord~~ getHistory()
        +Future~void~ saveRecord(CalculationRecord record)
        +Future~void~ deleteRecord(String id)
        +Future~void~ clearHistory()
    }

    class CalculateBoyleUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        +CalculationResult execute(BoyleInput input)
    }

    class CalculateCharlesUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        +CalculationResult execute(CharlesInput input)
    }

    class CalculateGayLussacUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        +CalculationResult execute(GayLussacInput input)
    }

    class CalculateCombinedGasUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        +CalculationResult execute(CombinedGasInput input)
    }

    class CalculateIdealGasUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        +CalculationResult execute(IdealGasInput input)
    }

    class CalculateVanDerWaalsUseCase {
        -UnitConverter converter
        -PhysicsValidator validator
        -HybridRootFinder rootFinder
        +CalculationResult execute(VanDerWaalsInput input)
    }

    class GetGasLibraryUseCase {
        -GasRepository repository
        +List~GasSubstance~ execute()
    }

    class ManageHistoryUseCase {
        -CalculationHistoryRepository repository
        +Future~List~CalculationRecord~~ loadAll()
        +Future~void~ recordCalculation(CalculationResult result, Map inputs)
        +Future~void~ remove(String id)
        +Future~void~ clearAll()
    }

    CalculationResult *-- CalculationStep
    CalculationResult --> GasLawType
    CalculationRecord --> GasLawType
    GetGasLibraryUseCase --> GasRepository
    ManageHistoryUseCase --> CalculationHistoryRepository
    CalculateBoyleUseCase ..> CalculationResult
    CalculateCharlesUseCase ..> CalculationResult
    CalculateGayLussacUseCase ..> CalculationResult
    CalculateCombinedGasUseCase ..> CalculationResult
    CalculateIdealGasUseCase ..> CalculationResult
    CalculateVanDerWaalsUseCase ..> CalculationResult
```

### 3.3 Capas Data y Presentation

```mermaid
classDiagram
    class LocalGasDataSource {
        +List~GasSubstanceModel~ fetchCuratedGases()
    }
    class GasSubstanceModel {
        +GasSubstance toEntity()
    }
    class GasRepositoryImpl {
        -LocalGasDataSource dataSource
        +List~GasSubstance~ getAllGases()
        +GasSubstance? findById(String id)
    }

    class KeyValueStorage {
        <<interface>>
        +Future~String?~ readString(String key)
        +Future~void~ writeString(String key, String value)
        +Future~void~ remove(String key)
    }
    class AndroidKeyValueStorage
    class InMemoryKeyValueStorage
    class LocalHistoryDataSource {
        -KeyValueStorage storage
        +Future~List~CalculationRecordModel~~ readAll()
        +Future~void~ writeAll(List~CalculationRecordModel~ records)
        +Future~void~ clear()
    }
    class CalculationRecordModel {
        +Map~String, dynamic~ toJson()
        +CalculationRecordModel fromJson(Map)$
        +CalculationRecord toEntity()
    }
    class CalculationHistoryRepositoryImpl {
        -LocalHistoryDataSource dataSource
        +Future~List~CalculationRecord~~ getHistory()
        +Future~void~ saveRecord(CalculationRecord record)
        +Future~void~ deleteRecord(String id)
        +Future~void~ clearHistory()
    }

    class CalculationState {
        <<sealed>>
    }
    class CalculationInitial
    class CalculationSuccess {
        +CalculationResult result
    }
    class CalculationError {
        +String message
        +String? technicalDetail
    }

    class GasCalculatorController {
        -ManageHistoryUseCase historyUseCase
        +CalculationState state
        +Future~void~ runCalculation(CalculationResult Function() action, Map inputs)
        +void reset()
    }

    class VanDerWaalsController {
        -GetGasLibraryUseCase gasLibraryUseCase
        -CalculateVanDerWaalsUseCase vdwUseCase
        +List~GasSubstance~ gases
        +GasSubstance? selectedGas
        +bool isManualMode
        +void selectGas(GasSubstance? gas)
        +void enableManualMode()
    }

    class HistoryController {
        -ManageHistoryUseCase historyUseCase
        +List~CalculationRecord~ records
        +Future~void~ load()
        +Future~void~ delete(String id)
        +Future~void~ clear()
    }

    CalculationState <|-- CalculationInitial
    CalculationState <|-- CalculationSuccess
    CalculationState <|-- CalculationError

    GasRepositoryImpl --> LocalGasDataSource
    LocalGasDataSource --> GasSubstanceModel
    CalculationHistoryRepositoryImpl --> LocalHistoryDataSource
    LocalHistoryDataSource --> KeyValueStorage
    AndroidKeyValueStorage ..|> KeyValueStorage
    InMemoryKeyValueStorage ..|> KeyValueStorage
    LocalHistoryDataSource --> CalculationRecordModel

    GasCalculatorController --> CalculationState
    VanDerWaalsController --|> GasCalculatorController
```

### 3.4 Catálogo completo de clases y responsabilidades (SRP)

| Capa | Clase / Enum | Archivo (`lib/...`) | Responsabilidad única |
|------|--------------|---------------------|-----------------------|
| **App** | `GasLawsApp` | `app/app.dart` | Configura `MaterialApp`, tema Material 3 y delega navegación en `AppRouter`. |
| **App** | `AppDependencies` | `app/di.dart` | Raíz de composición: instancia e inyecta repositorios, casos de uso y fábricas de controladores. |
| **App** | `AppRouter` | `app/router.dart` | Define rutas nombradas y construye cada pantalla con sus dependencias inyectadas. |
| **Core** | `PhysicalConstants` | `core/constants/physical_constants.dart` | Expone constantes físicas CODATA/SI exactas ($R$, factores de conversión, $273.15\ \text{K}$, tolerancias). |
| **Core** | `PressureUnit`, `VolumeUnit`, `TemperatureUnit`, `AmountUnit`, `VanDerWaalsAUnit`, `VanDerWaalsBUnit` | `core/converters/physical_units.dart` | Enumeraciones tipadas con símbolo y nombre descriptivo para cada unidad soportada. |
| **Core** | `UnitConverter` | `core/converters/unit_converter.dart` | Centraliza toda conversión reversible hacia y desde SI canónico (`Pa`, `m³`, `K`, `mol`). |
| **Core** | `GasLawException` (y 6 subclases `sealed`) | `core/errors/gas_law_exception.dart` | Modela errores de validación física, cero absoluto, dominio, división por cero y convergencia numérica. |
| **Core** | `PhysicsValidator` | `core/validators/physics_validator.dart` | Valida finitud, positividad, $T > 0\ \text{K}$, exactamente una incógnita, denominador $\neq 0$ y $V > nb$. |
| **Core** | `HybridRootFinder` | `core/math/root_finder.dart` | Aísla intervalos monótonos y resuelve ecuaciones no lineales mediante Newton-Raphson salvaguardado con Bisección, guardando traza de iteraciones. |
| **Core** | `NumericalIteration`, `RootFinderResult` | `core/math/root_finder.dart` | Objetos inmutables con la raíz, residual, número de iteraciones, convergencia y traza detallada. |
| **Core** | `NumberFormatter` | `core/math/number_formatter.dart` | Formatea cantidades reales evitando ruido IEEE 754 y aplicando notación científica cuando corresponde. |
| **Domain** | `GasLawType` | `domain/entities/gas_law_type.dart` | Identifica las 6 leyes con metadatos pedagógicos (título, subtítulo, ecuación y constantes). |
| **Domain** | `PhysicalQuantity<U>` | `domain/entities/physical_quantity.dart` | Representa inmutablemente una magnitud física con su unidad tipada. |
| **Domain** | `CalculationStep` | `domain/entities/calculation_step.dart` | Modela un paso dinámico del procedimiento matemático (orden, título, expresión, explicación). |
| **Domain** | `CalculationResult` | `domain/entities/calculation_result.dart` | Encapsula valor final, unidad, equivalente SI, lista de pasos, advertencias termodinámicas y metadatos. |
| **Domain** | `GasSubstance` | `domain/entities/gas_substance.dart` | Representa un gas real con fórmula química, constantes $a, b$ y fuente bibliográfica. |
| **Domain** | `CalculationRecord` | `domain/entities/calculation_record.dart` | Entidad inmutable de historial local de un cálculo ejecutado. |
| **Domain** | `GasRepository` | `domain/repositories/gas_repository.dart` | Contrato abstracto de lectura de la biblioteca de gases reales. |
| **Domain** | `CalculationHistoryRepository` | `domain/repositories/calculation_history_repository.dart` | Contrato abstracto de consulta, registro y borrado del historial local. |
| **Domain** | `CalculateBoyleUseCase` | `domain/usecases/calculate_boyle_usecase.dart` | Resuelve $P_1 V_1 = P_2 V_2$ (4 despejes) y construye procedimiento dinámico. |
| **Domain** | `CalculateCharlesUseCase` | `domain/usecases/calculate_charles_usecase.dart` | Resuelve $V_1/T_1 = V_2/T_2$ (4 despejes) con conversión obligatoria a Kelvin. |
| **Domain** | `CalculateGayLussacUseCase` | `domain/usecases/calculate_gay_lussac_usecase.dart` | Resuelve $P_1/T_1 = P_2/T_2$ (4 despejes) con conversión obligatoria a Kelvin. |
| **Domain** | `CalculateCombinedGasUseCase` | `domain/usecases/calculate_combined_gas_usecase.dart` | Resuelve $(P_1 V_1)/T_1 = (P_2 V_2)/T_2$ (6 despejes) en unidades compatibles. |
| **Domain** | `CalculateIdealGasUseCase` | `domain/usecases/calculate_ideal_gas_usecase.dart` | Resuelve $PV = nRT$ (4 despejes) con $R$ exacto compatible con las unidades seleccionadas. |
| **Domain** | `CalculateVanDerWaalsUseCase` | `domain/usecases/calculate_van_der_waals_usecase.dart` | Resuelve Van der Waals (directo $P, T$; numérico cúbico $V, n$), detecta $T < T_c$ y reporta advertencias. |
| **Domain** | `GetGasLibraryUseCase` | `domain/usecases/get_gas_library_usecase.dart` | Obtiene el catálogo ordenado de gases reales desde `GasRepository`. |
| **Domain** | `ManageHistoryUseCase` | `domain/usecases/manage_history_usecase.dart` | Administra lectura, alta y eliminación de registros del historial local. |
| **Data** | `GasSubstanceModel` | `data/models/gas_substance_model.dart` | DTO de datos que mapea los registros de biblioteca a `GasSubstance`. |
| **Data** | `LocalGasDataSource` | `data/datasources/local_gas_datasource.dart` | Provee la tabla curada y verificada de 12 gases reales (CRC Handbook). |
| **Data** | `GasRepositoryImpl` | `data/repositories/gas_repository_impl.dart` | Implementa `GasRepository` delegando en `LocalGasDataSource`. |
| **Data** | `CalculationRecordModel` | `data/models/calculation_record_model.dart` | Serializa/deserializa `CalculationRecord` hacia/desde JSON seguro. |
| **Data** | `KeyValueStorage`, `AndroidKeyValueStorage`, `InMemoryKeyValueStorage` | `data/datasources/key_value_storage.dart` | Abstracción clave-valor respaldada en Android por `SharedPreferences` nativo vía `MethodChannel` y en pruebas por almacenamiento en memoria. |
| **Data** | `LocalHistoryDataSource` | `data/datasources/local_history_datasource.dart` | Almacena y recupera la lista JSON de historial a través de `KeyValueStorage`. |
| **Data** | `CalculationHistoryRepositoryImpl` | `data/repositories/calculation_history_repository_impl.dart` | Implementa `CalculationHistoryRepository` sobre `LocalHistoryDataSource`. |
| **Presentation** | `CalculationState` (y 3 subclases `sealed`) | `presentation/states/calculation_state.dart` | Modela los estados inmutables `CalculationInitial`, `CalculationSuccess` y `CalculationError`. |
| **Presentation** | `GasCalculatorController` | `presentation/controllers/gas_calculator_controller.dart` | Coordina validación de texto de entrada, invocación del caso de uso, captura de `GasLawException` y guardado en historial. |
| **Presentation** | `VanDerWaalsController` | `presentation/controllers/van_der_waals_controller.dart` | Extiende la coordinación con selección de gas de biblioteca o constantes manuales $a, b$ y conversión visual de sus unidades. |
| **Presentation** | `HistoryController` | `presentation/controllers/history_controller.dart` | Gestiona carga, borrado individual y limpieza total de la pantalla de historial. |
| **Presentation** | `AppTheme` | `presentation/theme/app_theme.dart` | Define paleta científica, tipografía, tarjetas, botones e inputs de Material 3. |
| **Presentation** | `FormulaBanner`, `QuantityInputField`, `LawMenuCard`, `ResultProcedureCard`, `VanDerWaalsGasSelector` | `presentation/widgets/*.dart` | Componentes visuales reutilizables sin lógica de cálculo. |
| **Presentation** | `WelcomeScreen`, `HomeMenuScreen`, `BoyleScreen`, `CharlesScreen`, `GayLussacScreen`, `CombinedGasScreen`, `IdealGasScreen`, `VanDerWaalsScreen`, `HistoryScreen` | `presentation/screens/*.dart` | Pantallas completas y adaptables a distintos tamaños de pantalla. |

---

## 4. Diagrama de Secuencia — Flujo de Cálculo (Ejemplo: Van der Waals)

```mermaid
sequenceDiagram
    actor U as Estudiante
    participant S as VanDerWaalsScreen
    participant C as VanDerWaalsController
    participant UC as CalculateVanDerWaalsUseCase
    participant V as PhysicsValidator
    participant Conv as UnitConverter
    participant RF as HybridRootFinder
    participant Hist as ManageHistoryUseCase

    U->>S: Ingresa P, n, T, gas (CO₂) y deja V vacío
    U->>S: Pulsa "Calcular"
    S->>C: calculate(input)
    C->>UC: execute(VanDerWaalsInput)
    UC->>V: requireExactlyOneUnknown({P, V, n, T})
    UC->>Conv: Convierte P -> Pa, T -> K, a -> Pa·m⁶/mol², b -> m³/mol
    UC->>V: Valida P > 0, n > 0, T > 0 K, a >= 0, b >= 0
    UC->>RF: findAllRootsInDomain(f(V), f'(V), nb, V_max, criticalPoints)
    RF-->>UC: RootFinderResult(V_si, residual, trace)
    UC->>Conv: volumeFromSi(V_si, targetUnit)
    UC-->>C: CalculationResult(valor, unidad, pasos dinámicos, advertencias)
    C->>Hist: recordCalculation(result, inputsSummary)
    C-->>S: notifyListeners() -> CalculationSuccess(result)
    S-->>U: Muestra resultado destacado, método numérico, iteraciones y advertencias
```

---

## 5. Especificación Matemática y Termodinámica Rigurosa

### 5.1 Constantes físicas exactas (CODATA 2018–2022 / SI 2019)
- Constante universal de los gases:
  $$R = N_A \cdot k_B = 8.31446261815324\ \text{J}\cdot\text{mol}^{-1}\cdot\text{K}^{-1} = 8.31446261815324\ \text{Pa}\cdot\text{m}^3\cdot\text{mol}^{-1}\cdot\text{K}^{-1}$$
- Equivalentes exactos derivados (para visualización en gases ideales según unidad elegida):
  - $1\ \text{atm} = 101\,325\ \text{Pa}$ (exacto) $\implies R = 0.082057366080960\ \text{L}\cdot\text{atm}\cdot\text{mol}^{-1}\cdot\text{K}^{-1}$
  - $1\ \text{bar} = 100\,000\ \text{Pa}$ (exacto) $\implies R = 0.0831446261815324\ \text{L}\cdot\text{bar}\cdot\text{mol}^{-1}\cdot\text{K}^{-1}$
  - $1\ \text{kPa} = 1\,000\ \text{Pa}$ (exacto) $\implies R = 8.31446261815324\ \text{L}\cdot\text{kPa}\cdot\text{mol}^{-1}\cdot\text{K}^{-1}$
  - $1\ \text{mmHg} = \frac{101\,325}{760}\ \text{Pa} \approx 133.32236842105263\ \text{Pa}$ (Torr estándar exacto, $760\ \text{mmHg} = 1\ \text{atm}$) $\implies R = 62.363598221529\ \text{L}\cdot\text{mmHg}\cdot\text{mol}^{-1}\cdot\text{K}^{-1}$
- Conversión de temperatura absoluta:
  $$T(\text{K}) = T(^\circ\text{C}) + 273.15, \quad T(\text{K}) > 0 \iff T(^\circ\text{C}) > -273.15\,^\circ\text{C}$$
- Conversión de constantes de Van der Waals al SI:
  - $1\ \text{bar}\cdot\text{L}^2/\text{mol}^2 = 10^5\ \text{Pa} \times (10^{-3}\ \text{m}^3)^2/\text{mol}^2 = 0.1\ \text{Pa}\cdot\text{m}^6/\text{mol}^2$ (exacto)
  - $1\ \text{atm}\cdot\text{L}^2/\text{mol}^2 = 101\,325\ \text{Pa} \times 10^{-6}\ \text{m}^6/\text{mol}^2 = 0.101325\ \text{Pa}\cdot\text{m}^6/\text{mol}^2$ (exacto)
  - $1\ \text{L}/\text{mol} = 10^{-3}\ \text{m}^3/\text{mol}$ (exacto)

### 5.2 Resumen de ecuaciones y despejes (22 despejes en total)
| Módulo | Ecuación | Restricciones de dominio | Incógnitas soportadas |
|--------|----------|--------------------------|-----------------------|
| 1. Boyle | $P_1 V_1 = P_2 V_2$ | $P_i > 0,\ V_i > 0$ | $P_1, V_1, P_2, V_2$ (4 despejes) |
| 2. Charles | $\frac{V_1}{T_1} = \frac{V_2}{T_2}$ | $V_i > 0,\ T_i > 0\ \text{K}$ | $V_1, T_1, V_2, T_2$ (4 despejes) |
| 3. Gay-Lussac | $\frac{P_1}{T_1} = \frac{P_2}{T_2}$ | $P_i > 0,\ T_i > 0\ \text{K}$ | $P_1, T_1, P_2, T_2$ (4 despejes) |
| 4. Combinada | $\frac{P_1 V_1}{T_1} = \frac{P_2 V_2}{T_2}$ | $P_i > 0,\ V_i > 0,\ T_i > 0\ \text{K}$ | $P_1, V_1, T_1, P_2, V_2, T_2$ (6 despejes) |
| 5. Gases Ideales | $PV = nRT$ | $P, V, n > 0,\ T > 0\ \text{K}$ | $P, V, n, T$ (4 despejes) |
| 6. Van der Waals | $\left(P + a\left(\frac{n}{V}\right)^2\right)(V - nb) = nRT$ | $P, V, n > 0,\ T > 0\ \text{K},\ a \ge 0,\ b \ge 0,\ V > nb$ | $P, T$ (directos); $V, n$ (numéricos cúbicos) |

### 5.3 Resolución matemática y numérica de Van der Waals
1. **Despeje directo de $P$:**
   $$P = \frac{nRT}{V - nb} - a\left(\frac{n}{V}\right)^2$$
   Requiere $V > nb$. Si el resultado algebraico arroja $P \le 0$ (posible dentro de la región inestable del bucle de Van der Waals por debajo de $T_c$), se informa explícitamente al usuario que el estado solicitado carece de presión positiva estable y corresponde a una región de inestabilidad/condensación.
2. **Despeje directo de $T$:**
   $$T = \frac{\left(P + a\left(\frac{n}{V}\right)^2\right)(V - nb)}{nR}$$
   Requiere $V > nb$ y $n > 0$; se valida $T > 0\ \text{K}$.
3. **Resolución numérica para $V$ (con $V > nb$):**
   - Casos degenerados exactos: si $a = 0$ y $b = 0 \implies V = \frac{nRT}{P}$; si $a = 0$ y $b > 0 \implies V = \frac{nRT}{P} + nb$.
   - Caso cúbico general ($a > 0$):
     $$f(V) = P V^3 - (Pnb + nRT) V^2 + a n^2 V - a b n^3 = 0$$
     $$f'(V) = 3 P V^2 - 2(Pnb + nRT) V + a n^2$$
     - En $V = nb$: $f(nb) = -nRT (nb)^2 \le 0$ (y si $b = 0$, $f(0) = 0$ con $f'(0) = an^2 > 0$, por lo que el término $f(V)$ se reduce a cuadrática $PV^2 - nRT V + an^2 = 0$ que también se resuelve exactamente).
     - Para $b > 0$ y $a > 0$: se hallan los ceros reales de $f'(V) = 0$ dentro de $(nb, \infty)$ para particionar el dominio en subintervalos estrictamente monótonos $[x_i, x_{i+1}]$, garantizando que **ninguna raíz real se pierda**.
     - Se calcula una cota superior segura $V_{\max}$ (iniciando en $\max(nb + nRT/P, (Pnb+nRT)/P) \times 2$ y duplicando hasta que $f(V_{\max}) > 0$).
     - En cada subintervalo con cambio de signo se ejecuta **Newton-Raphson salvaguardado con Bisección** con tolerancia $|f(V)| \le 10^{-12} \cdot \text{escala}$ y paso relativo $\le 10^{-12}$, máximo 100 iteraciones.
     - **Interpretación física si hay 3 raíces reales ($T < T_c = \frac{8a}{27Rb}$):** la raíz mayor corresponde a la fase gaseosa ($V_{\text{gas}}$), la menor a la fase líquida ($V_{\text{liq}}$) y la intermedia es mecánicamente inestable ($\left(\partial P/\partial V\right)_T > 0$). Se entrega $V_{\text{gas}}$ como resultado principal junto con las raíces alternativas y una advertencia termodinámica clara que muestra $T_c$ y $P_c = \frac{a}{27b^2}$.
4. **Resolución numérica para $n$ (con $0 < n < V/b$ si $b > 0$, o $n > 0$ si $b = 0$):**
   - Casos degenerados exactos:
     - $a = 0, b = 0 \implies n = \frac{PV}{RT}$.
     - $a = 0, b > 0 \implies n = \frac{PV}{Pb + RT}$.
     - $a > 0, b = 0 \implies \frac{a}{V} n^2 - RT n + PV = 0$ (cuadrática; si discriminante $\Delta = (RT)^2 - 4aP < 0$ no existe solución real y se reporta error explícito).
   - Caso cúbico general ($a > 0, b > 0$):
     $$h(n) = ab n^3 - aV n^2 + V^2(Pb + RT) n - P V^3 = 0$$
     $$h'(n) = 3ab n^2 - 2aV n + V^2(Pb + RT)$$
     - Propiedad analítica garantizada: $h(0) = -PV^3 < 0$ y $h(V/b) = \frac{RT V^3}{b} > 0$, lo que demuestra por el Teorema de Bolzano la existencia garantizada de al menos una raíz física en $(0, V/b)$.
     - Se particiona $(0, V/b)$ con los ceros de $h'(n)$ dentro del dominio y se aplica **Newton-Raphson salvaguardado con Bisección**. Si existen 3 raíces físicas ($T < T_c$), se selecciona la raíz de menor densidad (fase gaseosa) y se informa el resto con advertencia explícita.

### 5.4 Biblioteca verificada de gases reales (CRC Handbook of Chemistry and Physics)
Constantes verificadas en unidades modernas del *CRC Handbook* ($a$ en $\text{bar}\cdot\text{L}^2/\text{mol}^2$, $b$ en $\text{L}/\text{mol}$, equivalentes a $\text{atm}\cdot\text{L}^2/\text{mol}^2$ dividiendo $a$ entre $1.01325$):

| Gas | Fórmula | $a\ (\text{bar}\cdot\text{L}^2/\text{mol}^2)$ | $b\ (\text{L}/\text{mol})$ | $a\ (\text{atm}\cdot\text{L}^2/\text{mol}^2)$ equiv. |
|-----|---------|----------------------------------------------|----------------------------|------------------------------------------------------|
| Helio | $\text{He}$ | 0.0346 | 0.0238 | 0.03415 |
| Hidrógeno | $\text{H}_2$ | 0.2453 | 0.02651 | 0.24209 |
| Neón | $\text{Ne}$ | 0.208 | 0.0167 | 0.20528 |
| Argón | $\text{Ar}$ | 1.355 | 0.03201 | 1.33728 |
| Nitrógeno | $\text{N}_2$ | 1.370 | 0.0387 | 1.35208 |
| Oxígeno | $\text{O}_2$ | 1.382 | 0.0319 | 1.36393 |
| Monóxido de carbono | $\text{CO}$ | 1.472 | 0.0395 | 1.45275 |
| Metano | $\text{CH}_4$ | 2.303 | 0.0431 | 2.27288 |
| Dióxido de carbono | $\text{CO}_2$ | 3.658 | 0.0429 | 3.61017 |
| Amoníaco | $\text{NH}_3$ | 4.225 | 0.03713 | 4.16975 |
| Vapor de agua | $\text{H}_2\text{O}$ | 5.537 | 0.03049 | 5.46459 |
| Cloro | $\text{Cl}_2$ | 6.343 | 0.05422 | 6.26005 |

---

## 6. Diseño de Navegación e Interfaz de Usuario (UI/UX)

### 6.1 Mapa de navegación (`lib/app/router.dart`)

```mermaid
flowchart TD
    Welcome["/welcome — Pantalla de Bienvenida"] --> Home["/home — Menú Principal (6 Leyes)"]
    Home --> Boyle["/law/boyle — Ley de Boyle"]
    Home --> Charles["/law/charles — Ley de Charles"]
    Home --> GayLussac["/law/gay-lussac — Ley de Gay-Lussac"]
    Home --> Combined["/law/combined — Ley Combinada"]
    Home --> Ideal["/law/ideal — Gases Ideales"]
    Home --> VdW["/law/van-der-waals — Van der Waals"]
    Home --> History["/history — Historial de Cálculos"]

    Boyle --> Home
    Charles --> Home
    GayLussac --> Home
    Combined --> Home
    Ideal --> Home
    VdW --> Home
    History --> Home
```

### 6.2 Sistema de diseño visual (identidad termodinámica — Material 3)
- **Paleta cromática coherente:**
  - Primario: Azul Profundo de Laboratorio (`#0F3D5E`) — rigor científico y alta legibilidad.
  - Secundario: Cian Termodinámico (`#0D8A9E`) — estados gaseosos e interacciones.
  - Acento térmico: Ámbar Cálido (`#D97706`) — indicadores de temperatura, alertas termodinámicas y región subcrítica.
  - Superficies: Gris Hielo Claro (`#F4F7FA`) con tarjetas blancas (`#FFFFFF`) y bordes sutiles (`#DCE5EE`) para evitar saturación visual.
  - Semántica: Éxito (`#15803D`) para resultados válidos; Error (`#B91C1C`) para violaciones físicas/validaciones.
- **Jerarquía de cada pantalla de cálculo (flujo uniforme de 10 pasos):**
  1. `AppBar` con título de la ley y botón de regreso claro al menú principal.
  2. `FormulaBanner`: explicación breve (1–2 líneas) + ecuación destacada con tipografía matemática legible + condiciones constantes.
  3. Instrucción sutil: *"Deja exactamente un campo vacío para despejarlo automáticamente"*.
  4. Formulario limpio con `QuantityInputField` (campo numérico + selector de unidad integrado + etiqueta de variable como $P_1, V_1, T_1$). En Van der Waals se antepone `VanDerWaalsGasSelector` (selector de biblioteca de 12 gases o conmutador a ingreso manual de $a, b$ con selector de unidad).
  5. Barra de acciones: botón primario **Calcular** y botón secundario **Limpiar**.
  6. Zona reactiva de salida (`AnimatedSwitcher`):
     - Error de validación física en tarjeta semántica clara con causa y recomendación.
     - `ResultProcedureCard`: resultado final destacado con sus unidades (y equivalente SI si aplica), advertencias termodinámicas (cuando existan), y acordeón/lista numerada del **procedimiento paso a paso dinámico** (incluyendo resumen de iteraciones en cálculos numéricos de Van der Waals).
- **Adaptabilidad:** uso de `LayoutBuilder`, `SingleChildScrollView`, ancho máximo centrado (`680 dp`) para tablets/pantallas grandes y diseño de una columna en teléfonos pequeños sin desbordamientos (`RenderFlex overflow`).
