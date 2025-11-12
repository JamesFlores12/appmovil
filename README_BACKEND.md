# Backend Completo - La Suprema App

## Instalación y ejecución:

### 1. Instalar dependencias del backend
```bash
# Usar el package.json del backend
cp backend_package.json package_backend.json
cd backend_folder
npm install express mongodb cors nodemon
```

### 2. Ejecutar el servidor
```bash
node backend_complete.js
```

## Endpoints implementados:

### **Ubicaciones**
- `GET /api/v1/ubicaciones/:userId` - Obtener ubicaciones del usuario
- `POST /api/v1/ubicaciones` - Crear nueva ubicación
- `DELETE /api/v1/ubicaciones/:id` - Eliminar ubicación

### **Facturas**
- `GET /api/v1/facturas/:userId` - Obtener datos de facturación del usuario
- `POST /api/v1/facturas` - Crear nuevos datos de facturación
- `DELETE /api/v1/facturas/:id` - Eliminar datos de facturación

### **Pedidos (Actualizados)**
- `GET /api/v1/pedidos/:userId` - Obtener pedidos del usuario
- `POST /api/v1/pedidos` - Crear pedido con referencias a ubicación y factura

### **Tickets**
- `GET /api/v1/tickets/user/:userId` - Obtener tickets del usuario
- `GET /api/v1/tickets/:ticketId` - Obtener ticket específico
- `POST /api/v1/tickets` - Crear nuevo ticket

### **Autenticación**
- `POST /auth/login` - Iniciar sesión
- `PUT /auth/update-password` - Actualizar contraseña

### **Productos y Favoritos (Existentes)**
- `GET /api/v1/productos` - Obtener productos
- `GET /api/v1/categorias` - Obtener categorías
- `GET /api/v1/favoritos/:userId` - Obtener favoritos
- `POST /api/v1/favoritos` - Agregar a favoritos
- `DELETE /api/v1/favoritos/:userId/:productId` - Remover de favoritos

## Características del backend:

### **Manejo de Referencias**
- Los pedidos ahora incluyen `ubicacion_id` y `factura_id`
- Se mantienen datos embebidos para compatibilidad
- Consultas optimizadas con índices

### **Generación de Tickets**
- Tickets automáticos al crear pedidos
- Números únicos de ticket
- Datos completos de facturación y entrega

### **Conexión a Atlas**
- Usa tus credenciales reales de MongoDB Atlas
- Base de datos: `la_suprema`
- IP permitida: `0.0.0.0` (todas las IPs)

## Para usar:

1. Ejecuta `npm run update-schemas` para crear las colecciones
2. Ejecuta `node backend_complete.js` para iniciar el servidor
3. El servidor estará disponible en `http://192.168.1.212:3001`
4. Tu app Flutter ya está configurada para usar estos endpoints