import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../../models/pedido_model.dart';

class TicketModal extends StatelessWidget {
  final PedidoModel pedido;

  const TicketModal({super.key, required this.pedido});

  String _generateQRData() {
    return 'PEDIDO:${pedido.id}\nFECHA:${DateFormat('dd/MM/yyyy HH:mm').format(pedido.createdAt ?? DateTime.now())}\nTOTAL:${pedido.total.toStringAsFixed(2)}\nESTADO:${pedido.estado}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Ticket de Pedido',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // QR Code
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: _generateQRData(),
                          version: QrVersions.auto,
                          size: 200.0,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Pedido Info
                    _buildInfoSection('Información del Pedido', [
                      _buildInfoRow('Número:', '#${pedido.id?.substring(0, 8) ?? 'N/A'}'),
                      _buildInfoRow('Fecha:', DateFormat('dd/MM/yyyy HH:mm').format(pedido.createdAt ?? DateTime.now())),
                      _buildInfoRow('Estado:', pedido.estado.toUpperCase()),
                      _buildInfoRow('Total:', 'Bs. ${pedido.total.toStringAsFixed(2)}'),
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
                    
                    // Comentarios
                    if (pedido.observaciones != null && pedido.observaciones!.isNotEmpty)
                      _buildInfoSection('Comentarios', [
                        Text(
                          pedido.observaciones!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ]),
                    
                    const SizedBox(height: 16),
                    
                    // Ubicación
                    if (pedido.datosUbicacion != null)
                      _buildInfoSection('Dirección de Entrega', [
                        _buildInfoRow('Nombre:', pedido.datosUbicacion!.nombre),
                        _buildInfoRow('Dirección:', pedido.datosUbicacion!.direccion),
                        if (pedido.datosUbicacion!.referencia != null)
                          _buildInfoRow('Referencia:', pedido.datosUbicacion!.referencia!),
                      ]),
                    
                    const SizedBox(height: 16),
                    
                    // Facturación
                    if (pedido.datosFactura != null)
                      _buildInfoSection('Datos de Facturación', [
                        _buildInfoRow('Razón Social:', pedido.datosFactura!.razonSocial),
                        _buildInfoRow('NIT:', pedido.datosFactura!.nit),
                        if (pedido.datosFactura!.telefono != null)
                          _buildInfoRow('Teléfono:', pedido.datosFactura!.telefono!),
                        if (pedido.datosFactura!.email != null)
                          _buildInfoRow('Email:', pedido.datosFactura!.email!),
                      ]),
                  ],
                ),
              ),
            ),
            
            // Footer
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'La Suprema - Comida Rápida',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gracias por tu preferencia',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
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
            color: Colors.red,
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