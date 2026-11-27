# Matriz de Contratos de Clases y Oráculos Matemáticos de Prueba

**Fase:** Fase 2 — Diseño detallado  
**Propósito:** Definir los contratos exactos de entrada/salida de cada caso de uso y documentar casos de prueba con resultados analíticos/numéricos verificados independientemente (precisión IEEE 754 de 64 bits) antes de iniciar la Fase 3.

---

## 1. Contratos de Entrada y Salida por Caso de Uso

Todos los casos de uso reciben un objeto inmutable de entrada (`*Input`) que contiene los valores opcionales con sus unidades y la unidad deseada de salida, y retornan un `CalculationResult` inmutable o lanzan una subclase `sealed` de `GasLawException`.

| Caso de Uso | Clase de Entrada (`DTO`) | Restricción de incógnita | Excepciones posibles |
|-------------|--------------------------|--------------------------|----------------------|
| `CalculateBoyleUseCase` | `BoyleInput(p1?, p1Unit, v1?, v1Unit, p2?, p2Unit, v2?, v2Unit)` | Exactamente 1 `null` entre `{p1, v1, p2, v2}` | `UnknownSelectionException`, `InvalidInputException`, `PhysicalDomainException`, `DivisionByZeroException` |
| `CalculateCharlesUseCase` | `CharlesInput(v1?, v1Unit, t1?, t1Unit, v2?, v2Unit, t2?, t2Unit)` | Exactamente 1 `null` entre `{v1, t1, v2, t2}` | `UnknownSelectionException`, `InvalidInputException`, `AbsoluteZeroException`, `PhysicalDomainException`, `DivisionByZeroException` |
| `CalculateGayLussacUseCase` | `GayLussacInput(p1?, p1Unit, t1?, t1Unit, p2?, p2Unit, t2?, t2Unit)` | Exactamente 1 `null` entre `{p1, t1, p2, t2}` | `UnknownSelectionException`, `InvalidInputException`, `AbsoluteZeroException`, `PhysicalDomainException`, `DivisionByZeroException` |
| `CalculateCombinedGasUseCase` | `CombinedGasInput(p1?, p1Unit, v1?, v1Unit, t1?, t1Unit, p2?, p2Unit, v2?, v2Unit, t2?, t2Unit)` | Exactamente 1 `null` entre `{p1, v1, t1, p2, v2, t2}` | `UnknownSelectionException`, `InvalidInputException`, `AbsoluteZeroException`, `PhysicalDomainException`, `DivisionByZeroException` |
| `CalculateIdealGasUseCase` | `IdealGasInput(p?, pUnit, v?, vUnit, n?, nUnit, t?, tUnit)` | Exactamente 1 `null` entre `{p, v, n, t}` | `UnknownSelectionException`, `InvalidInputException`, `AbsoluteZeroException`, `PhysicalDomainException`, `DivisionByZeroException` |
| `CalculateVanDerWaalsUseCase` | `VanDerWaalsInput(p?, pUnit, v?, vUnit, n?, nUnit, t?, tUnit, a, aUnit, b, bUnit, gasName?)` | Exactamente 1 `null` entre `{p, v, n, t}`; $a \ge 0,\ b \ge 0$ | Todas las anteriores + `NumericalConvergenceException` + validación $V > nb$ |

---

## 2. Oráculos Matemáticos Verificados (Casos de Prueba Base para Fase 3)

Valores de referencia calculados independientemente en doble precisión usando $R = 8.31446261815324\ \text{Pa}\cdot\text{m}^3/(\text{mol}\cdot\text{K})$, $1\ \text{atm} = 101\,325\ \text{Pa}$, $1\ \text{bar} = 100\,000\ \text{Pa}$, $1\ \text{mmHg} = 101\,325/760\ \text{Pa}$ y $T(\text{K}) = T(^\circ\text{C}) + 273.15$:

### Módulo 1 — Ley de Boyle
| Caso | Entradas | Variable despejada | Resultado esperado | Tolerancia |
|------|----------|--------------------|--------------------|------------|
| B-01 | $P_1 = 2\ \text{atm},\ V_1 = 5\ \text{L},\ P_2 = 4\ \text{atm}$ | $V_2\ (\text{L})$ | `2.5 L` | $10^{-12}$ |
| B-02 (unidades mixtas) | $P_1 = 101.325\ \text{kPa},\ V_1 = 2000\ \text{mL},\ V_2 = 0.5\ \text{L}$ | $P_2\ (\text{atm})$ | `4.0 atm` | $10^{-12}$ |
| B-03 (error) | $P_1 = -1\ \text{atm}$ o $V_1 = 0\ \text{L}$ | — | `PhysicalDomainException` | — |

### Módulo 2 — Ley de Charles
| Caso | Entradas | Variable despejada | Resultado esperado | Tolerancia |
|------|----------|--------------------|--------------------|------------|
| C-01 | $V_1 = 2.0\ \text{L},\ T_1 = 25\,^\circ\text{C},\ T_2 = 100\,^\circ\text{C}$ | $V_2\ (\text{L})$ | `2.503102465202 L` | $10^{-9}$ |
| C-02 | $V_1 = 3.0\ \text{L},\ T_1 = 20\,^\circ\text{C},\ V_2 = 4.5\ \text{L}$ | $T_2\ (^\circ\text{C})$ | `166.575 °C` (`439.725 K`) | $10^{-9}$ |
| C-03 (error) | $T_1 = -273.15\,^\circ\text{C}$ o $T_1 = -300\,^\circ\text{C}$ | — | `AbsoluteZeroException` | — |

### Módulo 3 — Ley de Gay-Lussac
| Caso | Entradas | Variable despejada | Resultado esperado | Tolerancia |
|------|----------|--------------------|--------------------|------------|
| GL-01 | $P_1 = 1.5\ \text{atm},\ T_1 = 20\,^\circ\text{C},\ T_2 = 80\,^\circ\text{C}$ | $P_2\ (\text{atm})$ | `1.807010063108 atm` | $10^{-9}$ |
| GL-02 (error) | $T_1 = 0\ \text{K}$ | — | `AbsoluteZeroException` | — |

### Módulo 4 — Ley Combinada
| Caso | Entradas | Variable despejada | Resultado esperado | Tolerancia |
|------|----------|--------------------|--------------------|------------|
| CB-01 | $P_1 = 1\ \text{atm},\ V_1 = 10\ \text{L},\ T_1 = 273.15\ \text{K},\ P_2 = 2\ \text{atm},\ T_2 = 546.30\ \text{K}$ | $V_2\ (\text{L})$ | `10.0 L` | $10^{-12}$ |
| CB-02 (unidades mixtas) | $P_1 = 760\ \text{mmHg},\ V_1 = 500\ \text{mL},\ T_1 = 25\,^\circ\text{C},\ P_2 = 2\ \text{bar},\ V_2 = 0.3\ \text{L}$ | $T_2\ (^\circ\text{C})$ | `79.951406365655 °C` (`353.101406365655 K`) | $10^{-9}$ |

### Módulo 5 — Gases Ideales
| Caso | Entradas | Variable despejada | Resultado esperado | Tolerancia |
|------|----------|--------------------|--------------------|------------|
| IG-01 (CNPT) | $P = 1\ \text{atm},\ n = 1\ \text{mol},\ T = 0\,^\circ\text{C}$ | $V\ (\text{L})$ | `22.413969545014 L` | $10^{-9}$ |
| IG-02 | $n = 2\ \text{mol},\ V = 10\ \text{L},\ T = 300\ \text{K}$ | $P\ (\text{atm})$ / $P\ (\text{kPa})$ | `4.923441964858 atm` / `498.867757089194 kPa` | $10^{-9}$ |

### Módulo 6 — Ecuación de Van der Waals ($\text{CO}_2$: $a = 3.658\ \text{bar}\cdot\text{L}^2/\text{mol}^2,\ b = 0.0429\ \text{L}/\text{mol}$)
| Caso | Entradas | Variable despejada | Resultado esperado | Observaciones |
|------|----------|--------------------|--------------------|---------------|
| VDW-01 (directo $P$) | $n = 1\ \text{mol},\ V = 1.0\ \text{L},\ T = 300\ \text{K}$ | $P\ (\text{bar})$ | `22.4034228967 bar` (`22.1104593109 atm`) | Menor que ideal (`24.9434 bar`) por atracciones moleculares ($a$). |
| VDW-02 (directo $T$) | $P = 22.4034228967\ \text{bar},\ n = 1\ \text{mol},\ V = 1.0\ \text{L}$ | $T\ (\text{K})$ | `300.000000000 K` | Ida y vuelta exacta con VDW-01. |
| VDW-03 (numérico $V$, supercrítico) | $P = 50\ \text{bar},\ n = 1\ \text{mol},\ T = 350\ \text{K}$ | $V\ (\text{L})$ | `0.488232450632 L` | Raíz única real en $(nb, \infty)$ ($T > T_c \approx 303.86\ \text{K}$). |
| VDW-04 (numérico $V$, subcrítico) | $P = 45\ \text{bar},\ n = 1\ \text{mol},\ T = 280\ \text{K}$ | $V\ (\text{L})$ | Principal (gas): `0.362570830792 L`; adicionales: `0.086570380301 L` (líquido), `0.111103129592 L` (inestable) | Debe emitir advertencia explícita de región subcrítica ($T < T_c$). |
| VDW-05 (numérico $n$) | $P = 22.4034228967\ \text{bar},\ V = 1.0\ \text{L},\ T = 300\ \text{K}$ | $n\ (\text{mol})$ | `1.000000000000 mol` | Recuperación exacta con residuo $< 10^{-12}$. |
| VDW-06 (límite ideal) | $a = 0,\ b = 0,\ P = 1\ \text{atm},\ n = 1\ \text{mol},\ T = 273.15\ \text{K}$ | $V\ (\text{L})$ | `22.413969545014 L` | Debe coincidir exactamente con el modelo de gas ideal. |
| VDW-07 (error covolumen) | $V = 0.04\ \text{L} \le nb = 0.0429\ \text{L}$ | $P$ o $T$ | `PhysicalDomainException` | Impide violación de $V > nb$ y división entre cero/volumen negativo. |
