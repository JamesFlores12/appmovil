import 'package:flutter/material.dart';
import 'package:la_suprema/pages/home/widgets/catefory_carrusel.widget.dart';
import '../services/productos.services.dart';
import '../../../models/product_model.dart';
import '../../../models/categoria_model.dart';
import '../../../services/categoria_service.dart';
import '../../../services/pedido_service.dart';
import '../../../services/session_service.dart';
import '../../../models/pedido_model.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  late Future<Map<String, List<ProductModel>>> productosFuture;
  List<CategoriaModel> categorias = [];
  int pedidosActivos = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Cargar productos de forma optimizada
    productosFuture = _loadDataOptimized();
  }

  Future<Map<String, List<ProductModel>>> _loadDataOptimized() async {
    // Cargar en paralelo para mejor rendimiento
    final futures = await Future.wait([
      fetchProductos(),
      _loadCategorias(),
      _loadPedidosActivos(),
    ]);
    
    return futures[0] as Map<String, List<ProductModel>>;
  }

  Future<List<CategoriaModel>> _loadCategorias() async {
    try {
      final cats = await CategoriaService.getAllCategorias();
      if (mounted) {
        setState(() {
          categorias = cats;
        });
      }
      return cats;
    } catch (e) {
      print('Error cargando categorías: $e');
      return [];
    }
  }

  Future<int> _loadPedidosActivos() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user?.id != null) {
        final pedidos = await PedidoService.getUserPedidos(user!.id!);
        final activos = pedidos.where((p) => 
          p.estado == 'CONFIRMADO' || p.estado == 'EN CAMINO'
        ).length;
        if (mounted) {
          setState(() {
            pedidosActivos = activos;
          });
        }
        return activos;
      }
      return 0;
    } catch (e) {
      print('Error cargando pedidos activos: $e');
      return 0;
    }
  }

  void _mostrarNotificaciones() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notificaciones'),
        content: Text(pedidosActivos > 0 
          ? 'Tienes $pedidosActivos pedidos en proceso'
          : 'No tienes pedidos activos'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          if (pedidosActivos > 0)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/mis-pedidos');
              },
              child: const Text('Ver Pedidos'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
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
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'lib/assets/portada.png',
                    height: 80,
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _mostrarNotificaciones,
                        child: Stack(
                          children: [
                            const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                            if (pedidosActivos > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    '$pedidosActivos',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      )
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: '¿Buscas algún producto?',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 12, right: 8, bottom: 2),
                      child: Icon(Icons.search),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: FutureBuilder<Map<String, List<ProductModel>>>(
                  future: productosFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.red),
                            const SizedBox(height: 16),
                            const Text('Cargando productos...', 
                                      style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text('Error: ${snapshot.error}'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  productosFuture = _loadDataOptimized();
                                });
                              },
                              child: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No hay productos disponibles'),
                          ],
                        ),
                      );
                    }

                    final productosData = snapshot.data!;

                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          const Text(
                            'Catálogo',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          // Mostrar productos filtrados por búsqueda o categorías
                          if (_searchQuery.isNotEmpty)
                            _buildSearchResults(productosData)
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Mostrar productos por categorías
                                ...categorias.map((categoria) {
                                  final productosCategoria = productosData[categoria.id] ?? [];
                                  if (productosCategoria.isNotEmpty) {
                                    return CategoryCarousel(
                                      title: categoria.nombre,
                                      productos: productosCategoria,
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }).toList(),
                                // Mostrar productos sin categoría
                                if (productosData['sin_categoria'] != null && productosData['sin_categoria']!.isNotEmpty)
                                  CategoryCarousel(
                                    title: 'Otros productos',
                                    productos: productosData['sin_categoria']!,
                                  ),
                              ],
                            ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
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

extension on _HomeContentState {
  Widget _buildSearchResults(Map<String, List<ProductModel>> productosData) {
    List<ProductModel> allProducts = [];
    productosData.values.forEach((productos) => allProducts.addAll(productos));
    
    final filteredProducts = allProducts.where((producto) {
      return producto.nombre.toLowerCase().contains(_searchQuery) ||
             (producto.descripcion?.toLowerCase().contains(_searchQuery) ?? false);
    }).toList();
    
    if (filteredProducts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No se encontraron productos', style: TextStyle(fontSize: 18, color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    
    return CategoryCarousel(
      title: 'Resultados de búsqueda (${filteredProducts.length})',
      productos: filteredProducts,
    );
  }
}
