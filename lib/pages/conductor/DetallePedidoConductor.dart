import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/pedido_model.dart';
import '../../services/conductor_service.dart';
import '../../services/session_service.dart';
import 'EscanearQRFuncional.dart';
import 'EscanearQRCamara.dart';
import 'MapaUbicacionPedido.dart';
import 'MapaNavegacion.dart';
import 'dart:async';

class DetallePedidoConductor extends StatefulWidget {
  final PedidoModel pedido;

  const DetallePedidoConductor({super.key, required this.pedido});

  @override
  State<DetallePedidoConductor> createState() => _DetallePedidoConductorState();
}

class _DetallePedidoConductorState extends State<DetallePedidoConductor> {
  late PedidoModel pedido;
  bool isLoading = false;
  bool isSharingLocation = false;
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    pedido = widget.pedido;
    print('=== DETALLE PEDIDO CONDUCTOR ===');
    print('ID: ${pedido.id}');
    print('Estado: "${pedido.estado}"');
    print('Estado length: ${pedido.estado.length}');
    print('Estado toUpperCase: "${pedido.estado.toUpperCase()}"');
    print('================================');
    
    // Si el pedido está EN CAMINO, iniciar compartir ubicación automáticamente
    if (pedido.estado.trim().toUpperCase() == 'EN CAMINO') {
      _iniciarCompartirUbicacionAutomatico();
    }
  }

  @override
  void dispose() {
    _detenerCompartirUbicacion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido #${pedido.id?.substring(0, 8) ?? 'N/A'}'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEstadoCard(),
            const SizedBox(height: 16),
            _buildUbicacionCard(),
            const SizedBox(height: 16),
            _buildProductosCard(),
            const SizedBox(height: 16),
            if (pedido.observaciones != null && pedido.observaciones!.isNotEmpty)
              _buildComentariosCard(),
            if (pedido.observaciones != null && pedido.observaciones!.isNotEmpty)
              const SizedBox(height: 16),
            _buildTotalCard(),
            const SizedBox(height: 24),
            _buildAccionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _getEstadoIcon(pedido.estado),
              color: _getEstadoColor(pedido.estado),
              size: 32,
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Estado del Pedido', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(
                  pedido.estado.trim(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getEstadoColor(pedido.estado),
                  ),
                ),
                Text(
                  'Debug: "${pedido.estado}" (${pedido.estado.length} chars)',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUbicacionCard() {
    if (pedido.datosUbicacion == null) return const SizedBox();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.location_on, color: Colors.red),
                SizedBox(width: 8),
                Text('Dirección de Entrega', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(pedido.datosUbicacion!.direccion),
            if (pedido.datosUbicacion!.referencia != null) ...[
              const SizedBox(height: 4),
              Text('Ref: ${pedido.datosUbicacion!.referencia}', style: const TextStyle(color: Colors.grey)),
            ],
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _verMapaUbicacion(),
              icon: const Icon(Icons.map, size: 18),
              label: const Text('Ver en Mapa'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _verMapaUbicacion() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapaUbicacionPedido(pedido: pedido),
      ),
    );
  }

  void _verNavegacion() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapaNavegacion(pedido: pedido),
      ),
    );
  }

  Widget _buildProductosCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Productos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ...pedido.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('${item.producto.nombre} x${item.cantidad}'),
                  ),
                  Text('Bs. ${item.precio.toStringAsFixed(2)}'),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total a Cobrar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
              'Bs. ${pedido.total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccionButton() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    print('=== BOTÓN DE ACCIÓN DEBUG ===');
    print('Estado original: "${pedido.estado}"');
    print('Estado length: ${pedido.estado.length}');
    print('Estado bytes: ${pedido.estado.codeUnits}');
    print('Estado trimmed: "${pedido.estado.trim()}"');
    print('Estado toUpperCase: "${pedido.estado.trim().toUpperCase()}"');
    
    final estadoLimpio = pedido.estado.trim().toUpperCase();
    print('Estado final para switch: "$estadoLimpio"');
    print('¿Es EN PROCESO?: ${estadoLimpio == "EN PROCESO"}');
    print('¿Es CONFIRMADO?: ${estadoLimpio == "CONFIRMADO"}');
    print('¿Es EN CAMINO?: ${estadoLimpio == "EN CAMINO"}');
    print('============================');
    
    switch (estadoLimpio) {
      case 'EN PROCESO':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _confirmarPedido,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Confirmar Pedido', style: TextStyle(fontSize: 16)),
          ),
        );
      
      case 'CONFIRMADO':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _marcarEnCamino,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Marcar En Camino', style: TextStyle(fontSize: 16)),
          ),
        );
      
      case 'EN CAMINO':
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _verNavegacion,
                icon: const Icon(Icons.navigation, size: 18),
                label: const Text('Ver Mi Ubicación', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSharingLocation ? _detenerCompartirUbicacion : _iniciarCompartirUbicacion,
                icon: Icon(
                  isSharingLocation ? Icons.gps_off : Icons.gps_fixed,
                  size: 18,
                ),
                label: Text(
                  isSharingLocation ? 'Detener Ubicación' : 'Compartir Ubicación',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSharingLocation ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _escanearQR,
                icon: const Icon(Icons.qr_code_scanner, size: 18),
                label: const Text('Escanear Ticket QR', style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        );
      
      case 'ENTREGADO':
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green),
          ),
          child: const Text(
            'Pedido Entregado',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        );
      
      default:
        print('ENTRANDO EN DEFAULT - Estado no reconocido: "$estadoLimpio"');
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Column(
                children: [
                  Text(
                    'Estado no reconocido',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  Text(
                    'Original: "${pedido.estado}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                  Text(
                    'Procesado: "$estadoLimpio"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Botones de prueba
            ElevatedButton(
              onPressed: _confirmarPedido,
              child: const Text('FORZAR Confirmar'),
            ),
          ],
        );
    }
  }

  Future<void> _confirmarPedido() async {
    setState(() => isLoading = true);
    
    final success = await ConductorService.confirmarPedido(pedido.id!);
    
    if (success) {
      setState(() {
        pedido = PedidoModel(
          id: pedido.id,
          clienteId: pedido.clienteId,
          conductorId: pedido.conductorId,
          estado: 'CONFIRMADO',
          items: pedido.items,
          observaciones: pedido.observaciones,
          ubicacionEntrega: pedido.ubicacionEntrega,
          ubicacionId: pedido.ubicacionId,
          facturaId: pedido.facturaId,
          montoUnitario: pedido.montoUnitario,
          totalImporte: pedido.totalImporte,
          totalItems: pedido.totalItems,
          createdAt: pedido.createdAt,
          updatedAt: pedido.updatedAt,
          datosUbicacion: pedido.datosUbicacion,
          datosFactura: pedido.datosFactura,
          ubicacionConductor: pedido.ubicacionConductor,
          total: pedido.total,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido confirmado correctamente')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al confirmar pedido')),
      );
    }
    
    setState(() => isLoading = false);
  }

  Future<void> _marcarEnCamino() async {
    // Primero solicitar permisos de ubicación
    final hasPermission = await _solicitarPermisoUbicacion();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se requiere activar el GPS para marcar en camino'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);
    
    try {
      // Obtener ubicación actual
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Marcar en camino con ubicación
      final success = await ConductorService.cambiarEstadoPedido(
        pedido.id!, 
        'en_camino',
        ubicacionConductor: {
          'latitud': position.latitude,
          'longitud': position.longitude,
        },
      );
      
      if (success) {
        setState(() {
          pedido = PedidoModel(
            id: pedido.id,
            clienteId: pedido.clienteId,
            conductorId: pedido.conductorId,
            estado: 'EN CAMINO',
            items: pedido.items,
            observaciones: pedido.observaciones,
            ubicacionEntrega: pedido.ubicacionEntrega,
            ubicacionId: pedido.ubicacionId,
            facturaId: pedido.facturaId,
            montoUnitario: pedido.montoUnitario,
            totalImporte: pedido.totalImporte,
            totalItems: pedido.totalItems,
            createdAt: pedido.createdAt,
            updatedAt: pedido.updatedAt,
            datosUbicacion: pedido.datosUbicacion,
            datosFactura: pedido.datosFactura,
            ubicacionConductor: pedido.ubicacionConductor,
            total: pedido.total,
          );
        });
        
        // Iniciar compartir ubicación automáticamente
        _iniciarCompartirUbicacion();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido marcado en camino - Compartiendo ubicación automáticamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al marcar en camino')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error obteniendo ubicación: $e')),
      );
    }
    
    setState(() => isLoading = false);
  }

  Future<bool> _solicitarPermisoUbicacion() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verificar si el servicio de ubicación está habilitado
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Mostrar diálogo para activar GPS
      final activar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('GPS Desactivado'),
          content: const Text('Para marcar el pedido en camino necesitas activar el GPS para compartir tu ubicación con el cliente.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
                Geolocator.openLocationSettings();
              },
              child: const Text('Activar GPS'),
            ),
          ],
        ),
      );
      return activar ?? false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permisos de Ubicación'),
          content: const Text('Los permisos de ubicación están permanentemente denegados. Ve a configuración para habilitarlos.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return false;
    }

    return true;
  }



  Future<void> _escanearQR() async {
    final user = await SessionService.getCurrentUser();
    if (user?.id == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EscanearQRCamara(
          pedidoId: pedido.id!,
          conductorId: user!.id!,
        ),
      ),
    );

    if (result == true) {
      _detenerCompartirUbicacion();
      setState(() {
        pedido = PedidoModel(
          id: pedido.id,
          clienteId: pedido.clienteId,
          conductorId: pedido.conductorId,
          estado: 'ENTREGADO',
          items: pedido.items,
          observaciones: pedido.observaciones,
          ubicacionEntrega: pedido.ubicacionEntrega,
          ubicacionId: pedido.ubicacionId,
          facturaId: pedido.facturaId,
          montoUnitario: pedido.montoUnitario,
          totalImporte: pedido.totalImporte,
          totalItems: pedido.totalItems,
          createdAt: pedido.createdAt,
          updatedAt: pedido.updatedAt,
          datosUbicacion: pedido.datosUbicacion,
          datosFactura: pedido.datosFactura,
          ubicacionConductor: pedido.ubicacionConductor,
          total: pedido.total,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido entregado correctamente')),
      );
    }
  }

  void _iniciarCompartirUbicacionAutomatico() async {
    final hasPermission = await _solicitarPermisoUbicacion();
    if (hasPermission) {
      _iniciarCompartirUbicacion();
    }
  }

  void _iniciarCompartirUbicacion() async {
    if (isSharingLocation) return;
    
    // Verificar permisos antes de iniciar
    final hasPermission = await _solicitarPermisoUbicacion();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se requiere activar el GPS para compartir ubicación'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    setState(() => isSharingLocation = true);
    
    // Enviar ubicación inicial inmediatamente
    try {
      final position = await Geolocator.getCurrentPosition();
      await ConductorService.actualizarUbicacionTiempoReal(
        pedido.id!,
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      print('Error enviando ubicación inicial: $e');
    }
    
    // Iniciar timer para actualizaciones periódicas
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        final position = await Geolocator.getCurrentPosition();
        await ConductorService.actualizarUbicacionTiempoReal(
          pedido.id!,
          position.latitude,
          position.longitude,
        );
        print('Ubicación actualizada: ${position.latitude}, ${position.longitude}');
      } catch (e) {
        print('Error actualizando ubicación: $e');
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Compartiendo ubicación cada 10 segundos'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _detenerCompartirUbicacion() {
    if (_locationTimer != null) {
      _locationTimer!.cancel();
      _locationTimer = null;
    }
    
    if (isSharingLocation) {
      setState(() => isSharingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ubicación detenida'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Color _getEstadoColor(String estado) {
    final estadoLimpio = estado.trim().toUpperCase();
    switch (estadoLimpio) {
      case 'EN PROCESO': return Colors.orange;
      case 'CONFIRMADO': return Colors.blue;
      case 'EN CAMINO': return Colors.purple;
      case 'ENTREGADO': return Colors.green;
      default: return Colors.grey;
    }
  }

  Widget _buildComentariosCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.comment, color: Colors.blue),
                SizedBox(width: 8),
                Text('Comentarios del Cliente', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                pedido.observaciones!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getEstadoIcon(String estado) {
    final estadoLimpio = estado.trim().toUpperCase();
    switch (estadoLimpio) {
      case 'EN PROCESO': return Icons.work;
      case 'CONFIRMADO': return Icons.check_circle;
      case 'EN CAMINO': return Icons.local_shipping;
      case 'ENTREGADO': return Icons.done_all;
      default: return Icons.info;
    }
  }
}