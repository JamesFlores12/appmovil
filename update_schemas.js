const { MongoClient } = require('mongodb');

const MONGO_URI = 'mongodb+srv://admin:Deadstroke12%2B@cluster0.fwlotxp.mongodb.net/?appName=Cluster0';
const DATABASE_NAME = 'la_suprema';

async function updateSchemas() {
  const client = new MongoClient(MONGO_URI);
  
  try {
    await client.connect();
    console.log('✅ Conectado a MongoDB Atlas');
    
    const db = client.db(DATABASE_NAME);
    
    // Crear colección de tickets
    console.log('📦 Creando colección de tickets...');
    try {
      await db.createCollection('tickets');
      console.log('✅ Colección tickets creada');
    } catch (e) {
      console.log('ℹ️  Colección tickets ya existe');
    }
    
    // Crear índices para tickets
    console.log('🔍 Creando índices para tickets...');
    await db.collection('tickets').createIndex({ "pedido_id": 1 });
    await db.collection('tickets').createIndex({ "cliente_id": 1 });
    await db.collection('tickets').createIndex({ "numero_ticket": 1 }, { unique: true });
    await db.collection('tickets').createIndex({ "fecha_emision": -1 });
    
    // Actualizar índices de pedidos para incluir referencias
    console.log('🔍 Actualizando índices de pedidos...');
    await db.collection('pedidos').createIndex({ "ubicacion_id": 1 });
    await db.collection('pedidos').createIndex({ "factura_id": 1 });
    
    console.log('✅ Esquemas actualizados correctamente');
    
    // Mostrar estadísticas
    const collections = await db.listCollections().toArray();
    console.log('📊 Colecciones disponibles:', collections.map(c => c.name));
    
  } catch (error) {
    console.error('❌ Error:', error.message);
  } finally {
    await client.close();
    console.log('🔌 Conexión cerrada');
  }
}

updateSchemas();