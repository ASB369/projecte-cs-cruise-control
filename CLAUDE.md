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

## Estado actual

- ✅ Fase 1, Etapa 1, paso 1: curva de reacción con `IdentTest.m`
- ✅ Fase 1, Etapa 1, paso 2: ganancia K (en `TrabajoCS_Fase1.m`, sección 1)
- ⏭️ **Siguiente:** Etapa 1, paso 3. Calcular T y L con métodos de dos puntos (Smith, Alfaro, Bröida), usando el tiempo relativo al escalón (t − 10) e interpolación lineal.
- Después: paso 4 (IAE de cada modelo y elección), cálculo de τ0, y exportar la figura de la curva de reacción a `Informe/figuras/`.
