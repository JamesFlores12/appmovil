const { MongoClient, ObjectId } = require('mongodb');

const uri = 'mongodb+srv://admin:Deadstroke12+@cluster0.fwlotxp.mongodb.net/?appName=Cluster0';
const dbName = 'la_suprema';

async function debugDatabase() {
  const client = new MongoClient(uri);
  
  try {
    await client.connect();
    console.log('✅ Conectado a MongoDB Atlas');
    
    const db = client.db(dbName);
    
    // 1. Ver últimos 3 pedidos
    console.log('\n📦 ÚLTIMOS 3 PEDIDOS:');
    const pedidos = await db.collection('pedidos')
      .find({})
      .sort({ createdAt: -1 })
      .limit(3)
      .toArray();
    
    pedidos.forEach((pedido, index) => {
      console.log(`\nPedido ${index + 1}:`);
      console.log(`  ID: ${pedido._id}`);
      console.log(`  Estado: ${pedido.estado}`);
      console.log(`  Conductor ID: ${pedido.conductor_id} (tipo: ${typeof pedido.conductor_id})`);
      console.log(`  Cliente ID: ${pedido.cliente_id}`);
      console.log(`  Fecha: ${pedido.createdAt}`);
    });
    
    // 2. Ver usuarios conductores
    console.log('\n👨‍💼 USUARIOS CONDUCTORES:');
    
    // Primero buscar el rol de conductor
    const rolConductor = await db.collection('roles')
      .findOne({ rol: 'Personal de Distribucion' });
    
    if (rolConductor) {
      console.log(`\nRol encontrado: ${rolConductor.rol} (ID: ${rolConductor._id})`);
      
      // Buscar usuarios con ese rol
      const conductores = await db.collection('usuario')
        .find({ rol_id: rolConductor._id.toString() })
        .toArray();
      
      console.log(`\nConductores encontrados: ${conductores.length}`);
      
      conductores.forEach((conductor, index) => {
        console.log(`\nConductor ${index + 1}:`);
        console.log(`  ID: ${conductor._id}`);
        console.log(`  Nombre: ${conductor.nombre} ${conductor.apellido}`);
        console.log(`  Email: ${conductor.correo}`);
        console.log(`  Rol ID: ${conductor.rol_id} (tipo: ${typeof conductor.rol_id})`);
      });
      
      // 3. Buscar pedidos del conductor específico
      const conductorId = '6910a0bebbdccb9dfa13cfce';
      console.log(`\n🔍 PEDIDOS DEL CONDUCTOR ${conductorId}:`);
      
      // Buscar con string
      const pedidosString = await db.collection('pedidos')
        .find({ conductor_id: conductorId })
        .toArray();
      console.log(`Pedidos con conductor_id como string: ${pedidosString.length}`);
      
      // Buscar con ObjectId
      const pedidosObjectId = await db.collection('pedidos')
        .find({ conductor_id: new ObjectId(conductorId) })
        .toArray();
      console.log(`Pedidos con conductor_id como ObjectId: ${pedidosObjectId.length}`);
      
      // Mostrar detalles si encuentra alguno
      if (pedidosString.length > 0) {
        console.log('\nPedidos encontrados (string):');
        pedidosString.forEach(p => {
          console.log(`  - ${p._id}: ${p.estado} (conductor: ${p.conductor_id})`);
        });
      }
      
      if (pedidosObjectId.length > 0) {
        console.log('\nPedidos encontrados (ObjectId):');
        pedidosObjectId.forEach(p => {
          console.log(`  - ${p._id}: ${p.estado} (conductor: ${p.conductor_id})`);
        });
      }
      
    } else {
      console.log('❌ No se encontró el rol "Personal de Distribucion"');
      
      // Ver todos los roles disponibles
      const roles = await db.collection('roles').find({}).toArray();
      console.log('\nRoles disponibles:');
      roles.forEach(rol => {
        console.log(`  - ${rol.rol} (ID: ${rol._id})`);
      });
    }
    
  } catch (error) {
    console.error('❌ Error:', error);
  } finally {
    await client.close();
    console.log('\n🔌 Conexión cerrada');
  }
}

debugDatabase();