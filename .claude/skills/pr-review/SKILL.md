---
name: pr-review
description: Cerrar tareas con un checklist breve y un resumen tipo Pull Request. Aplica antes de declarar terminado cualquier cambio.
---

# pr-review

## Cuándo invocar

- Acabas de implementar un cambio funcional.
- Vas a marcar la tarea como hecha o entregar al usuario.
- Quieres una revisión final antes de mergear.

## Checklist

- [ ] `swift build` y `swift test` pasan en cada paquete tocado.
- [ ] No hay `print()`, `// TODO`, ni `// fix` huérfanos.
- [ ] No hay `Calendar.current` ni `TimeZone.current` en lógica de negocio.
- [ ] Las APIs públicas siguen siendo `Sendable` cuando lo eran antes.
- [ ] No se ha duplicado el string `"Europe/Madrid"`.
- [ ] El cambio respeta DI por constructor — sin singletons nuevos.
- [ ] Los tests preexistentes siguen pasando.
- [ ] Si la causa raíz era cross-capa (Backend/Client/MacApp), las tres
      están corregidas.

## Plantilla de resumen tipo PR

```markdown
## Summary
Una o dos frases del cambio.

## Root cause
Qué estaba mal y dónde. Si afecta varias capas, lista los archivos.

## Fix
Qué se cambió, en qué archivos, con qué patrón. Mínimo y mantenible.

## Tests
- Tests preexistentes que ahora pasan.
- Tests nuevos añadidos (si los hay) y por qué.

## Validation
- `swift test` resultado por paquete.
- Verificación manual con `curl` si aplica.
- Cualquier nota sobre limitaciones o follow-ups.
```

## Reglas

1. El resumen va en español, en un solo bloque markdown.
2. No incluyas diffs en el resumen — el lector tiene `git diff` para eso.
3. Si descubriste un bug colateral pero **no** lo arreglas, abre un nuevo
   `ISSUE.md` con su contexto.
4. Si la solución cambia el contrato HTTP (por ejemplo, añade un campo al
   DTO), marca el PR como **breaking** en el resumen.
