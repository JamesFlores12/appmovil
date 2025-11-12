import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import '../../../models/pedido_model.dart';
import '../../../services/conductor_service.dart';
import 'mapa_ubicacion_cliente.dart';

class DetallePedidoConductor extends StatefulWidget {
  final PedidoModel pedido;
  final VoidCallback? onEstadoChanged;

  const DetallePedidoConductor({
    super.key,
    required this.pedido,
    this.onEstadoChanged,
  });

  @override
  State<DetallePedidoConductor> createState() => _DetallePedidoConductorState();
}

class _DetallePedidoConductorState extends State<DetallePedidoConductor> {
  late PedidoModel pedido;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    pedido = widget.pedido;
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'confirmado':
        return Colors.blue;
      case 'en_camino':
        return Colors.indigo;
      case 'entregado':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String estado) {
    switch (estado.toLowerCase()) {
      case 'confirmado':
        return 'Confirmado';
      case 'en_camino':
        return 'En Camino';
      case 'entregado':
        return 'Entregado';
      default:
        return estado;
    }
  }

  Future<void> _cambiarAEnCamino() async {
    setState(() => isUpdating = true);

    try {
      // Obtener ubicación actual del conductor
      Position position = await Geolocator.getCurrentPosition();
      
      final ubicacionConductor = {
        'latitud': position.latitude,
        'longitud': position.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final success = await ConductorService.cambiarEstadoPedido(
        pedido.id!,
        'en_camino',
        ubicacionConductor: ubicacionConductor,
      );

      if (success) {
        setState(() {
          pedido = PedidoModel(
            id: pedido.id,
            clienteId: pedido.clienteId,
            conductorId: pedido.conductorId,
            estado: 'en_camino',
            items: pedido.items,
            observaciones: pedido.observaciones,
            ubicacionEntrega: pedido.ubicacionEntrega,
            ubicacionId: pedido.ubicacionId,
            facturaId: pedido.facturaId,
            montoUnitario: pedido.montoUnitario,
            totalImporte: pedido.totalImporte,
            totalItems: pedido.totalItems,
            createdAt: pedido.createdAt,
            updatedAt: DateTime.now(),
            datosUbicacion: pedido.datosUbicacion,
            datosFactura: pedido.datosFactura,
            total: pedido.total,
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido marcado como "En Camino"'),
            backgroundColor: Colors.green,
          ),
        );

        widget.onEstadoChanged?.call();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al actualizar el estado'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al obtener ubicación'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isUpdating = false);
    }
  }

  Future<void> _marcarComoEntregado() async {
    setState(() => isUpdating = true);

    try {
      final success = await ConductorService.cambiarEstadoPedido(
        pedido.id!,
        'entregado',
      );

      if (success) {
        setState(() {
          pedido = PedidoModel(
            id: pedido.id,
            clienteId: pedido.clienteId,
            conductorId: pedido.conductorId,
            estado: 'entregado',
            items: pedido.items,
            observaciones: pedido.observaciones,
            ubicacionEntrega: pedido.ubicacionEntrega,
            ubicacionId: pedido.ubicacionId,
            facturaId: pedido.facturaId,
            montoUnitario: pedido.montoUnitario,
            totalImporte: pedido.totalImporte,
            totalItems: pedido.totalItems,
            createdAt: pedido.createdAt,
            updatedAt: DateTime.now(),
            datosUbicacion: pedido.datosUbicacion,
            datosFactura: pedido.datosFactura,
            total: pedido.total,
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido marcado como "Entregado"'),
            backgroundColor: Colors.green,
          ),
        );

        widget.onEstadoChanged?.call();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al actualizar el estado'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isUpdating = false);
    }
  }

  void _verUbicacionCliente() {
    if (pedido.datosUbicacion != null) {
      showDialog(
        context: context,
        builder: (context) => MapaUbicacionCliente(
          ubicacion: pedido.datosUbicacion!,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Pedido #${pedido.id?.substring(0, 8) ?? 'N/A'}'),
        backgroundColor: _getStatusColor(pedido.estado),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado actual
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(pedido.estado).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _getStatusColor(pedido.estado)),
              ),
              child: Column(
                children: [
                  Icon(
                    pedido.estado == 'entregado' ? Icons.check_circle : Icons.delivery_dining,
                    color: _getStatusColor(pedido.estado),
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getStatusText(pedido.estado),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(pedido.estado),
                    ),
                  ),
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(pedido.updatedAt ?? pedido.createdAt ?? DateTime.now()),
                    style: TextStyle(
                      color: _getStatusColor(pedido.estado),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Información del pedido
            _buildInfoSection('Información del Pedido', [
              _buildInfoRow('Total:', 'Bs. ${pedido.total.toStringAsFixed(2)}'),
              _buildInfoRow('Productos:', '${pedido.items.length} items'),
              _buildInfoRow('Fecha:', DateFormat('dd/MM/yyyy HH:mm').format(pedido.createdAt ?? DateTime.now())),
            ]),

            const SizedBox(height: 16),

            // Productos
            _buildInfoSection('Productos', 
              pedido.items.map((item) => 
                _buildInfoRow(
                  '${item.producto.nombre} x${item.cantidad}',
                  'Bs. ${(item.precio * item.cantidad).toStringAsFixed(2)}'
                )
              ).toList()
            ),

            const SizedBox(height: 16),

            // Ubicación de entrega
            if (pedido.datosUbicacion != null)
              _buildInfoSection('Dirección de Entrega', [
                _buildInfoRow('Nombre:', pedido.datosUbicacion!.nombre),
                _buildInfoRow('Dirección:', pedido.datosUbicacion!.direccion),
                if (pedido.datosUbicacion!.referencia != null)
                  _buildInfoRow('Referencia:', pedido.datosUbicacion!.referencia!),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _verUbicacionCliente,
                    icon: const Icon(Icons.map, color: Colors.white),
                    label: const Text('Ver en Mapa', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ]),

            const SizedBox(height: 16),

            // Comentarios
            if (pedido.observaciones != null && pedido.observaciones!.isNotEmpty)
              _buildInfoSection('Comentarios', [
                Text(
                  pedido.observaciones!,
                  style: const TextStyle(fontSize: 14),
                ),
              ]),

            const SizedBox(height: 24),

            // Botones de acción
            if (pedido.estado == 'confirmado') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isUpdating ? null : _cambiarAEnCamino,
                  icon: isUpdating 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.directions_car, color: Colors.white),
                  label: const Text('Marcar como "En Camino"', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ] else if (pedido.estado == 'en_camino') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isUpdating ? null : _marcarComoEntregado,
                  icon: isUpdating 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle, color: Colors.white),
                  label: const Text('Marcar como "Entregado"', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}