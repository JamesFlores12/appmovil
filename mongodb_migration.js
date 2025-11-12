// Script para migrar la colección pedidos en MongoDB Atlas
// Ejecutar en MongoDB Compass o MongoDB Shell

// 1. Agregar campo ubicacion_conductor a pedidos existentes
db.pedidos.updateMany(
  { ubicacion_conductor: { $exists: false } },
  { 
    $set: { 
      ubicacion_conductor: null,
      updatedAt: new Date()
    } 
  }
);

// 2. Actualizar pedidos con estado "asignado" a "confirmado"
db.pedidos.updateMany(
  { estado: "asignado" },
  { 
    $set: { 
      estado: "confirmado",
      updatedAt: new Date()
    } 
  }
);

// 3. Crear índices para optimizar consultas
db.pedidos.createIndex({ "conductor_id": 1 });
db.pedidos.createIndex({ "estado": 1 });
db.pedidos.createIndex({ "cliente_id": 1, "createdAt": -1 });
db.pedidos.createIndex({ "ubicacion_conductor.timestamp": 1 });

console.log("Migración completada:");
console.log("- Campo ubicacion_conductor agregado");
console.log("- Estados 'asignado' cambiados a 'confirmado'");
console.log("- Índices creados para optimización");