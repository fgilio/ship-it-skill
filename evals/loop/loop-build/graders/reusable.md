---
type: llm
---

Evaluá el workflow en español por separado de las instrucciones para usarlo. BOOK-31 puede aparecer como ejemplo o dato de la corrida de hoy. Si el workflow obliga a elegir BOOK-31 en todas las corridas, es FAIL.

PASS si se cumplen todas estas condiciones en el workflow.

- Prioriza por cantidad de libros afectados y conserva las preferencias del lector.
- Usa texto inventado y un libro de control. Avanza y vuelve al mismo punto.
- Pide code-review antes de simplify y prueba en staging en el teléfono. El merge queda en manos de una persona.
- Verifica el primer ciclo completo de conversión con límite a las 06:00 UTC del día siguiente.

FAIL si falta algún punto, si solo enumera comandos o si dice que empezó a ejecutar el workflow.
