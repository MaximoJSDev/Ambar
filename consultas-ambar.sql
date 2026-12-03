-- Consultas de solo lectura para ambar_escolar. Ejecuta un bloque a la vez.
USE ambar_escolar;

-- 1. Ver qué tablas existen.
SHOW TABLES;

-- 2. Comparar cantidades antes y después de una operación en Ámbar.
SELECT 'alumnos' AS tabla, COUNT(*) AS filas FROM alumnos
UNION ALL SELECT 'alumnos con baja', COUNT(*) FROM alumnos WHERE eliminado = TRUE
UNION ALL SELECT 'domicilios', COUNT(*) FROM domicilios
UNION ALL SELECT 'expedientes_digitales', COUNT(*) FROM expedientes_digitales
UNION ALL SELECT 'historial_alumnos', COUNT(*) FROM historial_alumnos
UNION ALL SELECT 'reinscripciones', COUNT(*) FROM reinscripciones
UNION ALL SELECT 'reinscripciones con baja', COUNT(*) FROM reinscripciones WHERE eliminado = TRUE
UNION ALL SELECT 'inscripciones_grupos', COUNT(*) FROM inscripciones_grupos
UNION ALL SELECT 'calificaciones', COUNT(*) FROM calificaciones
UNION ALL SELECT 'usuarios', COUNT(*) FROM usuarios
UNION ALL SELECT 'bitacora_accesos', COUNT(*) FROM bitacora_accesos;

-- 3. Últimas modificaciones y bajas de alumnos, con fecha y responsable.
SELECT h.fecha, h.numero_control, h.accion, u.correo AS realizado_por
FROM historial_alumnos AS h
JOIN usuarios AS u ON u.id_usuario = h.id_usuario
ORDER BY h.fecha DESC, h.id_historial DESC
LIMIT 20;

-- 4. Antes y después de un alumno en particular.
-- Sustituye TU_NUMERO_CONTROL. El historial puede incluir datos personales.
SELECT fecha, accion, datos_anteriores, datos_nuevos
FROM historial_alumnos
WHERE numero_control = 'TU_NUMERO_CONTROL'
ORDER BY fecha DESC, id_historial DESC
LIMIT 10;

-- 5. Estado actual del mismo alumno. Sustituye TU_NUMERO_CONTROL.
SELECT numero_control, semestre_actual, turno, estatus, eliminado
FROM alumnos
WHERE numero_control = 'TU_NUMERO_CONTROL';

-- 6. Altas y bajas registradas en reinscripciones.
SELECT numero_control, semestre, creado_en, baja_en, eliminado
FROM reinscripciones
ORDER BY COALESCE(baja_en, creado_en) DESC, numero_control
LIMIT 20;

-- 7. Cupos actuales por grupo y materia. Repite tras asignar un paquete.
SELECT g.id_grupo, g.periodo_escolar, p.nombre_paquete, m.nombre_materia,
       g.cupo_maximo, g.cupo_disponible
FROM grupos AS g
JOIN paquetes_horario AS p ON p.id_paquete = g.id_paquete
JOIN materias AS m ON m.id_materia = g.id_materia
ORDER BY g.id_grupo
LIMIT 60;

-- 8. Calificaciones actuales de un alumno. Sustituye TU_NUMERO_CONTROL.
SELECT i.numero_control, g.periodo_escolar, m.nombre_materia,
       c.periodo_evaluacion, c.valor, c.confirmada
FROM calificaciones AS c
JOIN inscripciones_grupos AS i ON i.id_inscripcion = c.id_inscripcion
JOIN grupos AS g ON g.id_grupo = i.id_grupo
JOIN materias AS m ON m.id_materia = g.id_materia
WHERE i.numero_control = 'TU_NUMERO_CONTROL'
ORDER BY g.periodo_escolar, m.nombre_materia, c.periodo_evaluacion;

-- 9. Últimos cambios en los periodos escolares.
SELECT p.periodo, p.fecha_inicio, p.actualizado_en, u.correo AS actualizado_por
FROM periodos_escolares AS p
JOIN usuarios AS u ON u.id_usuario = p.actualizado_por
ORDER BY p.actualizado_en DESC, p.periodo DESC
LIMIT 20;

-- 10. Últimas entradas y salidas en la bitácora.
SELECT b.fecha, b.hora_entrada, b.hora_salida, u.correo, r.nombre_rol
FROM bitacora_accesos AS b
JOIN usuarios AS u ON u.id_usuario = b.id_usuario
JOIN roles AS r ON r.id_rol = u.id_rol
ORDER BY b.fecha DESC, b.hora_entrada DESC, b.id_bitacora DESC
LIMIT 20;
