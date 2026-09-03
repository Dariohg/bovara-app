# QA de campo: vacunación por lote desde alertas

## Objetivo
Validar en iPhone y Android que el cierre de alertas de vacuna por lote permita ajustar animales (agregar/quitar) y registre correctamente por lote.

## Precondición
1. Tener al menos 4 animales activos.
2. Tener una campaña previa que deje `próxima dosis` pendiente para 2 o más animales.
3. Ver la alerta en Home.

## Caso A: confirmar lote sin cambios
1. En Home, tocar el icono `Marcar como hecho` de alerta de lote.
2. Revisar que el modal preselecciona los animales pendientes.
3. Confirmar sin editar.
4. Resultado esperado:
   - Se registra un nuevo evento por lote.
   - Desaparece la alerta si ya no hay pendientes de ese lote.

## Caso B: agregar animal nuevo al lote
1. Abrir la misma alerta de lote.
2. Marcar un animal activo adicional que no estaba pendiente.
3. Confirmar.
4. Resultado esperado:
   - El nuevo animal queda vacunado dentro del mismo registro por lote.
   - En bitácora se ve la línea `Agregados al lote`.

## Caso C: quitar animal pendiente
1. Abrir la alerta y desmarcar uno de los pendientes.
2. Confirmar.
3. Resultado esperado:
   - Se vacuna solo el subconjunto confirmado.
   - El no aplicado sigue pendiente y la alerta puede seguir visible.
   - En bitácora aparece `Pendientes no aplicados`.

## Caso D: animal ya no activo
1. Marcar un animal como vendido o muerto.
2. Verificar Home.
3. Resultado esperado:
   - El animal no aparece en pendientes de próximas dosis.
   - No bloquea el cierre del lote.
