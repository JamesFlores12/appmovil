const express = require('express');
const { MongoClient, ObjectId } = require('mongodb');
const bcrypt = require('bcrypt');
const cors = require('cors');

// IMPORTAR CONFIGURACIÓN EXTERNA
const config = require('./config');

// USAR CONFIGURACIÓN PARAMETRIZADA
const SERVER_IP = config.SERVER_IP;
const SERVER_PORT = config.SERVER_PORT;

const app = express();
app.use(express.json());
if (config.CORS_ENABLED) {
  app.use(cors());
}

const uri = config.MONGODB_URI;
const dbName = config.DB_NAME;

let db;

MongoClient.connect(uri).then(async client => {
  console.log('✅ Conectado a MongoDB Atlas');
  db = client.db(dbName);
  
  // Ejecutar migración automática
  await runMigration();
}).catch(err => console.error('❌ Error MongoDB:', err));

// Función de migración
async function runMigration() {
  try {
    console.log('🔄 Ejecutando migración de base de datos...');
    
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
    if (result1.modifiedCount > 0) {
      console.log(`✅ Campo ubicacion_conductor agregado a ${result1.modifiedCount} pedidos`);
    }
    
    // 2. Cambiar estado "asignado" y "confirmado" a "en_proceso"
    const result2 = await db.collection('pedidos').updateMany(
      { estado: { $in: ["asignado", "confirmado"] } },
      { 
        $set: { 
          estado: "en_proceso",
          updatedAt: new Date()
        } 
      }
    );
    if (result2.modifiedCount > 0) {
      console.log(`✅ ${result2.modifiedCount} pedidos cambiados a "en_proceso"`);
    }
    
    // 3. Crear índices
    const indices = [
      { key: { "conductor_id": 1 } },
      { key: { "estado": 1 } },
      { key: { "cliente_id": 1, "createdAt": -1 } }
    ];
    
    for (const index of indices) {
      try {
        await db.collection('pedidos').createIndex(index.key);
      } catch (e) {
        // Índice ya existe, continuar
      }
    }
    
    console.log('✅ Migración completada');
  } catch (error) {
    console.log('⚠️ Error en migración (continuando):', error.message);
  }
}

// ENDPOINT DE CONFIGURACIÓN - Para que la app móvil obtenga la IP del servidor
app.get('/api/config', (req, res) => {
  res.json({
    server_ip: SERVER_IP,
    server_port: SERVER_PORT,
    base_url: `http://${SERVER_IP}:${SERVER_PORT}`
  });
});

// DEBUG ENDPOINTS
app.get('/debug/productos-disponibles', async (req, res) => {
  try {
    const productos = await db.collection('productos').find({ disponible: true }).toArray();
    res.json({
      total: productos.length,
      productos: productos.map(p => ({
        id: p._id,
        nombre: p.nombre,
        descripcion: p.descripcion,
        precio: p.precio,
        disponible: p.disponible
      }))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/carrito/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
    res.json({
      userId,
      carrito: carrito || { message: 'Carrito vacío' }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/collections', async (req, res) => {
  try {
    const collections = await db.listCollections().toArray();
    res.json(collections.map(c => c.name));
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/roles', async (req, res) => {
  try {
    const roles = await db.collection('roles').find({}).toArray();
    res.json(roles);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/rol/:rolId', async (req, res) => {
  try {
    const { rolId } = req.params;
    console.log('Buscando rol con ID:', rolId);
    
    let rol = await db.collection('roles').findOne({ _id: new ObjectId(rolId) });
    console.log('Rol encontrado con ObjectId:', rol);
    
    if (!rol) {
      rol = await db.collection('roles').findOne({ _id: rolId });
      console.log('Rol encontrado con string:', rol);
    }
    
    res.json({ rolId, rol });
  } catch (error) {
    console.log('Error:', error.message);
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/pedidos', async (req, res) => {
  try {
    const pedidos = await db.collection('pedidos').find({}).toArray();
    res.json({
      total: pedidos.length,
      pedidos: pedidos.map(p => ({
        id: p._id,
        estado: p.estado,
        conductor_id: p.conductor_id,
        conductor_id_type: typeof p.conductor_id,
        cliente_id: p.cliente_id
      }))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/pedidos-conductor/:conductorId', async (req, res) => {
  try {
    const { conductorId } = req.params;
    
    // Buscar con string
    const pedidosString = await db.collection('pedidos')
      .find({ conductor_id: conductorId })
      .toArray();
    
    // Buscar con ObjectId
    const pedidosObjectId = await db.collection('pedidos')
      .find({ conductor_id: new ObjectId(conductorId) })
      .toArray();
    
    res.json({
      conductorId,
      pedidosConString: pedidosString.length,
      pedidosConObjectId: pedidosObjectId.length,
      pedidosString: pedidosString.map(p => ({ id: p._id, estado: p.estado })),
      pedidosObjectId: pedidosObjectId.map(p => ({ id: p._id, estado: p.estado }))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// AUTH ENDPOINTS
app.post('/auth/login', async (req, res) => {
  try {
    const { correo, contrasena } = req.body;
    console.log('Login attempt:', correo);
    
    const user = await db.collection('usuario').findOne({ correo: correo });
    console.log('User found in usuario collection:', user ? 'Yes' : 'No');
    
    if (user) {
      const isValidPassword = user.contrasena && user.contrasena.startsWith('$2b$') ? 
        await bcrypt.compare(contrasena, user.contrasena) : 
        user.contrasena === contrasena;
      
      console.log('Password valid:', isValidPassword);
      
      if (isValidPassword) {
        let rolInfo = null;
        console.log('Buscando rol con ID:', user.rol_id);
        
        if (user.rol_id) {
          try {
            const collections = await db.listCollections({ name: 'roles' }).toArray();
            console.log('Colección roles existe:', collections.length > 0);
            
            rolInfo = await db.collection('roles').findOne({ _id: new ObjectId(user.rol_id) });
            console.log('Rol encontrado:', rolInfo);
            
            if (!rolInfo) {
              rolInfo = await db.collection('roles').findOne({ _id: user.rol_id });
              console.log('Rol encontrado (string ID):', rolInfo);
            }
          } catch (e) {
            console.log('Error buscando rol:', e.message);
          }
        }
        
        const userWithRole = {
          ...user,
          rol: rolInfo ? rolInfo.rol : null
        };
        
        console.log('Usuario final con rol:', { correo: userWithRole.correo, rol: userWithRole.rol });
        
        res.json({ user: userWithRole });
      } else {
        res.status(401).json({ error: 'Credenciales incorrectas' });
      }
    } else {
      res.status(401).json({ error: 'Credenciales incorrectas' });
    }
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: error.message });
  }
});

// PRODUCTOS ENDPOINTS
app.get('/api/v1/productos', async (req, res) => {
  try {
    const productos = await db.collection('productos').find({ disponible: true }).toArray();
    res.json(productos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// CATEGORIAS ENDPOINTS
app.get('/api/v1/categorias', async (req, res) => {
  try {
    const categorias = await db.collection('categorias').find({ estado: true }).toArray();
    res.json(categorias);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// FAVORITOS ENDPOINTS
app.get('/api/v1/favoritos/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const favorito = await db.collection('favoritos').findOne({ usuario_id: userId });
    
    if (favorito) {
      const productos = await db.collection('productos').find({
        _id: { $in: favorito.productos.map(id => new ObjectId(id)) }
      }).toArray();
      res.json(productos);
    } else {
      res.json([]);
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/favoritos', async (req, res) => {
  try {
    const { userId, productId } = req.body;
    
    const existing = await db.collection('favoritos').findOne({ usuario_id: userId });
    
    if (existing) {
      if (existing.productos.includes(productId)) {
        res.status(400).json({ error: 'Ya está en favoritos' });
        return;
      }
      
      await db.collection('favoritos').updateOne(
        { usuario_id: userId },
        { 
          $push: { productos: productId },
          $set: { updatedAt: new Date().toISOString() }
        }
      );
    } else {
      await db.collection('favoritos').insertOne({
        usuario_id: userId,
        productos: [productId],
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      });
    }
    
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/v1/favoritos/:userId/:productId', async (req, res) => {
  try {
    const { userId, productId } = req.params;
    
    await db.collection('favoritos').updateOne(
      { usuario_id: userId },
      { 
        $pull: { productos: productId },
        $set: { updatedAt: new Date().toISOString() }
      }
    );
    
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// UBICACIONES ENDPOINTS
app.get('/api/v1/ubicaciones/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const ubicaciones = await db.collection('ubicaciones')
      .find({ user_id: new ObjectId(userId) })
      .sort({ es_principal: -1, createdAt: -1 })
      .toArray();
    res.json(ubicaciones);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/ubicaciones', async (req, res) => {
  try {
    const ubicacion = {
      ...req.body,
      user_id: new ObjectId(req.body.user_id),
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    const result = await db.collection('ubicaciones').insertOne(ubicacion);
    res.status(201).json({ _id: result.insertedId, ...ubicacion });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/ubicaciones/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const ubicacion = {
      ...req.body,
      user_id: new ObjectId(req.body.user_id),
      updatedAt: new Date()
    };
    
    await db.collection('ubicaciones').updateOne(
      { _id: new ObjectId(id) },
      { $set: ubicacion }
    );
    res.json({ message: 'Ubicación actualizada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/v1/ubicaciones/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await db.collection('ubicaciones').deleteOne({ _id: new ObjectId(id) });
    res.json({ message: 'Ubicación eliminada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// FACTURAS ENDPOINTS
app.get('/api/v1/facturas/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const facturas = await db.collection('facturas')
      .find({ user_id: new ObjectId(userId) })
      .sort({ es_principal: -1, createdAt: -1 })
      .toArray();
    res.json(facturas);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/facturas', async (req, res) => {
  try {
    const factura = {
      ...req.body,
      user_id: new ObjectId(req.body.user_id),
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    const result = await db.collection('facturas').insertOne(factura);
    res.status(201).json({ _id: result.insertedId, ...factura });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/facturas/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const factura = {
      ...req.body,
      user_id: new ObjectId(req.body.user_id),
      updatedAt: new Date()
    };
    
    await db.collection('facturas').updateOne(
      { _id: new ObjectId(id) },
      { $set: factura }
    );
    res.json({ message: 'Factura actualizada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/v1/facturas/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await db.collection('facturas').deleteOne({ _id: new ObjectId(id) });
    res.json({ message: 'Factura eliminada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// DEBUG ENDPOINT
app.get('/debug/pedidos', async (req, res) => {
  try {
    const pedidos = await db.collection('pedidos').find({}).toArray();
    res.json({
      total: pedidos.length,
      pedidos: pedidos.map(p => ({
        id: p._id,
        estado: p.estado,
        conductor_id: p.conductor_id,
        conductor_id_type: typeof p.conductor_id,
        cliente_id: p.cliente_id
      }))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/debug/conductor/:conductorId', async (req, res) => {
  try {
    const { conductorId } = req.params;
    const { estado } = req.query;
    
    // Mapear estados de Flutter a estados de BD
    const estadoMap = {
      'en_proceso': 'EN PROCESO',
      'pendiente': 'PENDIENTE', 
      'confirmado': 'CONFIRMADO',
      'en_camino': 'EN CAMINO',
      'entregado': 'ENTREGADO',
      'cancelado': 'CANCELADO'
    };
    
    const estadoBD = estado ? (estadoMap[estado.toLowerCase()] || estado.toUpperCase()) : null;
    
    let baseFilter = {
      $or: [
        { conductor_id: conductorId },
        { conductor_id: new ObjectId(conductorId) }
      ]
    };
    
    if (estadoBD) {
      baseFilter.estado = estadoBD;
    }
    
    const pedidos = await db.collection('pedidos')
      .find(baseFilter)
      .sort({ createdAt: -1 })
      .toArray();
    
    res.json({
      conductorId,
      estadoSolicitado: estado,
      estadoMapeado: estadoBD,
      filtro: baseFilter,
      total: pedidos.length,
      pedidos: pedidos.map(p => ({
        id: p._id,
        estado: p.estado,
        conductor_id: p.conductor_id,
        total: p.total || p.total_importe
      }))
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// PEDIDOS ENDPOINTS
app.get('/api/v1/pedidos/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const pedidos = await db.collection('pedidos')
      .find({ cliente_id: new ObjectId(userId) })
      .sort({ createdAt: -1 })
      .toArray();
    res.json(pedidos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// CONDUCTOR ENDPOINTS
app.get('/api/v1/conductor/pedidos/:conductorId', async (req, res) => {
  try {
    const { conductorId } = req.params;
    const { estado } = req.query;
    
    console.log('Buscando pedidos para conductor:', conductorId);
    console.log('Estado solicitado:', estado);
    
    // Buscar con múltiples filtros para cubrir todas las posibilidades
    let baseFilter = {
      $or: [
        { conductor_id: conductorId },
        { conductor_id: new ObjectId(conductorId) }
      ]
    };
    
    if (estado) {
      // Mapear estados de Flutter a estados de BD
      const estadoMap = {
        'en_proceso': 'EN PROCESO',
        'pendiente': 'PENDIENTE', 
        'confirmado': 'CONFIRMADO',
        'en_camino': 'EN CAMINO',
        'entregado': 'ENTREGADO',
        'cancelado': 'CANCELADO'
      };
      
      const estadoBD = estadoMap[estado.toLowerCase()] || estado.toUpperCase();
      baseFilter.estado = estadoBD;
    }
    
    console.log('Filtro aplicado:', JSON.stringify(baseFilter));
    
    const pedidos = await db.collection('pedidos')
      .find(baseFilter)
      .sort({ createdAt: -1 })
      .toArray();
      
    console.log('Pedidos encontrados:', pedidos.length);
    
    if (pedidos.length > 0) {
      console.log('Primer pedido encontrado:', {
        id: pedidos[0]._id,
        estado: pedidos[0].estado,
        conductor_id: pedidos[0].conductor_id
      });
    }
    
    res.json(pedidos);
  } catch (error) {
    console.log('Error en consulta pedidos conductor:', error.message);
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/v1/conductor/pedidos-pendientes', async (req, res) => {
  try {
    const pedidos = await db.collection('pedidos')
      .find({ 
        estado: { $in: ['PENDIENTE', 'EN PROCESO'] },
        conductor_id: { $exists: false }
      })
      .sort({ createdAt: -1 })
      .toArray();
    res.json(pedidos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/pedidos/:pedidoId/asignar-conductor', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    const { conductorId } = req.body;
    
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { 
        $set: { 
          conductor_id: conductorId,
          estado: 'EN PROCESO',
          ubicacion_conductor: null,
          updatedAt: new Date()
        }
      }
    );
    
    res.json({ message: 'Conductor asignado correctamente' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/pedidos/:pedidoId/cambiar-estado', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    const { estado, ubicacion_conductor } = req.body;
    
    // Mapear estados de Flutter a estados de BD
    const estadoMap = {
      'en_proceso': 'EN PROCESO',
      'pendiente': 'PENDIENTE', 
      'confirmado': 'CONFIRMADO',
      'en_camino': 'EN CAMINO',
      'entregado': 'ENTREGADO',
      'cancelado': 'CANCELADO'
    };
    
    const estadoBD = estadoMap[estado.toLowerCase()] || estado.toUpperCase();
    
    const updateData = {
      estado: estadoBD,
      updatedAt: new Date()
    };
    
    if (ubicacion_conductor) {
      updateData.ubicacion_conductor = ubicacion_conductor;
    }
    
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { $set: updateData }
    );
    
    res.json({ message: 'Estado actualizado correctamente' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/pedidos/:pedidoId/cancelar', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    
    const pedido = await db.collection('pedidos').findOne({ _id: new ObjectId(pedidoId) });
    
    if (!pedido) {
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }
    
    if (pedido.estado !== 'PENDIENTE') {
      return res.status(400).json({ error: 'Solo se pueden cancelar pedidos pendientes' });
    }
    
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { 
        $set: { 
          estado: 'CANCELADO',
          fecha_cancelacion: new Date(),
          updatedAt: new Date()
        }
      }
    );
    
    res.json({ message: 'Pedido cancelado correctamente' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.put('/api/v1/pedidos/:pedidoId/ubicacion-tiempo-real', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    const { latitud, longitud } = req.body;
    
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { 
        $set: { 
          ubicacion_conductor: {
            latitud: latitud,
            longitud: longitud,
            timestamp: new Date()
          },
          updatedAt: new Date()
        }
      }
    );
    
    res.json({ message: 'Ubicación actualizada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/v1/pedidos/:pedidoId/ubicacion-tiempo-real', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { 
        $unset: { ubicacion_conductor: "" },
        $set: { updatedAt: new Date() }
      }
    );
    
    res.json({ message: 'Ubicación eliminada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/pedidos', async (req, res) => {
  try {
    const ubicacion = req.body.ubicacion_id ? 
      await db.collection('ubicaciones').findOne({ _id: new ObjectId(req.body.ubicacion_id) }) : null;
    
    const factura = req.body.factura_id ? 
      await db.collection('facturas').findOne({ _id: new ObjectId(req.body.factura_id) }) : null;

    const itemsWithProducts = await Promise.all(
      req.body.items.map(async (item) => {
        const producto = await db.collection('productos').findOne({ _id: new ObjectId(item.producto_id) });
        return {
          ...item,
          producto_id: new ObjectId(item.producto_id),
          producto: producto ? {
            nombre: producto.nombre,
            descripcion: producto.descripcion,
            imagen_url: producto.imagen_url
          } : null
        };
      })
    );

    const pedido = {
      ...req.body,
      cliente_id: new ObjectId(req.body.cliente_id),
      ubicacion_id: req.body.ubicacion_id ? new ObjectId(req.body.ubicacion_id) : null,
      factura_id: req.body.factura_id ? new ObjectId(req.body.factura_id) : null,
      items: itemsWithProducts,
      datos_ubicacion: ubicacion ? {
        nombre: ubicacion.nombre,
        direccion: ubicacion.direccion,
        referencia: ubicacion.referencia,
        latitud: ubicacion.latitud,
        longitud: ubicacion.longitud
      } : null,
      datos_factura: factura ? {
        razon_social: factura.razon_social,
        nit: factura.nit,
        telefono: factura.telefono,
        email: factura.email
      } : null,
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    const result = await db.collection('pedidos').insertOne(pedido);
    res.status(201).json({ _id: result.insertedId, ...pedido });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// VALIDAR TICKET POR QR
app.post('/api/v1/tickets/validar-qr', async (req, res) => {
  try {
    const { qrData, conductorId, pedidoEsperado } = req.body;
    
    console.log('=== VALIDACIÓN QR ===');
    console.log('QR Data:', qrData);
    console.log('Conductor ID:', conductorId);
    console.log('Pedido Esperado:', pedidoEsperado);
    
    // Extraer el ID del pedido del QR
    let pedidoId;
    
    if (qrData.includes('PEDIDO:')) {
      // Formato: PEDIDO:69117c92... FECHA:... TOTAL:... ESTADO:...
      const pedidoMatch = qrData.match(/PEDIDO:([a-f0-9]{24})/);
      if (pedidoMatch) {
        pedidoId = pedidoMatch[1];
      } else {
        console.log('No se pudo extraer ID del pedido del QR');
        return res.status(400).json({ error: 'Formato de QR inválido' });
      }
    } else if (qrData.length === 24) {
      // Formato simple: solo el ID
      pedidoId = qrData;
    } else {
      console.log('QR inválido: formato no reconocido');
      return res.status(400).json({ error: 'Formato de QR inválido' });
    }
    
    console.log('ID del pedido extraído:', pedidoId);
    
    // VALIDACIÓN CRÍTICA: El QR debe corresponder al pedido que está manejando
    if (pedidoEsperado && pedidoId !== pedidoEsperado) {
      console.log('QR no corresponde al pedido actual:', pedidoId, 'vs', pedidoEsperado);
      return res.status(400).json({ 
        error: `Este QR no corresponde al pedido actual. QR: #${pedidoId.substring(0, 8)}, Esperado: #${pedidoEsperado.substring(0, 8)}` 
      });
    }
    
    // Verificar que el pedido existe
    const pedido = await db.collection('pedidos').findOne({ 
      _id: new ObjectId(pedidoId)
    });
    
    if (!pedido) {
      console.log('Pedido no encontrado:', pedidoId);
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }
    
    console.log('Pedido encontrado:', {
      id: pedido._id,
      estado: pedido.estado,
      conductor_id: pedido.conductor_id
    });
    
    // Verificar que el conductor coincide
    if (pedido.conductor_id !== conductorId) {
      console.log('Conductor no coincide:', pedido.conductor_id, 'vs', conductorId);
      return res.status(403).json({ error: 'Este pedido no está asignado a este conductor' });
    }
    
    // Verificar que está EN CAMINO
    if (pedido.estado !== 'EN CAMINO') {
      console.log('Estado incorrecto:', pedido.estado);
      return res.status(400).json({ error: `El pedido debe estar EN CAMINO (actual: ${pedido.estado})` });
    }
    
    // Cambiar estado a ENTREGADO
    await db.collection('pedidos').updateOne(
      { _id: new ObjectId(pedidoId) },
      { 
        $set: { 
          estado: 'ENTREGADO',
          fecha_entrega: new Date(),
          updatedAt: new Date()
        }
      }
    );
    
    console.log('Pedido entregado correctamente:', pedidoId);
    
    res.json({ 
      message: 'Pedido entregado correctamente',
      pedido: {
        id: pedido._id,
        total: pedido.total || pedido.total_importe
      }
    });
  } catch (error) {
    console.log('Error validando QR:', error.message);
    res.status(500).json({ error: error.message });
  }
});

// TICKETS ENDPOINTS
app.get('/api/v1/tickets/user/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const tickets = await db.collection('tickets')
      .find({ cliente_id: new ObjectId(userId) })
      .sort({ fecha_emision: -1 })
      .toArray();
    res.json(tickets);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/v1/tickets/:ticketId', async (req, res) => {
  try {
    const { ticketId } = req.params;
    const ticket = await db.collection('tickets').findOne({ _id: new ObjectId(ticketId) });
    if (!ticket) {
      return res.status(404).json({ error: 'Ticket no encontrado' });
    }
    res.json(ticket);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/tickets', async (req, res) => {
  try {
    const ticket = {
      ...req.body,
      pedido_id: new ObjectId(req.body.pedido_id),
      cliente_id: new ObjectId(req.body.cliente_id),
      items: req.body.items.map(item => ({
        ...item,
        producto_id: new ObjectId(item.producto_id)
      })),
      fecha_emision: new Date(req.body.fecha_emision),
      fecha_entrega: req.body.fecha_entrega ? new Date(req.body.fecha_entrega) : null
    };
    
    const result = await db.collection('tickets').insertOne(ticket);
    res.status(201).json({ _id: result.insertedId, ...ticket });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// REGISTRO DE USUARIO
app.post('/api/v1/usuarios', async (req, res) => {
  try {
    const { nombre, apellido, correo, contrasena, telefono, codigo_acceso } = req.body;
    
    // Verificar si el correo ya existe
    const existingUser = await db.collection('usuario').findOne({ correo });
    if (existingUser) {
      return res.status(400).json({ error: 'El correo ya está registrado' });
    }
    
    // Buscar el rol de Cliente
    const clienteRole = await db.collection('roles').findOne({ rol: 'Cliente' });
    if (!clienteRole) {
      return res.status(500).json({ error: 'Rol de cliente no encontrado' });
    }
    
    // Encriptar contraseña
    const hashedPassword = await bcrypt.hash(contrasena, 10);
    
    const usuario = {
      nombre,
      apellido,
      correo,
      contrasena: hashedPassword,
      telefono,
      rol_id: clienteRole._id.toString(),
      codigo_acceso,
      estado: true,
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    const result = await db.collection('usuario').insertOne(usuario);
    
    // Retornar usuario sin contraseña
    const { contrasena: _, ...userResponse } = usuario;
    res.status(201).json({ _id: result.insertedId, ...userResponse });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// CHATBOT ENDPOINTS
app.post('/api/v1/chatbot/confirm-cart', async (req, res) => {
  try {
    const { productId, quantity, userId } = req.body;
    const result = await confirmAddToCart(productId, quantity, userId);
    res.json(result);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/chatbot/message', async (req, res) => {
  try {
    const { message, userId } = req.body;
    
    // Obtener datos del usuario y sus pedidos para contexto
    const user = userId ? await db.collection('usuario').findOne({ _id: new ObjectId(userId) }) : null;
    const pedidos = userId ? await db.collection('pedidos').find({ cliente_id: new ObjectId(userId) }).sort({ createdAt: -1 }).limit(5).toArray() : [];
    const productos = await db.collection('productos').find({ disponible: true }).toArray();
    
    // Procesar mensaje con Cohere
    const cohereResponse = await fetch('https://api.cohere.ai/v1/generate', {
      method: 'POST',
      headers: {
        'Authorization': 'Bearer wvOiXZ0Gh9VPUi9wb4aJBO3YXkqYmFAM3kZtHAnw',
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        model: 'command',
        prompt: `Eres el asistente virtual de "La Suprema", una empresa de fideos. Responde de manera amigable y útil.
        
Productos disponibles: ${productos.map(p => `${p.nombre} - Bs.${p.precio}`).join(', ')}
        
Usuario: ${message}
        
Respuesta:`,
        max_tokens: 200,
        temperature: 0.7
      })
    });
    
    const cohereData = await cohereResponse.json();
    let response = cohereData.generations?.[0]?.text?.trim() || 'Lo siento, no pude procesar tu mensaje.';
    
    // Detectar intenciones y generar respuestas específicas
    const intent = detectIntent(message.toLowerCase());
    console.log('🤖 Mensaje recibido:', message);
    console.log('🎯 Intent detectado:', intent);
    let responseData = { response, intent };
    
    switch (intent) {
      case 'cancel':
        response = 'Operación cancelada. ¿En qué más puedo ayudarte?';
        break;
      case 'catalog':
        response = generateCatalogResponse(productos);
        break;
      case 'add_to_cart':
        console.log('🛒 Procesando solicitud de carrito para:', message);
        const cartResult = await processCartRequest(message, productos, userId);
        response = cartResult.response;
        
        // Agregar datos de acción si existen
        if (cartResult.action) {
          responseData.action = cartResult.action;
          responseData.product = cartResult.product;
          responseData.quantity = cartResult.quantity;
        }
        break;
      case 'confirm_cart':
        const confirmResult = await confirmAddToCart(req.body.productId, req.body.quantity, userId);
        response = confirmResult.response;
        break;
      case 'order_status':
        const orderResult = await generateOrderStatusResponse(pedidos, userId);
        response = orderResult.response || orderResult;
        if (orderResult.action) {
          responseData.action = orderResult.action;
          responseData.orders = orderResult.orders;
        }
        break;
      case 'recommendations':
        const recResult = await generateRecommendations(pedidos, productos);
        response = recResult.response || recResult;
        if (recResult.action) {
          responseData.action = recResult.action;
          responseData.products = recResult.products;
        }
        break;
      case 'price_query':
        response = await generatePriceResponse(message, productos);
        break;
      case 'show_cart':
        const showCartResult = await showCartContents(userId);
        response = showCartResult.response;
        if (showCartResult.action) {
          responseData.action = showCartResult.action;
          responseData.cart = showCartResult.cart;
        }
        break;
      case 'remove_from_cart':
        const removeResult = await processRemoveFromCart(message, userId);
        response = removeResult.response;
        break;
      case 'clear_cart':
        const clearResult = await clearCart(userId);
        response = clearResult.response;
        break;
      case 'select_option':
        const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
        console.log('📋 Estado del carrito:', carrito ? {
          tiene_items: carrito.items ? carrito.items.length : 0,
          tiene_ubicacion: !!carrito.ubicacion_seleccionada
        } : 'No existe');
        
        let optionResult;
        
        if (carrito && carrito.ubicacion_seleccionada) {
          // Ya tiene ubicación, procesar selección de facturación
          console.log('🧾 Procesando selección de facturación');
          optionResult = await processBillingSelection(message, userId);
        } else {
          // No tiene ubicación, procesar selección de ubicación
          console.log('🏠 Procesando selección de ubicación');
          optionResult = await processLocationSelection(message, userId);
        }
        
        response = optionResult.response;
        if (optionResult.action) {
          responseData.action = optionResult.action;
          responseData.ubicaciones = optionResult.ubicaciones;
          responseData.facturas = optionResult.facturas;
        }
        break;
      case 'support':
        response = generateSupportResponse();
        break;
      default:
        // Usar respuesta de Cohere
        break;
    }
    
    responseData.response = response;
    
    console.log('📦 Respuesta final del chatbot:', responseData);
    
    res.json(responseData);
  } catch (error) {
    console.error('Error en chatbot:', error);
    res.status(500).json({ error: 'Error procesando mensaje' });
  }
});

function detectIntent(message) {
  // Cancelar - solo cuando es explícito
  if (message === 'cancelar' || message === 'no' || message === 'mejor no' || message.includes('cancelar operación')) {
    return 'cancel';
  }
  
  // Catálogo y productos
  if (message.includes('productos') || message.includes('catálogo') || message.includes('que tienes') || message.includes('mostrar')) {
    return 'catalog';
  }
  
  // Ver carrito
  if (message.includes('carrito') && !message.includes('vaciar') && !message.includes('agregar') && !message.includes('eliminar')) {
    return 'show_cart';
  }
  
  // Eliminar del carrito
  if ((message.includes('eliminar') || message.includes('quitar') || message.includes('remover')) && 
      message.includes('carrito')) {
    return 'remove_from_cart';
  }
  
  // Vaciar carrito
  if (message.includes('vaciar carrito') || message.includes('limpiar carrito') || message.includes('vaciar')) {
    return 'clear_cart';
  }
  
  // Agregar al carrito - Mejorado con más variaciones
  if ((message.includes('quiero') || message.includes('agregar') || message.includes('añadir') || message.includes('agrega')) && 
      (message.includes('fideo') || message.includes('nido') || message.includes('pasta') || 
       message.includes('harina') || message.includes('galleta') || message.includes('avena') ||
       message.includes('waff') || message.includes('waffle') || message.includes('waf') || message.includes('wafs') ||
       message.includes('chocolate') || message.includes('choco') || message.includes('queque') || message.includes('cake') ||
       message.includes('vainilla') || message.includes('vanilla'))) {
    return 'add_to_cart';
  }
  
  // Detectar números seguidos de productos (ej: "2 wafs chocolate")
  if (/\d+\s*(fideo|nido|pasta|harina|galleta|avena|waff|waffle|waf|wafs|chocolate|choco|queque|cake|vainilla|vanilla)/.test(message)) {
    return 'add_to_cart';
  }
  
  // Generar pedido
  if (message.includes('generar pedido') || message.includes('eso es todo') || 
      message.includes('finalizar') || message.includes('confirmar pedido')) {
    return 'add_to_cart';
  }
  
  // Selección de ubicación o facturación
  if (message.includes('opción') || /^\d+$/.test(message.trim()) || 
      message.toLowerCase().includes('opcion') || message.match(/opción\s*\d+/i)) {
    console.log('🎯 Intent detectado: select_option para mensaje:', message);
    return 'select_option';
  }
  
  // Confirmar agregar al carrito
  if (message.includes('agregar al carrito') || message.includes('sí') || message.includes('confirmar')) {
    return 'confirm_cart';
  }
  
  // Estado del pedido
  if (message.includes('pedido') || message.includes('estado') || message.includes('donde está') ||
      message.includes('seguimiento') || message.includes('ubicación')) {
    return 'order_status';
  }
  
  // Recomendaciones
  if (message.includes('recomienda') || message.includes('sugerir') || message.includes('qué me aconsejas')) {
    return 'recommendations';
  }
  
  // Soporte
  if (message.includes('ayuda') || message.includes('soporte') || message.includes('problema') ||
      message.includes('error') || message.includes('no funciona')) {
    return 'support';
  }
  
  // Precios específicos
  if (message.includes('cuánto cuesta') || message.includes('precio') || message.includes('vale')) {
    return 'price_query';
  }
  
  return 'general';
}

function generateCatalogResponse(productos) {
  // Filtrar solo productos activos y con stock > 0
  const productosDisponibles = productos.filter(p => 
    p.disponible === true && 
    p.estado !== false && 
    (p.stock === undefined || p.stock > 0)
  );
  
  let response = '🍝 **Nuestro Catálogo de Fideos:**\n\n';
  productosDisponibles.forEach(p => {
    response += `• **${p.nombre}** - Bs.${p.precio}\n  ${p.descripcion}\n\n`;
  });
  response += '¿Te interesa algún producto en particular? 😊';
  return response;
}

async function processCartRequest(message, productos, userId) {
  // Detectar si quiere generar pedido
  if (message.includes('generar pedido') || message.includes('eso es todo') || message.includes('finalizar')) {
    return await generateOrderFromCart(userId);
  }
  
  // Mejorar el patrón para capturar "quiero dos wafs vainilla"
  let match = message.match(/(\d+)\s*(.+)/i);
  
  // Si no encuentra números, buscar palabras numéricas
  if (!match) {
    const numberWords = {
      'un': 1, 'una': 1, 'uno': 1,
      'dos': 2, 'tres': 3, 'cuatro': 4, 'cinco': 5,
      'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10
    };
    
    for (const [word, num] of Object.entries(numberWords)) {
      if (message.includes(word)) {
        const productPart = message.replace(new RegExp(`.*${word}\\s*`, 'i'), '').trim();
        if (productPart) {
          match = [message, num.toString(), productPart];
          break;
        }
      }
    }
  }
  if (match && userId) {
    const cantidad = parseInt(match[1]);
    const productName = match[2].toLowerCase().trim();
    
    console.log('🔍 Buscando producto:', { cantidad, productName });
    
    // Filtrar productos disponibles
    const productosDisponibles = productos.filter(p => 
      p.disponible === true && 
      p.estado !== false && 
      (p.stock === undefined || p.stock > 0)
    );
    
    // Búsqueda mejorada de productos
    let producto = null;
    
    // 1. Búsqueda exacta por nombre
    producto = productosDisponibles.find(p => 
      p.nombre.toLowerCase().includes(productName)
    );
    
    // 2. Búsqueda por palabras clave mejorada
    if (!producto) {
      const keywords = {
        'fideo': ['fideo', 'nido', 'pasta', 'fideos'],
        'harina': ['harina', 'trigo'],
        'galleta': ['galleta', 'cookie', 'galletas'],
        'avena': ['avena', 'cereal'],
        'queque': ['queque', 'cake', 'torta'],
        'waff': ['waff', 'waffle', 'waf', 'wafle', 'wafs'],
        'chocolate': ['chocolate', 'cacao', 'choco'],
        'vainilla': ['vainilla', 'vanilla', 'vain']
      };
      
      for (const [category, terms] of Object.entries(keywords)) {
        if (terms.some(term => productName.includes(term))) {
          producto = productosDisponibles.find(p => {
            const nombre = p.nombre.toLowerCase();
            const descripcion = (p.descripcion || '').toLowerCase();
            return nombre.includes(category) || descripcion.includes(category) ||
                   terms.some(term => nombre.includes(term) || descripcion.includes(term));
          });
          if (producto) break;
        }
      }
    }
    
    // 3. Búsqueda fuzzy mejorada
    if (!producto) {
      producto = productosDisponibles.find(p => {
        const nombre = p.nombre.toLowerCase();
        const descripcion = (p.descripcion || '').toLowerCase();
        const fullText = nombre + ' ' + descripcion;
        
        // Buscar coincidencias con errores de tipeo comunes
        const variations = [
          productName,
          productName.replace('wafs', 'waffle'),
          productName.replace('waf', 'waffle'),
          productName.replace('vainilla', 'vanilla'),
          productName.replace('choco', 'chocolate')
        ];
        
        return variations.some(variation => {
          const words = variation.split(' ');
          return words.some(word => {
            if (word.length < 3) return false;
            return fullText.includes(word) || 
                   fullText.includes(word.substring(0, 4)) ||
                   fullText.includes(word.substring(0, 3));
          });
        });
      });
    }
    
    // 4. Búsqueda por similitud de sonido (para errores de tipeo)
    if (!producto) {
      producto = productosDisponibles.find(p => {
        const nombre = p.nombre.toLowerCase();
        const descripcion = (p.descripcion || '').toLowerCase();
        const fullText = nombre + ' ' + descripcion;
        
        // Buscar coincidencias fonéticas
        const phoneticMatches = [
          { input: 'wafs', target: 'waffle' },
          { input: 'waf', target: 'waffle' },
          { input: 'vainilla', target: 'vanilla' },
          { input: 'choco', target: 'chocolate' },
          { input: 'fideo', target: 'nido' }
        ];
        
        return phoneticMatches.some(match => {
          if (productName.includes(match.input)) {
            return fullText.includes(match.target);
          }
          return false;
        });
      });
    }
    
    if (producto) {
      console.log('✅ Producto encontrado:', producto.nombre);
      return {
        response: `🛒 **${producto.nombre}** - Bs.${producto.precio}\n${producto.descripcion}\n\n¿Deseas agregar ${cantidad} unidades a tu carrito?`,
        action: 'confirm_add_to_cart',
        product: producto,
        quantity: cantidad
      };
    } else {
      console.log('❌ Producto no encontrado para:', productName);
      // Sugerir productos similares basados en palabras clave
      let sugerencias = [];
      
      if (productName.includes('waff') || productName.includes('waf')) {
        sugerencias = productosDisponibles.filter(p => 
          p.nombre.toLowerCase().includes('waffle') || 
          p.descripcion?.toLowerCase().includes('waffle')
        );
      } else if (productName.includes('chocolate') || productName.includes('choco')) {
        sugerencias = productosDisponibles.filter(p => 
          p.nombre.toLowerCase().includes('chocolate') || 
          p.descripcion?.toLowerCase().includes('chocolate')
        );
      } else if (productName.includes('vainilla') || productName.includes('vanilla')) {
        sugerencias = productosDisponibles.filter(p => 
          p.nombre.toLowerCase().includes('vainilla') || 
          p.descripcion?.toLowerCase().includes('vainilla')
        );
      }
      
      if (sugerencias.length === 0) {
        sugerencias = productosDisponibles.slice(0, 3);
      }
      
      let response = `No encontré "${productName}". ¿Quisiste decir alguno de estos?\n\n`;
      sugerencias.slice(0, 3).forEach(p => {
        response += `• **${p.nombre}** - Bs.${p.precio}\n`;
      });
      response += '\nPuedes decir: "Quiero 2 ' + sugerencias[0].nombre + '"';
      
      return { response };
    }
  }
  
  return { response: 'No pude identificar el producto. ¿Podrías ser más específico? Ejemplo: "Quiero 2 fideos nidos"' };
}

async function confirmAddToCart(productId, cantidad, userId) {
  console.log('🛒 Confirmando agregar al carrito:', { productId, cantidad, userId });
  
  if (!userId) {
    return { response: 'Error: Usuario no identificado. Inicia sesión para agregar productos.' };
  }
  
  const producto = await db.collection('productos').findOne({ _id: new ObjectId(productId) });
  if (!producto) {
    return { response: 'Producto no encontrado en la base de datos.' };
  }
  
  try {
    // Agregar al carrito temporal del chatbot
    const result = await db.collection('carrito_temporal').updateOne(
      { usuario_id: userId },
      { 
        $push: { 
          items: {
            producto_id: producto._id,
            nombre: producto.nombre,
            precio: producto.precio,
            cantidad: cantidad,
            subtotal: producto.precio * cantidad,
            agregado_en: new Date()
          }
        },
        $set: { updatedAt: new Date() }
      },
      { upsert: true }
    );
    
    console.log('✅ Producto agregado al carrito temporal:', result);
    
    return {
      response: `✅ ¡Agregado! ${cantidad} ${producto.nombre} en tu carrito.\n💰 Subtotal: Bs.${(producto.precio * cantidad).toFixed(2)}\n\n¿Algo más o generar pedido?`,
      action: 'added_to_cart'
    };
  } catch (error) {
    console.error('❌ Error agregando al carrito:', error);
    return { response: 'Error al agregar al carrito. Inténtalo nuevamente.' };
  }
}

async function generateOrderFromCart(userId) {
  if (!userId) {
    return { response: 'Necesitas iniciar sesión para generar un pedido.' };
  }
  
  const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
  if (!carrito || !carrito.items || carrito.items.length === 0) {
    return { response: 'Tu carrito está vacío. Agrega algunos productos primero.' };
  }
  
  // Verificar si tiene ubicaciones registradas
  const ubicaciones = await db.collection('ubicaciones')
    .find({ user_id: new ObjectId(userId) })
    .sort({ es_principal: -1, createdAt: -1 })
    .toArray();
  
  if (ubicaciones.length === 0) {
    return {
      response: '📍 Para generar el pedido necesitas registrar una dirección de entrega.\n\n¿Deseas ir a registrar una ubicación?',
      action: 'need_location'
    };
  }
  
  // Mostrar ubicaciones disponibles
  let response = '📍 **Selecciona la dirección de entrega:**\n\n';
  ubicaciones.forEach((ubicacion, index) => {
    response += `**Opción ${index + 1}:** ${ubicacion.nombre}\n`;
    response += `📍 ${ubicacion.direccion}\n`;
    if (ubicacion.referencia) {
      response += `📝 Ref: ${ubicacion.referencia}\n`;
    }
    response += '\n';
  });
  
  response += 'Puedes escribir:\n';
  response += '• "Opción 1" o "1"\n';
  response += '• El nombre de la ubicación\n';
  
  return {
    response,
    action: 'select_location',
    ubicaciones: ubicaciones
  };
}

async function processLocationAndRequestBilling(message, userId) {
  const ubicaciones = await db.collection('ubicaciones')
    .find({ user_id: new ObjectId(userId) })
    .sort({ es_principal: -1, createdAt: -1 })
    .toArray();
  
  let ubicacionSeleccionada = null;
  
  // Buscar por número de opción
  const numeroMatch = message.match(/opción\s*(\d+)|(\d+)/i);
  if (numeroMatch) {
    const numero = parseInt(numeroMatch[1] || numeroMatch[2]);
    if (numero >= 1 && numero <= ubicaciones.length) {
      ubicacionSeleccionada = ubicaciones[numero - 1];
    }
  }
  
  // Buscar por nombre
  if (!ubicacionSeleccionada) {
    ubicacionSeleccionada = ubicaciones.find(u => 
      u.nombre.toLowerCase().includes(message.toLowerCase())
    );
  }
  
  if (!ubicacionSeleccionada) {
    return {
      response: 'No encontré esa ubicación. Por favor selecciona una opción válida.',
      action: 'select_location',
      ubicaciones: ubicaciones
    };
  }
  
  console.log('✅ Ubicación seleccionada:', ubicacionSeleccionada.nombre);
  
  // Guardar ubicación seleccionada temporalmente
  await db.collection('carrito_temporal').updateOne(
    { usuario_id: userId },
    { $set: { ubicacion_seleccionada: ubicacionSeleccionada, updatedAt: new Date() } }
  );
  
  // Verificar facturas disponibles
  const facturas = await db.collection('facturas')
    .find({ user_id: new ObjectId(userId) })
    .sort({ es_principal: -1, createdAt: -1 })
    .toArray();
  
  console.log('📋 Facturas encontradas:', facturas.length);
  
  if (facturas.length === 0) {
    return {
      response: '🧾 Para generar el pedido necesitas registrar datos de facturación (NIT/Razón Social).\n\n¿Deseas ir a registrar datos de facturación?',
      action: 'need_billing'
    };
  }
  
  // Mostrar facturas disponibles
  let response = `✅ Dirección seleccionada: **${ubicacionSeleccionada.nombre}**\n\n🧾 **Ahora selecciona los datos de facturación:**\n\n`;
  facturas.forEach((factura, index) => {
    response += `**Opción ${index + 1}:** ${factura.razon_social}\n`;
    response += `🆔 NIT: ${factura.nit}\n\n`;
  });
  
  response += 'Puedes escribir:\n';
  response += '• "Opción 1" o "1"\n';
  response += '• El nombre de la razón social\n';
  
  console.log('✅ Retornando acción select_billing con', facturas.length, 'facturas');
  
  return {
    response,
    action: 'select_billing',
    facturas: facturas
  };
}

async function processLocationSelection(message, userId) {
  console.log('🏠 Procesando selección de ubicación:', message);
  return await processLocationAndRequestBilling(message, userId);
}

async function processBillingSelection(message, userId) {
  console.log('🧾 Iniciando processBillingSelection:', { message, userId });
  
  if (!userId) {
    return { response: 'Necesitas iniciar sesión.' };
  }
  
  const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
  console.log('📋 Carrito en billing selection:', carrito ? {
    tiene_items: carrito.items ? carrito.items.length : 0,
    ubicacion_seleccionada: carrito.ubicacion_seleccionada ? carrito.ubicacion_seleccionada.nombre : null
  } : 'No existe');
  
  if (!carrito || !carrito.ubicacion_seleccionada) {
    console.log('❌ Error: No hay ubicación seleccionada');
    return { response: 'Error: No se encontró la ubicación seleccionada. Intenta nuevamente.' };
  }
  
  const facturas = await db.collection('facturas')
    .find({ user_id: new ObjectId(userId) })
    .sort({ es_principal: -1, createdAt: -1 })
    .toArray();
  
  let facturaSeleccionada = null;
  
  // Buscar por número de opción
  const numeroMatch = message.match(/opción\s*(\d+)|(\d+)/i);
  if (numeroMatch) {
    const numero = parseInt(numeroMatch[1] || numeroMatch[2]);
    if (numero >= 1 && numero <= facturas.length) {
      facturaSeleccionada = facturas[numero - 1];
    }
  }
  
  // Buscar por nombre de razón social
  if (!facturaSeleccionada) {
    facturaSeleccionada = facturas.find(f => 
      f.razon_social.toLowerCase().includes(message.toLowerCase())
    );
  }
  
  if (!facturaSeleccionada) {
    return {
      response: 'No encontré esos datos de facturación. Por favor selecciona una opción válida.',
      action: 'select_billing',
      facturas: facturas
    };
  }
  
  // Generar pedido con ubicación y factura seleccionadas
  const ubicacionSeleccionada = carrito.ubicacion_seleccionada;
  const total = carrito.items.reduce((sum, item) => sum + item.subtotal, 0);
  const totalItems = carrito.items.reduce((sum, item) => sum + item.cantidad, 0);
  
  const pedido = {
    cliente_id: new ObjectId(userId),
    ubicacion_id: ubicacionSeleccionada._id,
    factura_id: facturaSeleccionada._id,
    items: carrito.items.map(item => ({
      producto_id: item.producto_id,
      cantidad: item.cantidad,
      precio_unit: item.precio,
      producto: { nombre: item.nombre }
    })),
    datos_ubicacion: {
      nombre: ubicacionSeleccionada.nombre,
      direccion: ubicacionSeleccionada.direccion,
      referencia: ubicacionSeleccionada.referencia,
      latitud: ubicacionSeleccionada.latitud,
      longitud: ubicacionSeleccionada.longitud
    },
    datos_factura: {
      razon_social: facturaSeleccionada.razon_social,
      nit: facturaSeleccionada.nit,
      telefono: facturaSeleccionada.telefono,
      email: facturaSeleccionada.email
    },
    total: total,
    total_items: totalItems,
    estado: 'PENDIENTE',
    observaciones: 'Pedido generado desde chatbot',
    createdAt: new Date(),
    updatedAt: new Date()
  };
  
  const result = await db.collection('pedidos').insertOne(pedido);
  
  // Limpiar carrito temporal
  await db.collection('carrito_temporal').deleteOne({ usuario_id: userId });
  
  return {
    response: `🎉 ¡Pedido generado exitosamente!\n\n📦 ID: #${result.insertedId.toString().substring(0, 8)}\n💰 Total: Bs.${total.toFixed(2)}\n📊 ${totalItems} productos\n📍 Entrega: ${ubicacionSeleccionada.nombre}\n🧾 Factura: ${facturaSeleccionada.razon_social}\n\n✅ Tu pedido está siendo procesado y será asignado a un conductor pronto.`,
    action: 'order_generated',
    orderId: result.insertedId
  };
}

async function generatePriceResponse(message, productos) {
  const productMatch = message.match(/(fideo|nido|pasta|harina|galleta|avena|queque)/i);
  if (productMatch) {
    const productName = productMatch[1].toLowerCase();
    const producto = productos.find(p => 
      p.nombre.toLowerCase().includes(productName) ||
      p.descripcion?.toLowerCase().includes(productName)
    );
    
    if (producto) {
      return `💰 **${producto.nombre}** cuesta Bs.${producto.precio}\n📝 ${producto.descripcion}\n\n¿Te gustaría agregarlo al carrito?`;
    }
  }
  
  return 'Por favor especifica qué producto te interesa. Ejemplo: "¿Cuánto cuesta fideos?"';
}

function generateSupportResponse() {
  return `🛠️ **Centro de Soporte La Suprema**\n\n¿En qué puedo ayudarte?\n\n• Problemas con pedidos\n• Información de productos\n• Cambios en tu cuenta\n• Reportar problemas técnicos\n\nTambién puedes contactarnos:\n📞 Teléfono: 123-456-789\n📧 Email: soporte@lasupremafideos.com\n\nDescribe tu problema y te ayudaré a resolverlo.`;
}

async function generateOrderStatusResponse(pedidos, userId) {
  if (!userId || pedidos.length === 0) {
    return 'No tienes pedidos recientes. ¿Te gustaría hacer un pedido? 😊';
  }
  
  const ultimoPedido = pedidos[0];
  let response = `📦 **Estado de tu último pedido:**\n\n`;
  response += `• ID: #${ultimoPedido._id.toString().substring(0, 8)}\n`;
  response += `• Estado: ${ultimoPedido.estado}\n`;
  response += `• Total: Bs.${ultimoPedido.total}\n\n`;
  
  switch (ultimoPedido.estado) {
    case 'PENDIENTE':
      response += '⏳ Tu pedido está siendo procesado.';
      break;
    case 'EN PROCESO':
      response += '👨‍🍳 Tu pedido está siendo preparado.';
      break;
    case 'CONFIRMADO':
      response += '✅ Tu pedido ha sido confirmado y será asignado a un conductor pronto.';
      break;
    case 'EN CAMINO':
      response += '🚗 ¡Tu pedido está en camino! El conductor se dirige hacia ti.';
      break;
    case 'ENTREGADO':
      response += '🎉 ¡Tu pedido ha sido entregado! Esperamos que lo disfrutes.';
      break;
  }
  
  return {
    response,
    action: 'show_orders'
  };
}

async function showCartContents(userId) {
  if (!userId) {
    return { response: 'Necesitas iniciar sesión para ver tu carrito.' };
  }
  
  const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
  
  if (!carrito || !carrito.items || carrito.items.length === 0) {
    return { response: '🛒 Tu carrito está vacío.\n\n¿Te gustaría ver nuestro catálogo?' };
  }
  
  const total = carrito.items.reduce((sum, item) => sum + item.subtotal, 0);
  const totalItems = carrito.items.reduce((sum, item) => sum + item.cantidad, 0);
  
  let response = `🛒 **Tu Carrito (${totalItems} productos):**\n\n`;
  
  carrito.items.forEach((item, index) => {
    response += `${index + 1}. **${item.nombre}**\n`;
    response += `   Cantidad: ${item.cantidad} x Bs.${item.precio}\n`;
    response += `   Subtotal: Bs.${item.subtotal.toFixed(2)}\n\n`;
  });
  
  response += `💰 **Total: Bs.${total.toFixed(2)}**\n\n`;
  response += '¿Deseas generar el pedido o modificar algo?';
  
  return {
    response,
    action: 'show_cart_items',
    cart: carrito.items
  };
}

async function processRemoveFromCart(message, userId) {
  if (!userId) {
    return { response: 'Necesitas iniciar sesión para modificar tu carrito.' };
  }
  
  // Extraer número del producto a eliminar
  const match = message.match(/(\d+)/);
  if (match) {
    const itemIndex = parseInt(match[1]) - 1;
    
    const carrito = await db.collection('carrito_temporal').findOne({ usuario_id: userId });
    
    if (carrito && carrito.items && carrito.items[itemIndex]) {
      const itemToRemove = carrito.items[itemIndex];
      
      // Eliminar el item del carrito
      carrito.items.splice(itemIndex, 1);
      
      await db.collection('carrito_temporal').updateOne(
        { usuario_id: userId },
        { $set: { items: carrito.items, updatedAt: new Date() } }
      );
      
      return {
        response: `✅ **${itemToRemove.nombre}** eliminado del carrito.\n\n¿Algo más?`
      };
    }
  }
  
  return {
    response: 'No pude identificar qué producto eliminar. Usa: "eliminar producto 1" o "quitar el 2"'
  };
}

async function clearCart(userId) {
  if (!userId) {
    return { response: 'Necesitas iniciar sesión para vaciar tu carrito.' };
  }
  
  await db.collection('carrito_temporal').deleteOne({ usuario_id: userId });
  
  return {
    response: '🗑️ Carrito vaciado correctamente.\n\n¿Te gustaría ver nuestro catálogo?'
  };
}

async function generateRecommendations(pedidos, productos) {
  // Filtrar productos con bajo stock (menos de 10 unidades)
  const productosLimitados = productos.filter(p => 
    p.disponible === true && 
    p.stock !== undefined && 
    p.stock > 0 && 
    p.stock <= 10
  );
  
  if (productosLimitados.length > 0) {
    let response = '🔥 **¡Productos con stock limitado!** Aprovecha antes de que se agoten:\n\n';
    
    productosLimitados.slice(0, 3).forEach(p => {
      response += `• **${p.nombre}** - Bs.${p.precio}\n`;
      response += `  📦 Solo quedan ${p.stock} unidades\n\n`;
    });
    
    response += '¿Te interesa alguno de estos productos?';
    
    return {
      response,
      action: 'limited_stock_products',
      products: productosLimitados.slice(0, 3)
    };
  }
  
  // Si no hay productos limitados, recomendar basado en historial
  if (pedidos.length === 0) {
    const random = productos.filter(p => p.disponible === true).slice(0, 3);
    let response = '🌟 **Te recomiendo estos productos populares:**\n\n';
    
    random.forEach(p => {
      response += `• **${p.nombre}** - Bs.${p.precio}\n`;
    });
    
    return {
      response,
      action: 'popular_products',
      products: random
    };
  }
  
  // Recomendar productos no comprados
  const productosComprados = pedidos.flatMap(p => p.items.map(i => i.producto?.nombre)).filter(Boolean);
  const noComprados = productos.filter(p => 
    p.disponible === true && 
    !productosComprados.includes(p.nombre)
  ).slice(0, 3);
  
  if (noComprados.length > 0) {
    let response = '🎯 **Basado en tu historial, te recomiendo:**\n\n';
    
    noComprados.forEach(p => {
      response += `• **${p.nombre}** - Bs.${p.precio}\n`;
    });
    
    return {
      response,
      action: 'personalized_products',
      products: noComprados
    };
  }
  
  return {
    response: 'Veo que ya has probado muchos de nuestros productos. ¡Eres un verdadero conocedor! 😊',
    action: 'no_recommendations'
  };
}

// ACTUALIZAR CONTRASEÑA
app.put('/auth/update-password', async (req, res) => {
  try {
    const { userId, currentPassword, newPassword } = req.body;
    
    const user = await db.collection('usuario').findOne({ _id: new ObjectId(userId) });
    if (!user) {
      return res.status(404).json({ error: 'Usuario no encontrado' });
    }
    
    const isValidPassword = user.contrasena.startsWith('$2b$') ? 
      await bcrypt.compare(currentPassword, user.contrasena) : 
      user.contrasena === currentPassword;
    
    if (!isValidPassword) {
      return res.status(400).json({ error: 'Contraseña actual incorrecta' });
    }
    
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    
    await db.collection('usuario').updateOne(
      { _id: new ObjectId(userId) },
      { 
        $set: { 
          contrasena: hashedPassword,
          updatedAt: new Date() 
        } 
      }
    );
    
    res.json({ message: 'Contraseña actualizada correctamente' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINT PARA OBTENER PEDIDO INDIVIDUAL (para tracking)
app.get('/pedidos/:pedidoId', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    const pedido = await db.collection('pedidos').findOne({ _id: new ObjectId(pedidoId) });
    
    if (!pedido) {
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }
    
    res.json(pedido);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINT PARA OBTENER UBICACIÓN DEL CONDUCTOR
app.get('/api/v1/pedidos/:pedidoId/ubicacion-conductor', async (req, res) => {
  try {
    const { pedidoId } = req.params;
    const pedido = await db.collection('pedidos').findOne(
      { _id: new ObjectId(pedidoId) },
      { projection: { ubicacion_conductor: 1, estado: 1 } }
    );
    
    if (!pedido) {
      return res.status(404).json({ error: 'Pedido no encontrado' });
    }
    
    res.json({
      ubicacion_conductor: pedido.ubicacion_conductor,
      estado: pedido.estado,
      timestamp: new Date()
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// INICIAR SERVIDOR CON CONFIGURACIÓN PARAMETRIZADA
app.listen(SERVER_PORT, '0.0.0.0', () => {
  console.log(`🚀 API corriendo en puerto ${SERVER_PORT}`);
  console.log(`🌐 Servidor accesible en: http://${SERVER_IP}:${SERVER_PORT}`);
  console.log(`📱 URL para la app móvil: http://${SERVER_IP}:${SERVER_PORT}`);
  console.log(`⚙️  Endpoint de configuración: http://${SERVER_IP}:${SERVER_PORT}/api/config`);
});