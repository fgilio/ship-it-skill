---
description: Build a reusable workflow from a support team's notes.
expected_outcome: A portable Markdown workflow and no execution.
tags: [loop, build]
max_turns: 12
timeout_seconds: 180
allowed_tools: [Read, Glob, Grep, Skill]
---

/ship-it:ship-it loop build Procesar fallos de lectura de la cola de QA por cantidad de libros afectados. Reproducir con texto inventado y un libro de control. Avanzar y volver al mismo punto. No cambiar las preferencias del lector. Hacer code-review y luego simplify. Probar en staging en el teléfono. Verificar el primer ciclo completo de conversión antes de las 06:00 UTC del día siguiente. El caso de hoy es BOOK-31. Devolveme el workflow acá.
