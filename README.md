# Projecte CS: Cruise Control y flota de vehículos

Proyecto de la asignatura **Control de Sistemes** (4º Telecos, curso 2026/2027).

Se diseña el **control de velocidad de crucero** de un coche en MATLAB/Simulink y, a partir de él, una **flota de 3 vehículos** (líder-seguidor) que circula a velocidad coordinada manteniendo una **distancia de seguridad de 20 m**.

| Fase | Contenido | Peso |
|---|---|---|
| **1. Cruise Control** | Identificación del modelo lineal del coche a 90 km/h y diseño/sintonía de un PI/PID | 75 % |
| **2. Velocidad coordinada** | Flota de 3 coches; cada uno sigue la velocidad del de delante | 10 % |
| **3. Distancia de seguridad** | Segundo lazo de control que mantiene 20 m entre coches | 15 % |

📅 **Entrega:** 11 de diciembre de 2026, 23:59. 📅 **Defensa:** 15 o 22 de diciembre.

---

## Documentos del repositorio

| Archivo | Para qué sirve |
|---|---|
| [`Plan.md`](Plan.md) | **Plan de trabajo y reparto de tareas.** Antes de empezar a trabajar, consúltalo; cuando acabes algo, actualízalo. |
| [`CLAUDE.md`](CLAUDE.md) | Contexto del proyecto para Claude Code: convenciones, resultados obtenidos y estado actual. También es útil para las personas. |
| [`Informe/`](Informe/) | Informe en LaTeX con el formato de la plantilla (IEEE Access). |

## Estructura

```
Projecte CS/
├── README.md, CLAUDE.md, Plan.md
├── TrabajoCS_Fase1.m          ← script de la Fase 1 (entregable)
├── TrabajoCS_Fase2.m          ← (por hacer)
├── TrabajoCS_Fase3.m          ← (por hacer)
├── SysTrabajoCS_FaseX.slx     ← modelos Simulink de cada fase (por hacer)
├── CS_Library.slx             ← librería del profesor (bloques Coche, PID2GdL, PERFILES, EVALUACION)
├── SysIdentTest.slx, IdentTest.m   ← experimento de identificación (profesor)
├── plotCar.m, plotFleet.m     ← scripts de gráficos e índices (profesor)
├── Informe/
│   ├── main.tex               ← informe
│   ├── ieeeaccess-cs.sty      ← estilo que imita la plantilla
│   └── figuras/               ← figuras exportadas desde MATLAB (PNG)
└── Material i enunciats/      ← NO está en el repo (ver abajo)
```

> **Material del profesor:** los enunciados (PDF), la plantilla del informe (`.doc`) y la del PPT (`.pptx`) **no se suben al repositorio**. Descárgalos del Campus Virtual y ponlos en una carpeta `Material i enunciats/` en la raíz, que ya está en el `.gitignore`. Los modelos y scripts del profesor que se usan (`CS_Library.slx`, `SysIdentTest.slx`, `IdentTest.m`, `plotCar.m`, `plotFleet.m`) sí están en la raíz.
>
> En el repo no se sube **ningún PDF** (tampoco el del informe): cada uno compila el informe en local. Las figuras van en **PNG**.

## Requisitos

- **MATLAB + Simulink.** La librería del profesor está guardada con R2025a, así que hace falta R2025a o posterior.
- **LaTeX** para el informe: MiKTeX o TeX Live con `latexmk`. También se puede subir la carpeta `Informe/` a Overleaf.

## Cómo ejecutar

1. En MATLAB, pon como *Current Folder* la raíz del repositorio. Si no, los modelos no encuentran `CS_Library.slx`.
2. Ejecuta el script de la fase que te interese, por ejemplo `TrabajoCS_Fase1`.

Para compilar el informe:

```bash
cd Informe
latexmk -pdf main.tex
```

En el informe, `\pendiente{...}` (en rojo) marca lo que falta y `\nota{...}` (en naranja) son comentarios internos. Los dos tienen que desaparecer de la versión final.

## Entregables (ZIP con 8 archivos)

1. Informe en PDF (máximo 10 páginas, con la plantilla)
2. `TrabajoCS_Fase1.m`, `TrabajoCS_Fase2.m`, `TrabajoCS_Fase3.m`
3. `SysTrabajoCS_Fase1.slx`, `SysTrabajoCS_Fase2.slx`, `SysTrabajoCS_Fase3.slx`, con estas etiquetas To/From:
   - Fase 1: `Vel_Ref`, `Vel_Coche`, `Control`
   - Fases 2 y 3: `Vel_ref`, `p1`, `p2`, `p3`, `v1`, `v2`, `v3`
   - Todas: etiquetas From para los perfiles de velocidad, viento y pendiente
4. Presentación PPT en formato Pecha-Kucha (20 diapositivas × 20 s), con la plantilla

## Equipo

- _Nombre 1_
- _Nombre 2_
- _Nombre 3_
