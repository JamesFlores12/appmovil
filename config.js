// CONFIGURACIÓN DEL SERVIDOR - La Suprema App
// =============================================
// 
// CONFIGURACIÓN AUTOMÁTICA DE IP
// La IP se detecta automáticamente, pero puedes forzar una específica
// descomentando la línea FORCE_IP

const { getLocalIP } = require('./get_ip');

module.exports = {
  // 🔧 IP AUTOMÁTICA (detecta tu IP actual)
  SERVER_IP: process.env.FORCE_IP || getLocalIP(),
  SERVER_IP: '192.168.0.28', // IP forzada para coincidir con Flutter app
  
  // Puerto del servidor
  SERVER_PORT: process.env.PORT || 3005,
  
  // Configuración de base de datos
  MONGODB_URI: 'mongodb+srv://admin:Deadstroke12+@cluster0.fwlotxp.mongodb.net/?appName=Cluster0',
  DB_NAME: 'la_suprema',
  
  // Configuración de CORS (permite conexiones desde cualquier origen)
  CORS_ENABLED: true,
  
  // Configuración de logs
  ENABLE_LOGS: true
};