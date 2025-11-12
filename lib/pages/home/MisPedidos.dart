import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pedido_model.dart';
import '../../models/ticket_model.dart';
import '../../services/pedido_service.dart';
import '../../services/session_service.dart';
import 'widgets/ticket_modal.dart';

class MisPedidos extends StatefulWidget {
  const MisPedidos({super.key});

  @override
  State<MisPedidos> createState() => _MisPedidosState();
}

class _MisPedidosState extends State<MisPedidos> with TickerProviderStateMixin {
  List<PedidoModel> pedidos = [];
  bool isLoading = true;
  String? userId;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user?.id != null) {
        userId = user!.id!;
        final data = await PedidoService.getUserPedidos(userId!);
        setState(() {
          pedidos = data;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toUpperCase()) {
      case 'PENDIENTE':
        return Colors.orange;
      case 'EN PROCESO':
        return Colors.orange;
      case 'CONFIRMADO':
        return Colors.blue;
      case 'EN CAMINO':
        return Colors.purple;
      case 'ENTREGADO':
        return Colors.green;
      case 'CANCELADO':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String estado) {
    switch (estado.toUpperCase()) {
      case 'PENDIENTE':
        return 'Pendiente';
      case 'EN PROCESO':
        return 'En Proceso';
      case 'CONFIRMADO':
        return 'Confirmado';
      case 'EN CAMINO':
        return 'En Camino';
      case 'ENTREGADO':
        return 'Entregado';
      case 'CANCELADO':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  void _showTicketModal(PedidoModel pedido) {
    showDialog(
      context: context,
      builder: (context) => TicketModal(pedido: pedido),
    );
  }

  void _verUbicacionConductor(PedidoModel pedido) {
    Navigator.pushNamed(
      context,
      '/mapa-conductor',
      arguments: pedido,
    );
  }

  Future<void> _cancelarPedido(PedidoModel pedido) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Pedido'),
        content: const Text('¿Estás seguro de que deseas cancelar este pedido?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, Cancelar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await PedidoService.cancelarPedido(pedido.id!);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido cancelado correctamente')),
        );
        _loadData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al cancelar el pedido')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: HeaderClipper(),
              child: Container(
                height: 160,
                color: Colors.green.shade100,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Solo mostrar botón de atrás si fue abierto como ruta nombrada
                      if (ModalRoute.of(context)?.settings.name == '/mis-pedidos')
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                        ),
                      if (ModalRoute.of(context)?.settings.name == '/mis-pedidos')
                        const SizedBox(width: 4),
                      const Icon(Icons.receipt_long, color: Colors.green),
                      const SizedBox(width: 6),
                      const Text(
                        'Mis Pedidos',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadData,
                      ),
                    ],
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.green,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.green,
                  tabs: const [
                    Tab(text: 'En Proceso'),
                    Tab(text: 'Confirmado'),
                    Tab(text: 'En Camino'),
                    Tab(text: 'Entregado'),
                    Tab(text: 'Cancelado'),
                  ],
                ),
                const SizedBox(height: 10),
                
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPedidosList(['PENDIENTE', 'EN PROCESO']),
                      _buildPedidosList(['CONFIRMADO']),
                      _buildPedidosList(['EN CAMINO']),
                      _buildPedidosList(['ENTREGADO']),
                      _buildPedidosList(['CANCELADO']),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPedidosList(List<String> estados) {
    final pedidosFiltrados = pedidos.where((p) => estados.contains(p.estado.toUpperCase())).toList();
    
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (pedidosFiltrados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay pedidos en este estado',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: pedidosFiltrados.length,
      itemBuilder: (context, index) {
        final pedido = pedidosFiltrados[index];
        return _buildPedidoCard(pedido);
      },
    );
  }

  Widget _buildPedidoCard(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: _getStatusColor(pedido.estado),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${pedido.id?.substring(0, 8) ?? 'N/A'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM/yyyy HH:mm').format(pedido.createdAt ?? DateTime.now()),
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(pedido.estado),
                    style: TextStyle(
                      color: _getStatusColor(pedido.estado),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shopping_bag, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text('${pedido.items.length} productos'),
                    const Spacer(),
                    Text(
                      'Bs. ${pedido.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                if (pedido.datosUbicacion != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pedido.datosUbicacion!.direccion,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
                if (pedido.observaciones != null && pedido.observaciones!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.comment, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pedido.observaciones!,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                if (pedido.estado.toUpperCase() == 'PENDIENTE') ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _cancelarPedido(pedido),
                      icon: const Icon(Icons.cancel, size: 18),
                      label: const Text('Cancelar Pedido'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (pedido.estado.toUpperCase() == 'EN CAMINO') ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _verUbicacionConductor(pedido),
                      icon: const Icon(Icons.location_on, size: 18),
                      label: const Text('Ver Ubicación del Conductor'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showTicketModal(pedido),
                    icon: const Icon(Icons.qr_code, size: 18),
                    label: const Text('Ver Ticket'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 20);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 60, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}