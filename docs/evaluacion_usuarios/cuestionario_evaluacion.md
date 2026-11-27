# Instrumento de Evaluación de Usabilidad y Utilidad Académica — Gas Laws Studio

**Institución:** Universidad Veracruzana — Facultad de Ciencias Químicas  
**Muestra objetivo:** Mínimo **15 estudiantes universitarios** seleccionados de manera aleatoria.  
**Formato sugerido de aplicación:** Formulario digital (Microsoft Forms o Google Forms), anónimo y con tiempo estimado de respuesta de 5 a 7 minutos tras probar los seis módulos de la aplicación Android.

---

## A. Protocolo de aplicación (muestreo aleatorio)
1. Instalar el archivo `app-release.apk` en dispositivos Android de prueba o del participante (previa autorización voluntaria).
2. Seleccionar aleatoriamente al menos **15 estudiantes** de la Facultad de Ciencias Químicas.
3. Solicitar a cada estudiante completar al menos **tres tareas guiadas** antes de responder:
   - **Tarea 1:** Resolver un ejercicio de **Ley de Boyle** o **Ley de Charles** usando temperaturas en `°C` y revisar el procedimiento paso a paso.
   - **Tarea 2:** Resolver un problema de **Gases Ideales** cambiando las unidades de presión (`atm` $\leftrightarrow$ `kPa`) para observar el cambio en la constante $R$.
   - **Tarea 3:** Resolver el volumen $V$ de un gas real (ej. $\text{CO}_2$) en **Van der Waals** usando la biblioteca de gases y probar una entrada inválida (ej. $-273.15\,^\circ\text{C}$ o volumen menor que $n\cdot b$) para verificar los mensajes de validación.
4. Capturar las respuestas reales en `plantilla_resultados_15_estudiantes.csv` sin almacenar datos personales sensibles (nombre, correo o matrícula), manteniendo únicamente un identificador anónimo (`E01`–`E15`).
5. Ejecutar `python3 docs/evaluacion_usuarios/analizar_encuestas.py` para generar tablas, gráficas y reporte estadístico real.

---

## B. Secciones y preguntas del cuestionario digital

### Sección 1. Contexto general (no sensible)
- **ID de registro anónimo:** `E01` ... `E15`
- **Semestre actual:** (texto/número)
- **Programa educativo / carrera:** (ej. Ingeniería Química, Química Farmacéutica Biológica, etc.)
- **Dispositivo Android utilizado (marca/gama aproximada):** (opcional)

### Sección 2. Evaluación en escala Likert (1 a 5)
*Instrucciones:* Selecciona una opción del **1 al 5**, donde:  
**1** = Totalmente en desacuerdo · **2** = En desacuerdo · **3** = Neutral · **4** = De acuerdo · **5** = Totalmente de acuerdo.

| Código | Dimensión | Afirmación a evaluar |
|--------|-----------|----------------------|
| **FU1** | Facilidad de uso | La navegación desde la pantalla de bienvenida y el menú principal hacia las seis leyes resulta intuitiva sin requerir instrucciones previas. |
| **FU2** | Facilidad de uso | Es sencillo ingresar datos, dejar vacía la incógnita a despejar, cambiar unidades y limpiar el formulario para un nuevo cálculo. |
| **DI1** | Diseño de interfaz | El diseño visual (colores, tipografía, tarjetas y jerarquía) es limpio, legible y acorde con una aplicación científica. |
| **DI2** | Diseño de interfaz | La pantalla se adapta correctamente a mi dispositivo sin textos cortados ni saturación de elementos. |
| **CL1** | Comprensión de las leyes | La breve explicación inicial y la fórmula destacada ayudan a recordar qué variables participan y cuáles permanecen constantes. |
| **CL2** | Comprensión de las leyes | El procedimiento dinámico paso a paso (incluyendo conversiones a Kelvin y método numérico en Van der Waals) facilita comprender cómo se obtuvo el resultado. |
| **FC1** | Funcionamiento de cálculos | Los resultados obtenidos (despejes, unidades y manejo de errores como cero absoluto o $V \le nb$) son claros y confiables. |
| **FC2** | Funcionamiento de cálculos | La biblioteca de gases reales y el modo manual de constantes $a, b$ en la ecuación de Van der Waals funcionan correctamente y son útiles. |
| **VR1** | Velocidad y rendimiento | La aplicación responde de forma fluida y entrega los resultados (incluyendo el cálculo numérico de Van der Waals) sin bloqueos ni demoras perceptibles. |
| **VR2** | Velocidad y rendimiento | La aplicación se mantuvo estable durante toda la prueba sin cierres inesperados ni botones inactivos. |
| **UA1** | Utilidad académica | La aplicación resulta útil como herramienta de apoyo para estudiar, verificar tareas o realizar prácticas de Fisicoquímica / Termodinámica. |
| **UA2** | Utilidad académica | Recomendaría esta aplicación a otros estudiantes de la Facultad de Ciencias Químicas. |

### Sección 3. Retroalimentación cualitativa (preguntas abiertas)
1. **COM_POSITIVO:** ¿Qué aspecto de la aplicación te resultó más útil o mejor diseñado?
2. **COM_MEJORA:** ¿Encontraste alguna dificultad, error o aspecto confuso durante el uso?
3. **SUGERENCIAS:** ¿Qué funcionalidad o mejora adicional te gustaría ver en una futura versión?
