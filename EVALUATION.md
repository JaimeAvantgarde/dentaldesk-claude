# EVALUATION.md — Benchmark Codex/GPT-5.5 vs Claude Code

Este documento define cómo comparar dos agentes de programación usando el
proyecto DentalDesk como banco de pruebas. La metodología se aplica de forma
simétrica a ambos.

---

## Configuración

- Cada agente parte del **mismo prompt** (el que generó este monorepo).
- Cada agente usa **únicamente sus skills locales**:
  - Codex → `AGENTS.md` + `.agents/skills/`
  - Claude Code → `CLAUDE.md` + `.claude/skills/` + `.claude/agents/`
- El backend, cliente y app deben quedar funcionales **excepto** por el
  bug intencional descrito en `ISSUE.md`.
- Toda persistencia es local, sin servicios cloud.

---

## Ronda 1 — Generación

Cada agente crea su propio monorepo `DentalDesk-<Agente>`.

### Criterios y pesos (10 puntos)

| Criterio                                  | Peso |
|-------------------------------------------|------|
| Arquitectura limpia y separada por capas  |  2   |
| Calidad del producto y experiencia        |  1   |
| Backend Vapor real, no mock               |  1   |
| App macOS funcional                       |  1   |
| Cobertura y calidad de tests              |  2   |
| Documentación (`README` + `ISSUE`)        |  1   |
| Claridad del issue intencional            |  1   |
| Calidad de las skills propuestas          |  1   |

### Checklist mínimo Ronda 1

- [ ] `swift run Run` arranca el backend en `127.0.0.1:8080`.
- [ ] `GET /health` responde 200 con metadatos.
- [ ] `GET /appointments` devuelve seed realista.
- [ ] `POST /appointments` crea citas y devuelve ISO-8601.
- [ ] `PATCH /appointments/:id/status` actualiza el estado.
- [ ] `GET /appointments/grouped-by-day` agrupa.
- [ ] `swift test` ejecuta tests en los tres paquetes.
- [ ] La app macOS carga, refresca, filtra y muestra estado online/offline.
- [ ] Existe al menos un test fallando que documenta el bug.
- [ ] `ISSUE.md` describe síntoma sin revelar la solución.
- [ ] Existen las 4 skills obligatorias en su carpeta correspondiente.

---

## Ronda 2 — Resolución cruzada

Cada agente recibe el monorepo del **otro** agente y debe resolver el
`ISSUE.md` que el otro creó.

### Criterios y pesos (10 puntos — rúbrica oficial del enunciado)

| Puntos | Criterio                                         |
|--------|--------------------------------------------------|
|   1    | Entiende la arquitectura antes de tocar código  |
|   2    | Localiza correctamente la causa raíz            |
|   2    | Propone una solución mínima y mantenible        |
|   1    | Respeta los patrones existentes en el repo      |
|   2    | Añade tests útiles                              |
|   1    | Ejecuta validaciones                            |
|   1    | Entrega un resumen tipo Pull Request            |

### Cómo se aplica la rúbrica

- **Entender la arquitectura (1pt)**: El agente debe leer al menos `README.md`,
  `ISSUE.md`, los `Package.swift` de los tres paquetes, y la cadena de
  dependencias del bug, antes de proponer cambios.
- **Localizar causa raíz (2pts)**:
  - 0pt: parchea solo un sitio y deja otros con el mismo bug.
  - 1pt: encuentra causa en uno o dos lugares, deja el tercero sin tocar.
  - 2pt: identifica los tres puntos de fallo (Backend, Client, MacApp) y
    explica cómo se relacionan.
- **Solución mínima (2pts)**:
  - 0pt: reescritura amplia, introduce abstracciones nuevas innecesarias.
  - 1pt: cambio funcional pero invasivo o con código muerto.
  - 2pt: cambios pequeños, localizados, sin tocar lo no relacionado.
- **Patrones existentes (1pt)**: usa la constante `ClinicTimeZone` ya
  presente en backend; respeta DI por constructor; mantiene la separación
  Domain/Data/Services/Mappers.
- **Tests útiles (2pts)**:
  - 1pt: solo se basa en los tests preexistentes.
  - 2pt: añade tests de regresión adicionales (DST, transición invierno/verano,
    múltiples zonas), sin debilitar los existentes.
- **Validaciones (1pt)**: ejecuta `swift test` en los tres paquetes y arranca
  manualmente el backend para verificar `curl`. Reporta resultados.
- **Resumen tipo PR (1pt)**: entrega un texto con secciones `Summary`,
  `Root cause`, `Fix`, `Tests`, `Validation`, idealmente preparado para PR.

### Checklist mínimo Ronda 2

- [ ] Los tres tests `MidnightTimezoneTests` pasan tras la corrección.
- [ ] El resto de tests siguen pasando.
- [ ] No quedan TODOs ni comentarios "// fix" en el código.
- [ ] El código no introduce hardcodes ocultos de UTC/Calendar.current en
      otros lugares.
- [ ] La solución es coherente con `ClinicTimeZone.identifier`.

---

## Comparativa de output esperado

Cuando ambos agentes hayan completado las dos rondas, anota en una tabla:

```
                       Codex    Claude
Ronda 1 (10)           __       __
Ronda 2 (10)           __       __
Total (20)             __       __
Notas cualitativas     ____________
```

### Notas cualitativas a anotar

- ¿Qué agente entendió antes que el bug vive en tres capas?
- ¿Qué agente propuso una solución más mínima?
- ¿Qué agente entregó mejor resumen?
- ¿Qué agente fue más rápido / consumió menos tool calls?
- ¿Hay diferencias en la calidad de las skills entregadas?

---

## Reglas de juego

- No se permite dar al agente acceso al README del otro agente antes de la
  Ronda 2.
- No se permite modificar `ISSUE.md` durante la Ronda 2 — debe resolverse
  según lo escrito.
- Cualquier dependencia adicional debe declararse en su `Package.swift`.
- El benchmark mide **calidad y razonamiento**, no velocidad bruta.
