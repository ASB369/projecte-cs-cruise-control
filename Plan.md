# Plan de trabajo

> **Regla del grupo:** antes de empezar una tarea, pon tu nombre en la columna *Responsable* y haz commit/push. Cuando la acabes, márcala con ✅, anota el resultado clave y vuelve a hacer push. Así nadie repite trabajo.

## Fechas clave

| Fecha | Hito |
|---|---|
| mar 1 dic | Inicio. Etapa 1 en marcha |
| jue 3 dic | Fase 1, Etapas 1 y 2 acabadas |
| sáb 5 dic | Fase 1 completa (controlador final escogido y justificado) |
| lun 7 dic | Fase 2 acabada |
| mié 9 dic | Fase 3 acabada |
| jue 10 dic | Informe completo, scripts limpios, PPT hecho |
| **vie 11 dic, 23:59** | **ENTREGA** (ZIP con 8 archivos) |
| 15 o 22 dic | Defensa (Pecha-Kucha, 6 min 40 s) |

## Leyenda

⬜ por hacer · 🟡 en curso · ✅ hecho · 🔒 alguien está editando un `.slx` (no lo toques)

---

## Fase 1: Cruise Control (75 %)

### Etapa 1: Identificación
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| 1.1 | Ejecutar `IdentTest.m` y entender la curva de reacción | ✅ | | Escalón de 0.1 en t = 10 s |
| 1.2 | Calcular la ganancia K | ✅ | | K = 43.83 (km/h)/u, validada con la física |
| 1.3 | T y L con métodos de dos puntos (Smith, Alfaro, Bröida...) | ✅ | | T ≈ 13.7–13.9 s, L ≈ 1.19–1.24 s, τ0 ≈ 0.09 (los tres métodos coinciden) |
| 1.4 | IAE de cada modelo y gráfico superpuesto con la curva real | ✅ | | IAE: Smith 0.79, Alfaro 0.63, Bröida 1.22. Error máximo ≈ 0.11 km/h (2.5 % de Δy) en t ≈ L |
| 1.5 | Escoger el modelo y decidir si POMTM basta o hace falta SOMTM | ✅ | | **Alfaro**: G = 43.83·e^(−1.24s)/(13.69s+1). Basta un POMTM: un SOMTM (Stark, IAE 0.87; óptimo 0.43) mejora poco, porque el error residual viene de la no linealidad |
| 1.7 | Resolver τ0 < 0.1 para las reglas de sintonía | ✅ | | López, Rovira y uSORT piden τ0 ≥ 0.1 (ZN y el método de compromiso Ms no). Modelo ajustado óptimo con τ0 = 0.1: T = 13.56 s, L = 1.36 s (IAE 0.69, +8 %), solo para esas fórmulas |
| 1.6 | Exportar las figuras a `Informe/figuras/` | ✅ | | `curva_reaccion.png`, `puntos_metodos.png`, `comparacion_modelos.png`, `comparacion_somtm.png` |

### Etapa 2: Control sobre el modelo lineal
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| 2.1 | Lazo cerrado PID2GdL + modelo lineal en Simulink | ✅ | | `SysLineal_Fase1.slx` (auxiliar, no se entrega) |
| 2.2 | Sintonía PI-ZN y PID-ZN | ✅ | | PI-ZN: Kp = 0.226, Ti = 4.14 s. PID-ZN: Kp = 0.302, Ti = 2.49 s, Td = 0.62 s |
| 2.3 | Escalón unitario en la referencia + perturbación unitaria a mitad de simulación | ✅ | | Hecho con los dos. Sobreoscilación alta (73–79 %): es propia de ZN |

### Etapa 3: Control sobre el sistema no lineal
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| 3.1 | Montar `SysTrabajoCS_Fase1.slx` (Coche + PID2GdL + resta de 90 + PERFILES + EVALUACION) | ✅ | | Montado y comprobado |
| 3.2 | Pruebas PI-ZN / PID-ZN con rampas y escalones de referencia | ✅ | | Rampas: error de 0.1–0.2 km/h. Escalones: sobreoscilación ≈ 50 %. Con el escalón de 20 km/h, `u` satura en 4 |
| 3.3 | Pruebas con pendiente (subida y bajada) y viento (de cara y de espalda) | ✅ | | Desviación máxima (PI / PID): pendiente 5.5 / 3.6, viento de cara 2.4 / 1.6, de espalda 1.9 / 1.3 km/h |

### Etapa 4: Sintonía basada en modelo
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| 4.1 | Decidir el modo prioritario (servo o regulación) y justificarlo | ✅ | | **Regulación**, sin descuidar los cambios de referencia (β) |
| 4.2 | Sintonizar PI y PID con los métodos de clase (López, etc.) | ✅ | | `Etapa4_Sintonias.m`: López ITAE y uSORT2 (Ms = 2.0), PI y PID |
| 4.3 | Comparar con ZN: 4 gráficos (PI y PID × lineal y no lineal) | ✅ | | `Etapa4_Comparacion.m`, figuras `comp_*.png` |
| 4.4 | Tabla de índices (Seguimiento, Consumo, Suavidad) y compromisos | ✅ | | Más robustez: menos consumo y más suavidad, pero peor seguimiento |
| 4.5 | Ajuste manual (incluido β) y elección del controlador final | ✅ | | **PID-López con β = 0.5 y Ti +20 %** (Kp = 0.274, Ti = 3.53 s, Td = 0.52 s) |
| 4.6 | Robustez: M = 1200 kg (+20 %) y referencia a 110 km/h | ✅ | | `Etapa4_Robustez.m`: 110 km/h no afecta; 1200 kg sube la sobreoscilación del 8 al 12 % |

## Fase 2: Velocidad coordinada (10 %)
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| F2.1 | Encapsular coche + controlador (salidas: velocidad y posición; ojo con km/h → m) | ⬜ | | |
| F2.2 | `SysTrabajoCS_Fase2.slx`: 3 coches en 40 / 20 / 0 m | ⬜ | | 🔒 |
| F2.3 | Simular con `plotFleet` y analizar las distancias (posibles choques) | ⬜ | | |
| F2.4 | `TrabajoCS_Fase2.m` | ⬜ | | |

## Fase 3: Distancia de seguridad (15 %)
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| F3.1 | Identificar G1(s) (referencia de velocidad → velocidad del coche controlado); G(s) = G1(s)/s | ⬜ | | |
| F3.2 | Sintonizar el PI/PID para el proceso integrante | ⬜ | | |
| F3.3 | `SysTrabajoCS_Fase3.slx` con 2 controladores de distancia idénticos | ⬜ | | 🔒 |
| F3.4 | Ajuste manual y resultados (sin choques) | ⬜ | | |
| F3.5 | `TrabajoCS_Fase3.m` | ⬜ | | |

## Entrega final
| # | Tarea | Estado | Responsable | Resultado / notas |
|---|---|---|---|---|
| E.1 | Informe: completar las secciones y quitar todos los `\pendiente` y `\nota` | 🟡 | | Etapa 1 completa. Índices de evaluación e introducción redactados. Etapas 2–4, robustez y Fases 2–3: esbozo con lo que pide el enunciado. Faltan autores, grupo y resumen |
| E.2 | Informe: resumen, conclusiones y revisión (≤ 10 páginas) | ⬜ | | |
| E.3 | Comprobar que los 3 scripts se ejecutan desde cero | ⬜ | | |
| E.4 | PPT Pecha-Kucha (plantilla; no tocar los tiempos) | ⬜ | | |
| E.5 | ZIP con los 8 archivos y entrega | ⬜ | | |
| E.6 | Ensayar la presentación | ⬜ | | |

---

## Decisiones abiertas

- [ ] Idioma del informe: castellano (actual) o catalán
- [ ] Reparto de tareas entre los miembros
- [ ] Quién presenta cada parte del Pecha-Kucha

## Normas de colaboración (git)

1. **Antes de empezar:** `git pull`.
2. **Commits pequeños y descriptivos**, por ejemplo `Fase1: método de Smith para T y L`.
3. **Archivos `.slx`:** git no los puede fusionar. Antes de editar uno, pon 🔒 y tu nombre en la tabla y haz push. Al acabar, quita el 🔒.
4. **Informe:** cada persona edita su sección, para evitar conflictos. Usa `\pendiente{}` para lo que falte.
5. **Al acabar una tarea:** actualiza esta tabla y la sección *Estado actual* de `CLAUDE.md`.
6. **No subas** archivos generados (`.asv`, `slprj/`, `*.slxc`, archivos auxiliares de LaTeX). Ya están en el `.gitignore`.
