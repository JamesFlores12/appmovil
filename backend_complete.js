const express = require('express');
const { MongoClient, ObjectId } = require('mongodb');
const cors = require('cors');

const app = express();
const PORT = 3001;

// Configuración MongoDB
const MONGO_URI = 'mongodb+srv://admin:Deadstroke12%2B@cluster0.fwlotxp.mongodb.net/?appName=Cluster0';
const DATABASE_NAME = 'la_suprema';

let db;

// Middleware
app.use(cors());
app.use(express.json());

// Conectar a MongoDB
MongoClient.connect(MONGO_URI)
  .then(client => {
    console.log('✅ Conectado a MongoDB Atlas');
    db = client.db(DATABASE_NAME);
  })
  .catch(error => console.error('❌ Error conectando a MongoDB:', error));

// ENDPOINTS PARA UBICACIONES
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

app.delete('/api/v1/ubicaciones/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await db.collection('ubicaciones').deleteOne({ _id: new ObjectId(id) });
    res.json({ message: 'Ubicación eliminada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINTS PARA FACTURAS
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

app.delete('/api/v1/facturas/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await db.collection('facturas').deleteOne({ _id: new ObjectId(id) });
    res.json({ message: 'Factura eliminada' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINTS PARA PEDIDOS ACTUALIZADOS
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

app.post('/api/v1/pedidos', async (req, res) => {
  try {
    // Obtener datos de ubicación y factura
    const ubicacion = req.body.ubicacion_id ? 
      await db.collection('ubicaciones').findOne({ _id: new ObjectId(req.body.ubicacion_id) }) : null;
    
    const factura = req.body.factura_id ? 
      await db.collection('facturas').findOne({ _id: new ObjectId(req.body.factura_id) }) : null;

    const pedido = {
      ...req.body,
      cliente_id: new ObjectId(req.body.cliente_id),
      ubicacion_id: req.body.ubicacion_id ? new ObjectId(req.body.ubicacion_id) : null,
      factura_id: req.body.factura_id ? new ObjectId(req.body.factura_id) : null,
      items: req.body.items.map(item => ({
        ...item,
        producto_id: new ObjectId(item.producto_id)
      })),
      // Datos embebidos para compatibilidad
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

// ENDPOINTS PARA TICKETS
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

// ENDPOINT PARA ACTUALIZAR CONTRASEÑA
app.put('/auth/update-password', async (req, res) => {
  try {
    const { userId, currentPassword, newPassword } = req.body;
    
    const user = await db.collection('users').findOne({ _id: new ObjectId(userId) });
    if (!user) {
      return res.status(404).json({ error: 'Usuario no encontrado' });
    }
    
    // Verificar contraseña actual (implementar bcrypt en producción)
    if (user.contrasena !== currentPassword) {
      return res.status(400).json({ error: 'Contraseña actual incorrecta' });
    }
    
    await db.collection('users').updateOne(
      { _id: new ObjectId(userId) },
      { 
        $set: { 
          contrasena: newPassword,
          updatedAt: new Date() 
        } 
      }
    );
    
    res.json({ message: 'Contraseña actualizada correctamente' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINTS EXISTENTES (mantener compatibilidad)
app.post('/auth/login', async (req, res) => {
  try {
    const { correo, contrasena } = req.body;
    const user = await db.collection('users').findOne({ correo });
    
    if (user && user.contrasena === contrasena) {
      res.json({ user });
    } else {
      res.status(401).json({ error: 'Credenciales incorrectas' });
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/v1/productos', async (req, res) => {
  try {
    // Optimizar consulta con proyección y índices
    const productos = await db.collection('productos')
      .find({}, {
        projection: {
          nombre: 1,
          precio: 1,
          descripcion: 1,
          imagen: 1,
          categoriaId: 1,
          disponible: 1
        }
      })
      .toArray();
    
    // Agregar headers de caché
    res.set({
      'Cache-Control': 'public, max-age=300', // 5 minutos
      'ETag': `"${Date.now()}"`
    });
    
    res.json(productos);
  } catch (error) {
    console.error('Error obteniendo productos:', error);
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/v1/categorias', async (req, res) => {
  try {
    const categorias = await db.collection('categorias').find({}).toArray();
    res.json(categorias);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.get('/api/v1/favoritos/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const favoritos = await db.collection('favoritos')
      .find({ userId: new ObjectId(userId) })
      .toArray();
    
    const productIds = favoritos.map(f => new ObjectId(f.productId));
    const productos = await db.collection('productos')
      .find({ _id: { $in: productIds } })
      .toArray();
    
    res.json(productos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/api/v1/favoritos', async (req, res) => {
  try {
    const { userId, productId } = req.body;
    const favorito = {
      userId: new ObjectId(userId),
      productId: new ObjectId(productId),
      createdAt: new Date()
    };
    
    await db.collection('favoritos').insertOne(favorito);
    res.json({ message: 'Agregado a favoritos' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.delete('/api/v1/favoritos/:userId/:productId', async (req, res) => {
  try {
    const { userId, productId } = req.params;
    await db.collection('favoritos').deleteOne({
      userId: new ObjectId(userId),
      productId: new ObjectId(productId)
    });
    res.json({ message: 'Removido de favoritos' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// ENDPOINTS PARA CHATBOT DINÁMICO
app.post('/api/v1/chatbot/message', async (req, res) => {
  try {
    const { message, userId } = req.body;
    
    // Análisis básico de intención
    const intent = analyzeIntent(message);
    let response = '';
    let action = null;
    let product = null;
    let quantity = null;

    switch (intent) {
      case 'catalog':
        const productos = await db.collection('productos').find({}).limit(5).toArray();
        response = `📋 Aquí tienes algunos productos disponibles:\n\n${productos.map(p => `• ${p.nombre} - $${p.precio}`).join('\n')}\n\n¿Te interesa alguno?`;
        break;
        
      case 'add_to_cart':
        const productMatch = await findProductInMessage(message, db);
        if (productMatch) {
          product = productMatch.product;
          quantity = productMatch.quantity;
          response = `🛒 ¿Confirmas agregar ${quantity} ${product.nombre} ($${product.precio} c/u) al carrito?`;
          action = 'confirm_add_to_cart';
        } else {
          response = '❓ No pude identificar el producto. ¿Podrías ser más específico?';
        }
        break;
        
      case 'order_status':
        if (userId) {
          const pedidos = await db.collection('pedidos')
            .find({ cliente_id: new ObjectId(userId) })
            .sort({ createdAt: -1 })
            .limit(1)
            .toArray();
          
          if (pedidos.length > 0) {
            const pedido = pedidos[0];
            response = `📦 Tu último pedido está: ${pedido.estado}\n\n${getStatusMessage(pedido.estado)}`;
          } else {
            response = '📦 No tienes pedidos registrados aún.';
          }
        } else {
          response = '🔐 Necesitas iniciar sesión para ver tus pedidos.';
        }
        break;
        
      case 'greeting':
        response = '¡Hola! 👋 Soy tu asistente de La Suprema. Puedo ayudarte con productos, pedidos y más. ¿Qué necesitas?';
        break;
        
      default:
        response = '🤔 No entendí completamente. Puedo ayudarte con:\n• Ver catálogo\n• Agregar productos\n• Estado de pedidos\n• Recomendaciones';
    }

    res.json({ response, intent, action, product, quantity });
  } catch (error) {
    res.status(500).json({ response: 'Error procesando mensaje', intent: 'error' });
  }
});

app.post('/api/v1/chatbot/confirm-cart', async (req, res) => {
  try {
    const { productId, quantity, userId } = req.body;
    
    // Aquí integrarías con tu servicio de carrito
    // Por ahora simulamos éxito
    const producto = await db.collection('productos').findOne({ _id: new ObjectId(productId) });
    
    if (producto) {
      res.json({ 
        response: `✅ ¡Perfecto! Agregué ${quantity} ${producto.nombre} a tu carrito.\n\nTotal: $${(producto.precio * quantity).toFixed(2)}` 
      });
    } else {
      res.json({ response: '❌ Producto no encontrado' });
    }
  } catch (error) {
    res.status(500).json({ response: 'Error agregando al carrito' });
  }
});

// Funciones auxiliares para el chatbot
function analyzeIntent(message) {
  const msg = message.toLowerCase();
  
  if (msg.includes('hola') || msg.includes('buenos') || msg.includes('buenas')) {
    return 'greeting';
  }
  if (msg.includes('catálogo') || msg.includes('productos') || msg.includes('ver') || msg.includes('mostrar')) {
    return 'catalog';
  }
  if (msg.includes('agregar') || msg.includes('quiero') || msg.includes('comprar') || /\d+/.test(msg)) {
    return 'add_to_cart';
  }
  if (msg.includes('pedido') || msg.includes('estado') || msg.includes('dónde') || msg.includes('ubicación')) {
    return 'order_status';
  }
  
  return 'general';
}

async function findProductInMessage(message, db) {
  const msg = message.toLowerCase();
  const quantityMatch = msg.match(/\d+/);
  const quantity = quantityMatch ? parseInt(quantityMatch[0]) : 1;
  
  const productos = await db.collection('productos').find({}).toArray();
  
  for (const producto of productos) {
    if (msg.includes(producto.nombre.toLowerCase()) || 
        msg.includes(producto.nombre.toLowerCase().split(' ')[0])) {
      return { product: producto, quantity };
    }
  }
  
  return null;
}

function getStatusMessage(estado) {
  switch (estado) {
    case 'EN PROCESO': return '⏳ Estamos preparando tu pedido';
    case 'CONFIRMADO': return '✅ Pedido confirmado, pronto saldrá';
    case 'EN CAMINO': return '🚗 Tu pedido está en camino';
    case 'ENTREGADO': return '📦 Pedido entregado exitosamente';
    default: return '📋 Estado actualizado';
  }
}

app.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Servidor ejecutándose en http://0.0.0.0:${PORT}`);
});