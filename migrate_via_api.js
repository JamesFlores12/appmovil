const { MongoClient, ObjectId } = require('mongodb');

// Usar la misma configuración que simple_api.js
const uri = "mongodb+srv://urdin:urdin123@cluster0.mongodb.net/";
const client = new MongoClient(uri);

async function migratePedidos() {
  try {
    await client.connect();
    console.log('✅ Conectado a MongoDB Atlas');
    
    const db = client.db('la_suprema');
    
    // 1. Agregar campo ubicacion_conductor
    const result1 = await db.collection('pedidos').updateMany(
      { ubicacion_conductor: { $exists: false } },
      { 
        $set: { 
          ubicacion_conductor: null,
          updatedAt: new Date()
        } 
      }
    );
    console.log(`✅ Campo ubicacion_conductor agregado a ${result1.modifiedCount} pedidos`);
    
    // 2. Cambiar estado "asignado" a "confirmado"
    const result2 = await db.collection('pedidos').updateMany(
      { estado: "asignado" },
      { 
        $set: { 
          estado: "confirmado",
          updatedAt: new Date()
        } 
      }
    );
    console.log(`✅ ${result2.modifiedCount} pedidos cambiados de "asignado" a "confirmado"`);
    
    // 3. Crear índices
    const indices = [
      { key: { "conductor_id": 1 }, name: "conductor_id_1" },
      { key: { "estado": 1 }, name: "estado_1" },
      { key: { "cliente_id": 1, "createdAt": -1 }, name: "cliente_createdAt_1" }
    ];
    
    for (const index of indices) {
      try {
        await db.collection('pedidos').createIndex(index.key);
        console.log(`✅ Índice ${index.name} creado`);
      } catch (e) {
        console.log(`ℹ️ Índice ${index.name} ya existe`);
      }
    }
    
    console.log('\n🎉 Migración completada exitosamente');
    
  } catch (error) {
    console.error('❌ Error en migración:', error.message);
  } finally {
    await client.close();
  }
}

migratePedidos();