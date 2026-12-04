# CLAUDE.md

Contexto del proyecto para Claude Code. También es útil para cualquier miembro del grupo.
**Mantener actualizado**: al acabar cada paso, actualiza las secciones *Registro de resultados* y *Estado actual*.

## Qué es este proyecto

Proyecto de la asignatura Control de Sistemes (UAB, curso 2026/27): cruise control de un coche en MATLAB/Simulink y flota de 3 vehículos líder-seguidor con distancia de seguridad de 20 m.
- Enunciados: `Material i enunciats/`
- Resumen y entregables: `README.md`
- Plan de trabajo y reparto: `Plan.md`

## Forma de trabajar con Claude (IMPORTANTE)

- **Los alumnos quieren hacer el proyecto ellos mismos.** Claude explica, guía, propone el siguiente paso y revisa los resultados.
  - **No** da directamente los valores finales (K, T, L, sintonías, controlador final).
  - **No** escribe la solución completa, salvo que se lo pidan de forma explícita.
  - Sí puede dar código de apoyo (lectura de datos, gráficos, utilidades) y resolver **un** ejemplo para que el resto lo hagan ellos.
- **Idioma:** español.
- **Fórmulas en la terminal: en texto plano** dentro de bloques de código (por ejemplo, `K = Δy / Δu`). El LaTeX no se renderiza en la terminal. En el informe sí se usa LaTeX.
- **Después de cada avance:**
  1. Añadir al informe (`Informe/main.tex`) las explicaciones, deducciones y resultados en la sección que toque, marcando lo que falta con `\pendiente{}`.
  2. Marcar la tarea en `Plan.md`.
  3. Actualizar este archivo (registro de resultados y estado actual).
  4. Compilar el informe (`cd Informe && latexmk -pdf main.tex`) para comprobar que no se rompe.

## Convenciones técnicas

- **Punto de operación:** 90 km/h (25 m/s), obturador u0 = 0, viento 0, pendiente 0.
- **Variables incrementales:** el controlador trabaja en incrementos; el bloque `Coche` da velocidad absoluta. Hay que restar 90 a la salida antes del PID. La referencia de `PERFILES` ya es incremental (por eso `plotCar` dibuja `90 + vr`).
- **Unidades reales del bloque `Coche`** (comprobado en el XML de `CS_Library.slx`): viento en **km/h**, pendiente en **grados**, salida en **km/h**. El enunciado dice m/s y rad, pero es una errata: el bloque convierte internamente.
- **Etiquetas To/From** (tienen que coincidir exactamente, mayúsculas incluidas):
  - Fase 1: `Vel_Ref`, `Vel_Coche`, `Control`
  - Fases 2 y 3: `Vel_ref`, `p1..p3`, `v1..v3`
- **Nombres de los entregables:** `TrabajoCS_FaseX.m` y `SysTrabajoCS_FaseX.slx`. El enunciado pone `.xls`, pero es una errata.
- **Parámetros** (`Kp`, `Ti`, `Td`, `beta`, `M`...) como variables definidas desde el script, nunca como números fijos en las máscaras.
- `plotCar.m` y `plotFleet.m` necesitan la variable `tf` en el workspace y usan `ans.*`. Por eso se llama a `sim(...)` sin variable de salida.
- Simulink usa **paso variable**: hay que seleccionar las muestras por tiempo (`t >= ...`), nunca por índice.
- Los `.slx` son **binarios** y git no los puede fusionar. Solo una persona edita cada `.slx` a la vez (ver `Plan.md`).
- **El repositorio es público.** No se suben PDFs ni el material del profesor que no sea código o modelos (enunciados, `.doc`, `.pptx`): todo eso está en el `.gitignore`. Las figuras del informe se exportan en **PNG** (`exportgraphics(gcf, 'Informe/figuras/nombre.png', 'Resolution', 300)`).

## Parámetros internos del modelo `Coche` (solo para verificar)

Extraídos de `CS_Library.slx`. **No** se usan para identificar el modelo: la identificación se hace a partir de los datos, que es lo que se evalúa. Sirven para comprobar si los resultados tienen sentido.

- Actuador: `743/(s+1)`, seguido de un retardo de transporte de 0.29 s y una saturación de ±3000 N (sobre la fuerza)
- Fuerza en el punto de operación: constante de 743.8 N
- Rozamiento aerodinámico: `1.19·(v + v_viento)²` (v en m/s)
- Pendiente: `M·9.8·sin(θ)`
- Masa efectiva en la dinámica: `0.85·M`, con M = 1000 kg por defecto
- La librería está guardada con MATLAB R2025a. En local hay R2026a instalado.

## Registro de resultados

| Fecha | Resultado | Valor | Notas |
|---|---|---|---|
| 2026-12-01 | Ganancia estática K (escalón Δu = 0.1 en t = 10 s) | **K = 43.83 (km/h)/u** | y_ini = 90.0008, y_fin = 94.3839 (media de t ≥ 95 s). Validada con la física: Δy teórico = 4.39 km/h |
| 2026-12-01 | Deducción: K linealizada en v0 | K(v0) = 3.6·743/(2·1.19·v0) | 44.95 a 90 km/h, 36.8 a 110 km/h (−18 %). La masa no afecta a K; T_mec es proporcional a M |
| 2026-12-01 | T y L, método de Smith (28.3/63.2 %) | T = 13.78 s, L = 1.20 s, τ0 = 0.087 | t28.3 = 5.79 s, t63.2 = 14.98 s (desde el escalón) |
| 2026-12-01 | T y L, método de Alfaro (25/75 %) | T = 13.69 s, L = 1.24 s, τ0 = 0.091 | t25 = 5.18 s, t75 = 20.23 s |
| 2026-12-01 | T y L, método de Bröida (28/40 %) | T = 13.88 s, L = 1.19 s, τ0 = 0.086 | t28 = 5.74 s, t40 = 8.26 s |
| 2026-12-01 | Deducción: interpretación física | T ≈ T_mec ≈ 14 s; L ≈ 1 s (actuador) + 0.29 s (retardo) | Los tres métodos coinciden, así que la respuesta es casi un POMTM |
| 2026-12-01 | Deducción: τ0 ≈ 0.09 | Fácil de controlar | Pero está por debajo del mínimo (≈ 0.1) de algunas reglas de sintonía: habrá que ajustar T/L a mano o escoger métodos sin esa restricción |
| 2026-12-02 | IAE de los modelos POMTM (respuesta analítica, `trapz` sobre la malla de Simulink) | Smith 0.79 · **Alfaro 0.63** · Bröida 1.22 | Con una malla uniforme de 1 ms: 0.78 / 0.65 / 1.16 (el orden no cambia). La fórmula analítica coincide con `lsim` de K·e^(−Ls)/(Ts+1) (diferencia < 2e-4 km/h) |
| 2026-12-02 | Deducción: forma del error | Pico ≈ 0.11 km/h (2.5 % de Δy) en t ≈ L, positivo | El POMTM cambia el arranque suave del polo del actuador por un retardo puro. Bröida extrapola la cola (T más grande), así que tiene un error persistente desde t ≈ 10 s |
| 2026-12-02 | **Modelo escogido: Alfaro** | G(s) = 43.83·e^(−1.24s)/(13.69s+1) | IAE más bajo (6 % por encima del POMTM óptimo, 0.60), puntos repartidos por toda la curva y el τ0 más alto (0.091) |
| 2026-12-02 | SOMTM (Stark 15/45/75 %) frente a POMTM | Stark: ζ = 2.09, T1 = 13.64, T2 = 0.89, L = 0.21, IAE = 0.87. SOMTM óptimo: IAE = 0.43 | El SOMTM recupera la física (masa, actuador, retardo puro) y baja el error máximo de 0.1 a 0.03 km/h, pero el IAE casi no mejora: el error residual de la cola (≈ 0.007 km/h durante 70 s) es igual en los dos modelos y se debe a la no linealidad. **Conclusión: basta un POMTM** |
| 2026-12-02 | Índices de evaluación (sacados del XML de `EVALUACION COCHE/FLOTA`) | Seguimiento = ∫\|vr − (v−90)\| dt; Consumo = ∫\|u\| dt; Suavidad = ∫\|dv/dt\| dt | Flota: Ev. distancia = Σ∫\|dseg − (p_{i−1} − p_i)\| dt; Ev. velocidad = Σ∫\|(90+vr) − v_i\| dt |
| 2026-12-02 | Rango de τ0 de las reglas de sintonía (`ReglesSintoniaPID.pdf`) | López 0.1–1.0 (regulación) · Rovira 0.1–1.0 (servo) · compromiso Ms 0.05–2.0 · uSORT1/2 0.1–2.0 · ZN sin rango | Con el SOMTM, τ0 ≈ 0.015: fuera de todos los rangos (otro argumento a favor del POMTM). uSORT2 es el único que da β |
| 2026-12-02 | **Modelo ajustado a τ0 = 0.1** (POMTM de IAE mínimo con L = 0.1·T) | G_τ(s) = 43.83·e^(−1.36s)/(13.56s+1), IAE = 0.69 (+8 %) | Subir solo L: IAE 1.18; bajar solo T: IAE 5.13. G_τ solo para López, Rovira y uSORT; el modelo de Alfaro, para ZN, el método de compromiso y las simulaciones |
| 2026-12-03 | **PI-ZN sobre el modelo lineal** | Kp = 0.226, Ti = 4.14 s | Referencia: sobreoscilación 73 %, ts (2 %) = 18.7 s. Perturbación unitaria: desviación máxima 5.4 km/h, recuperación (±0.02 km/h) en 25.3 s |
| 2026-12-03 | **PID-ZN sobre el modelo lineal** | Kp = 0.302, Ti = 2.49 s, Td = 0.62 s | Sobreoscilación 79 %, ts = 12.5 s. Perturbación: desviación 4.1 km/h, recuperación en 17.2 s |
| 2026-12-03 | Deducción: límite de la desviación ante perturbación | K·(1 − e^(−L/T)) = 3.8 km/h | Lo impone el retardo: ninguna sintonía puede bajar de ahí. β solo afecta a la referencia. Un paso máximo 10 veces menor (0.005 s) no cambia los picos |
| 2026-12-03 | **PI-ZN y PID-ZN sobre el coche no lineal** (perfil de velocidad, 800 s) | PI: Seguimiento 170.7, Consumo 192.2, Suavidad 131.1 · PID: 165.9, 192.6, 132.9 | Sin viento ni pendiente, paso máximo 0.05 s |
| 2026-12-03 | Deducción: rampas, escalones y saturación (coche no lineal, ZN) | Error en rampa 0.2 (PI) y 0.1 (PID) km/h; sobreoscilación ≈ 50 %; `u` satura en ±4 unos 2 s con el escalón de 20 km/h | La sobreoscilación viene sobre todo de la sintonía, no del retardo: un PI más suave la baja al 5 %, pero el error en rampa sube a 1.5 km/h |
| 2026-12-03 | **Perturbaciones sobre el coche no lineal** (desviación máxima, PI-ZN / PID-ZN) | Pendiente ±5°: 5.5 / 3.6 · viento de cara: 2.4 / 1.6 · de espalda: 1.9 / 1.3 km/h | Siempre vuelve a 90 km/h (acción integral). La pendiente (≈ 850 N) pesa más que el viento (≈ 370 y 290 N) |
| 2026-12-04 | **Sintonías basadas en modelo** (Kp / Ti / Td / β) | PI-López 0.186 / 4.20 / 0 / 1 · PID-López 0.274 / 2.94 / 0.52 / 1 · PI-uSORT2 0.135 / 4.93 / 0 / 0.90 · PID-uSORT2 0.164 / 3.05 / 0.77 / 0.50 | Calculadas con G_τ en `Etapa4_Sintonias.m` |
| 2026-12-04 | **Sensibilidad máxima Ms** (con G_τ) | PI / PID: ZN 4.5 / 5.0 · López 3.0 / 3.4 · uSORT2 2.0 / 2.0 | Cuanto más alto, menos robusto. uSORT2 cumple su objetivo de diseño (2.0) |
| 2026-12-04 | **Modelo lineal, sobreoscilación y desviación ante perturbación** | PI: ZN 73 % y 5.4 · López 56 % y 5.8 · uSORT2 25 % y 6.5 km/h. PID: ZN 79 % y 4.1 · López 66 % y 4.2 · uSORT2 19 % y 4.6 km/h | Más robustez = menos sobreoscilación, pero más desviación. Tiempos en la tabla `tab:sint_lineal` del informe |
| 2026-12-04 | **Índices sobre el coche no lineal** (Seguimiento / Consumo / Suavidad / desviación en bajada de 5°) | PI-López 178 / 188 / 122 / 6.0 · PI-uSORT2 213 / 180 / 102 / 7.1 · PID-López 162 / 190 / 125 / 4.0 · PID-uSORT2 258 / 179 / 103 / 5.1 | Los de ZN coinciden con la Etapa 3 |
| 2026-12-04 | Deducción: efecto de β | PID-López con β = 0.5: sobreoscilación 66 → 15 %, índices 185 / 180 / 96 | Mejora al PID-uSORT2 en casi todo menos en robustez (Ms 3.4 frente a 2.0). β no cambia Ms ni la respuesta a perturbaciones |
| 2026-12-04 | **Barrido de β sobre el coche no lineal** (β = 0.5: sobreoscilación / Seguimiento / Suavidad) | PI-López 8 % / 229 / 91 · PID-López 16 % / 185 / 96 · PI-uSORT2 4 % / 279 / 85 · PID-uSORT2 21 % / 257 / 103 | Sobreoscilación del escalón de 80 a 100 km/h. Tabla completa al ejecutar `Etapa4_Beta.m` |
| 2026-12-04 | **Controlador final de la Fase 1** (decisión de los alumnos) | **PID-López, β = 0.35 y Ti +20 %**: Kp = 0.274, Ti = 3.53 s, Td = 0.52 s | Con todos los perfiles a la vez: Seguimiento 266.6, Consumo 266.7, Suavidad 109.5 |
| 2026-12-04 | **Robustez del controlador final** (sobreoscilación / ts / desviación en bajada de 5°) | Nominal 4 % / 8.9 s / 4.0 · 110 km/h 4 % / 8.8 s / 4.0 · 1200 kg 8 % / 10.8 s / 4.6 km/h | La velocidad no afecta porque K/T no depende de v0; la masa baja K/T un 17 %. El PID-uSORT2 va peor en todos los casos |
| 2026-12-04 | **Subir Ti o Kp un 20 %** (sobreoscilación con 1000 / 1200 kg, Ms) | Sin cambios 12 / 16 %, 3.4 · Ti +20 % 4 / 8 %, 3.4 · Ti +40 % 0 / 3 %, 3.4 · Kp +20 % 8 / 13 %, 6.1 | Idea de los alumnos (subir Ti): mejor que subir Kp. La desviación con la pendiente casi no cambia |
| 2026-12-04 | Deducción: coste de subir Ti un 20 % (β = 0.35) | Seguimiento 207 → 219, retraso en rampa 1.10 → 1.32 km/h, ITAE de la perturbación en el modelo lineal 43.6 → 51.3 | Con β = 0.5 y Ti +20 %: Seguimiento 189, retraso 1.05, sobreoscilación 8 %, Suavidad 88 (propuesto a los alumnos, sin decidir) |

## Estado actual

- ✅ Fase 1, Etapa 1, paso 1: curva de reacción con `IdentTest.m`
- ✅ Fase 1, Etapa 1, paso 2: ganancia K (en `TrabajoCS_Fase1.m`, sección 1)
- ✅ Fase 1, Etapa 1, paso 3: T y L con Smith, Alfaro y Bröida, más un gráfico con los puntos de los tres métodos en colores distintos (en `TrabajoCS_Fase1.m`)
- ✅ Figuras `curva_reaccion.png` y `puntos_metodos.png` en `Informe/figuras/`, ya incluidas en el informe (Fig. 1 y Fig. 2)
- Para regenerar las figuras: ejecuta `TrabajoCS_Fase1`, pon `theme(fig,'light')` y luego `exportgraphics(fig, 'Informe/figuras/xxx.png', 'Resolution', 300)`.
- ✅ Fase 1, Etapa 1, paso 4: IAE de los tres modelos y figura `comparacion_modelos.png` (Fig. 3 del informe). El gráfico está en `TrabajoCS_Fase1.m` (`fig_modelos`)
- ✅ Informe: esbozo de las Etapas 2–4 y de la robustez con lo que pide `Enunciat_DetallsFASE1.pdf` (`\pendiente{}` con las preguntas que hay que responder)
- ✅ Fase 1, Etapa 1, paso 5: modelo de Alfaro escogido y comparación con un SOMTM (Stark y óptimo); figura `comparacion_somtm.png`.
- ✅ Fase 1, Etapa 1, paso 7: τ0 < 0.1 resuelto con el modelo ajustado G_τ (sección en `TrabajoCS_Fase1.m` e informe, Tablas V y VI). **Etapa 1 acabada.**
- ✅ Informe: índices de evaluación, párrafo final de la introducción y etiquetas `sec:*`. Quedan en `\pendiente{}` los autores, el grupo, el resumen y todo lo que depende de simulaciones de las Etapas 2–4 y de las Fases 2–3.
- Apuntes de la asignatura en la carpeta padre `Control/` (fuera del repo): `ReglesSintoniaPID.pdf` (ZN, López, Rovira, compromiso Ms, uSORT), `ControladorsPID.pdf`, `IdentificacioDeSistemes.pdf` (Stark, 123c). Las tablas son imágenes: hay que renderizar las páginas para leerlas. **Falta** el artículo de sintonía para procesos integrantes (Fase 3), que está en el "material complementario" del Campus Virtual.
- ⚠️ El informe tiene un máximo de 10 páginas (enunciado, apartado 6) y ya ocupa 7 con solo la Etapa 1 completa. **Decisión del grupo: no se recorta nada hasta el informe final.** Entonces se decidirá qué se reduce y cómo.
- ✅ Fase 1, Etapa 2: PI-ZN y PID-ZN sobre el modelo lineal con `SysLineal_Fase1.slx` y `Etapa2_Lineal.m` (auxiliares, no se entregan). Faltan las figuras finales, que se harán en la Etapa 4 con todas las sintonías superpuestas.
- ✅ Fase 1, Etapa 3, tarea 3.1: `SysTrabajoCS_Fase1.slx` montado y comprobado. `Etapa3_NoLineal.m` (auxiliar) simula el PI-ZN y el PID-ZN y dibuja la velocidad y `u`.
- ✅ Fase 1, Etapa 3, tarea 3.2: respuesta a rampas y escalones analizada (informe incluido).
- ✅ Fase 1, Etapa 3, tarea 3.3: pendiente y viento. **Etapa 3 acabada.**
- ✅ Fase 1, Etapa 4, tarea 4.1: se prioriza la **regulación** (decisión de los alumnos); el seguimiento se suaviza después con β.
- ✅ Fase 1, Etapa 4, tarea 4.2: López ITAE y uSORT2 (PI y PID). El PID-López lo hicieron los alumnos; los dos uSORT2, Claude, a petición suya.
- ✅ Fase 1, Etapa 4, tareas 4.3 y 4.4: `Etapa4_Comparacion.m` (auxiliar) hace los 4 gráficos y la tabla de índices. Con `exportar = true` guarda las figuras del informe.
- ✅ Fase 1, Etapa 4, tareas 4.5 y 4.6: controlador final elegido y robustez simulada (`Etapa4_Beta.m` y `Etapa4_Robustez.m`, auxiliares). `TrabajoCS_Fase1.m` ya simula el controlador final con `plotCar`.
- ✅ **Fase 1 acabada** (2026-12-04). Opcional: subir β a 0.5 en el controlador final.
- ⏭️ **Siguiente:** Fase 2, tarea F2.1 (encapsular el coche con su controlador).

## Trampas encontradas

- `IdentTest.m` empieza con `close; clear;`: borra todas las variables definidas antes de llamarlo. Hay que llamarlo al principio del script.
- MATLAB R2026a usa el **tema oscuro** por defecto. Antes de exportar figuras para el informe hay que hacer `theme(fig, 'light')`.
- LaTeX con `babel` en español: **no** se puede poner `\%` dentro del modo matemático `\( \)`, porque da el error "Incompatible glue units". Hay que escribir `25\,\%` en modo texto.
- El IAE depende un poco de la malla: Simulink da pocas muestras alrededor de t = L, donde el POMTM tiene el codo. Para comparar métodos, usad siempre la misma malla.
- Comparar con el modelo por código (fórmula analítica o `lsim`) es equivalente al bloque Transfer Fcn + Transport Delay que propone el enunciado. No hace falta montarlo en Simulink.
- El método de Stark (SOMTM) está mal condicionado con estos datos: x = (t45−t15)/(t75−t15) = 0.3585 queda muy cerca del polo de la fórmula de ζ (0.356). Un error pequeño en los instantes cambia mucho ζ.
- `PID2GdL`: la entrada de arriba es `r` y la de abajo es `y`. Si se cruzan, la realimentación pasa a ser positiva. Admite `Td = 0`.
- `ReglesSintoniaPID.pdf`: la tabla de ZN en lazo abierto es la de la diapositiva 16; la de la 12 es para lazo cerrado.
- **Pendiente en `PERFILES`:** sale en radianes (5·π/180), pero `Coche` la espera en grados. Sin convertir, la velocidad solo cambia 0.06 km/h. Hay que poner una ganancia de `180/pi` entre el perfil y `Coche` (con ella, el PID-ZN se desvía unos 3.6 km/h).
- `PERFILES` solo trae bajada (−5°, de 350 a 400 s) y viento de cara (+20 km/h, de 100 a 150 s). Para probar subida y viento de espalda hay que cambiar el signo con una ganancia.
- Etapa 3: con el paso máximo en `auto`, alguna simulación de 800 s genera más de 200 000 muestras y va muy lenta. Poned 0.05 s.
- `SysTrabajoCS_Fase1.slx` tiene que partir de un modelo **nuevo**, no de una copia de `SysIdentTest.slx`: ese tiene desactivado *Single simulation output* y `plotCar` fallaría al buscar `ans.v`.
- `plotCar` hace `hold on` y `clc`: abrid una `figure` nueva antes de cada simulación, y lo que se imprima antes se borra.
