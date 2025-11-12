# Instrucciones para Migración MongoDB Atlas

## Pasos para aplicar los cambios:

### 1. Acceder a MongoDB Atlas
- Ve a https://cloud.mongodb.com/
- Inicia sesión en tu cuenta
- Selecciona tu cluster

### 2. Abrir MongoDB Compass o Shell
**Opción A - MongoDB Compass:**
- Conecta a tu cluster desde Compass
- Ve a la base de datos `la_suprema`
- Abre la pestaña "Aggregations" o "Shell"

**Opción B - Atlas Web Shell:**
- En Atlas, ve a "Browse Collections"
- Haz clic en el botón ">" (shell) en la parte inferior

### 3. Ejecutar comandos de migración
Copia y pega estos comandos uno por uno:

```javascript
// Agregar campo ubicacion_conductor
db.pedidos.updateMany(
  { ubicacion_conductor: { $exists: false } },
  { $set: { ubicacion_conductor: null, updatedAt: new Date() } }
);

// Cambiar estado "asignado" a "confirmado"
db.pedidos.updateMany(
  { estado: "asignado" },
  { $set: { estado: "confirmado", updatedAt: new Date() } }
);

// Crear índices
db.pedidos.createIndex({ "conductor_id": 1 });
db.pedidos.createIndex({ "estado": 1 });
db.pedidos.createIndex({ "cliente_id": 1, "createdAt": -1 });
```

### 4. Reiniciar el servidor
```bash
node simple_api.js
```

## Estados válidos después de la migración:
- `pendiente` - Pedido creado, esperando asignación
- `confirmado` - Conductor asignado
- `en_camino` - Conductor en ruta
- `entregado` - Pedido completado
- `cancelado` - Pedido cancelado

## Campos agregados:
- `ubicacion_conductor`: Almacena latitud, longitud y timestamp del conductor
- Índices optimizados para consultas de conductor y estado