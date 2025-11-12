const { MongoClient } = require('mongodb');

const uri = "mongodb+srv://urdin:urdin123@cluster0.mongodb.net/la_suprema?retryWrites=true&w=majority&ssl=true";

async function migratePedidos() {
  const client = new MongoClient(uri);
  
  try {
    await client.connect();
    console.log('✅ Conectado a MongoDB Atlas');
    
    const db = client.db('la_suprema');
    const pedidosCollection = db.collection('pedidos');
    
    // 1. Agregar campo ubicacion_conductor
    const result1 = await pedidosCollection.updateMany(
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
    const result2 = await pedidosCollection.updateMany(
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
    try {
      await pedidosCollection.createIndex({ "conductor_id": 1 });
      console.log('✅ Índice conductor_id creado');
    } catch (e) {
      console.log('ℹ️ Índice conductor_id ya existe');
    }
    
    try {
      await pedidosCollection.createIndex({ "estado": 1 });
      console.log('✅ Índice estado creado');
    } catch (e) {
      console.log('ℹ️ Índice estado ya existe');
    }
    
    try {
      await pedidosCollection.createIndex({ "cliente_id": 1, "createdAt": -1 });
      console.log('✅ Índice cliente_id + createdAt creado');
    } catch (e) {
      console.log('ℹ️ Índice cliente_id + createdAt ya existe');
    }
    
    console.log('\n🎉 Migración completada exitosamente');
    
  } catch (error) {
    console.error('❌ Error en migración:', error);
  } finally {
    await client.close();
    console.log('🔌 Conexión cerrada');
  }
}

migratePedidos();