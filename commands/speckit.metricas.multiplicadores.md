---
description: "Calificar los multiplicadores COCOMO II de la funcionalidad tras el plan"
---

# Calificar multiplicadores COCOMO II

Después de generar el plan, ejecute `scripts/powershell/multiplicadores.ps1`. El script pregunta
secuencialmente por cada multiplicador clásico y candidato SDD, muestra los niveles y valores
admitidos de `datos/cocomo-ii-2000.json`, valida cada respuesta y actualiza la fila de la
funcionalidad activa en `metricas/factores-cocomo.csv`. Pulse Enter para dejar una columna en
blanco y responderla más tarde.
