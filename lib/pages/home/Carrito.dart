import 'package:flutter/material.dart';
import '../../models/carrito_model.dart';
import '../../models/ubicacion_model.dart';
import '../../models/factura_model.dart';
import '../../services/carrito_service.dart';
import '../../services/ubicacion_service.dart';
import '../../services/factura_service.dart';
import '../../services/session_service.dart';
import '../../services/pedido_service.dart';
import 'widgets/ubicacion_selector.dart';
import 'widgets/factura_selector.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  CarritoModel? carrito;
  UbicacionModel? ubicacionSeleccionada;
  FacturaModel? facturaSeleccionada;
  bool isLoading = true;
  String? userId;
  final TextEditingController _comentariosController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user?.id != null) {
        userId = user!.id!;
        final carritoData = await CarritoService.getCarrito(userId!);
        setState(() {
          carrito = carritoData;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error cargando carrito: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateQuantity(String productoId, int cantidad) async {
    if (userId != null) {
      await CarritoService.updateQuantity(userId!, productoId, cantidad);
      _loadData();
    }
  }

  Future<void> _removeItem(String productoId) async {
    if (userId != null) {
      await CarritoService.removeFromCarrito(userId!, productoId);
      _loadData();
    }
  }

  void _showUbicacionSelector() async {
    final ubicacion = await showModalBottomSheet<UbicacionModel>(
      context: context,
      isScrollControlled: true,
      builder: (context) => UbicacionSelector(userId: userId!),
    );
    
    if (ubicacion != null) {
      setState(() => ubicacionSeleccionada = ubicacion);
    }
  }

  void _showFacturaSelector() async {
    final factura = await showModalBottomSheet<FacturaModel>(
      context: context,
      isScrollControlled: true,
      builder: (context) => FacturaSelector(userId: userId!),
    );
    
    if (factura != null) {
      setState(() => facturaSeleccionada = factura);
    }
  }

  Future<bool> _realizarPedido() async {
    if (carrito == null || ubicacionSeleccionada == null || facturaSeleccionada == null || userId == null) {
      return false;
    }

    try {
      final user = await SessionService.getCurrentUser();
      if (user == null) return false;
      
      final result = await PedidoService.createPedidoFromCarrito(
        user,
        carrito!,
        ubicacionSeleccionada!,
        facturaSeleccionada!,
        observaciones: _comentariosController.text.isNotEmpty ? _comentariosController.text : null,
      );
      
      if (result != null) {
        // Mostrar información del ticket generado
        final ticket = result['ticket'];
        if (ticket != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ticket generado: ${ticket.numeroTicket}'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error realizando pedido: $e');
      return false;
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
              clipper: TopCurveClipper(),
              child: Container(
                height: 140,
                color: Colors.red,
                child: Padding(
                  padding: const EdgeInsets.only(top: 30, left: 16, right: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset('lib/assets/portada.png', height: 90),
                      const Icon(Icons.shopping_cart, color: Colors.white, size: 28),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: 120,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mi Carrito',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  if (isLoading)
                    const Expanded(child: Center(child: CircularProgressIndicator()))
                  else if (carrito?.items.isEmpty ?? true)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Tu carrito está vacío',
                                style: TextStyle(fontSize: 18, color: Colors.grey)),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: carrito!.items.length,
                              itemBuilder: (context, index) {
                                final item = carrito!.items[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      item.producto.imagenUrl != null
                                          ? FadeInImage.assetNetwork(
                                              placeholder: 'lib/assets/loading.gif',
                                              image: item.producto.imagenUrl!,
                                              height: 60,
                                              width: 60,
                                              fit: BoxFit.cover,
                                              imageErrorBuilder: (context, error, stackTrace) =>
                                                  const Icon(Icons.fastfood, size: 60, color: Colors.orange),
                                            )
                                          : const Icon(Icons.fastfood, size: 60, color: Colors.orange),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.producto.nombre,
                                                style: const TextStyle(fontWeight: FontWeight.bold)),
                                            Text('Bs. ${item.precio.toStringAsFixed(2)}',
                                                style: const TextStyle(color: Colors.green)),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () => _updateQuantity(item.productoId, item.cantidad - 1),
                                            icon: const Icon(Icons.remove_circle_outline),
                                          ),
                                          Text('${item.cantidad}',
                                              style: const TextStyle(fontWeight: FontWeight.bold)),
                                          IconButton(
                                            onPressed: () => _updateQuantity(item.productoId, item.cantidad + 1),
                                            icon: const Icon(Icons.add_circle_outline),
                                          ),
                                        ],
                                      ),
                                      IconButton(
                                        onPressed: () => _removeItem(item.productoId),
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          // Selección de ubicación
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: const Icon(Icons.location_on, color: Colors.red),
                              title: Text(ubicacionSeleccionada?.nombre ?? 'Seleccionar ubicación'),
                              subtitle: Text(ubicacionSeleccionada?.direccion ?? 'Toca para elegir'),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: _showUbicacionSelector,
                              tileColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          
                          // Selección de factura
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: const Icon(Icons.receipt, color: Colors.blue),
                              title: Text(facturaSeleccionada?.razonSocial ?? 'Datos de facturación'),
                              subtitle: Text(facturaSeleccionada?.nit ?? 'Toca para elegir'),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: _showFacturaSelector,
                              tileColor: Colors.grey.shade100,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          
                          // Campo de comentarios
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: _comentariosController,
                              decoration: const InputDecoration(
                                labelText: 'Comentarios adicionales (opcional)',
                                hintText: 'Ej: Sin cebolla, extra salsa...',
                                border: InputBorder.none,
                                prefixIcon: Icon(Icons.comment, color: Colors.orange),
                              ),
                              maxLines: 2,
                            ),
                          ),
                          
                          // Total y botón de pedido
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    Text('Bs. ${carrito!.total.toStringAsFixed(2)}',
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: (ubicacionSeleccionada != null && facturaSeleccionada != null)
                                        ? () async {
                                            final success = await _realizarPedido();
                                            if (success) {
                                              await CarritoService.clearCarrito(userId!);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Pedido realizado exitosamente'),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                              _loadData();
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Error al realizar el pedido'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                    child: const Text('Realizar Pedido', style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(size.width / 2, size.height, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}