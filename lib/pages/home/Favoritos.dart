import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/favorites_service.dart';
import '../../services/session_service.dart';
import '../../services/carrito_service.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  List<ProductModel> favoritos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoritos();
  }

  Future<void> _loadFavoritos() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user != null && user.id != null) {
        final favs = await FavoritesService.getUserFavorites(user.id!);
        setState(() {
          favoritos = favs;
          isLoading = false;
        });
      } else {
        setState(() {
          favoritos = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error cargando favoritos: $e');
      setState(() {
        favoritos = [];
        isLoading = false;
      });
    }
  }

  void _showAddToCartDialog(ProductModel producto) {
    int quantity = 1;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Agregar ${producto.nombre}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Precio: Bs.${producto.precio}'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (quantity > 1) {
                        setDialogState(() => quantity--);
                      }
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$quantity', style: const TextStyle(fontSize: 18)),
                  IconButton(
                    onPressed: () {
                      setDialogState(() => quantity++);
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              Text('Total: Bs.${(producto.precio * quantity).toStringAsFixed(2)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _addToCart(producto, quantity);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Agregar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToCart(ProductModel producto, int quantity) async {
    final user = await SessionService.getCurrentUser();
    if (user?.id != null) {
      final success = await CarritoService.addToCarrito(
        user!.id!, 
        producto, 
        quantity
      );
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${producto.nombre} x$quantity agregado al carrito'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al agregar al carrito'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión'),
          backgroundColor: Colors.orange,
        ),
      );
    }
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
              child: Padding(
                padding: const EdgeInsets.only(top: 30, left: 16, right: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('lib/assets/portada.png', height: 90),
                    Row(
                      children: [
                        Stack(
                          children: [
                            const Icon(Icons.notifications,
                                color: Colors.white, size: 28),
                            Positioned(
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Text('2',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.red)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.menu, color: Colors.white, size: 28),
                      ],
                    ),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: '¿Buscas algún producto?',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Favoritos',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : favoritos.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text('No se encontraron productos favoritos',
                                      style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500)),
                                  SizedBox(height: 8),
                                  Text('Agrega productos a tus favoritos desde el catálogo',
                                      style: TextStyle(fontSize: 14, color: Colors.grey),
                                      textAlign: TextAlign.center),
                                ],
                              ))
                          : ListView.builder(
                              itemCount: favoritos.length,
                              itemBuilder: (context, index) {
                                final producto = favoritos[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.blue.shade100),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      producto.imagenUrl != null
                                          ? FadeInImage.assetNetwork(
                                              placeholder: 'lib/assets/loading.gif',
                                              image: producto.imagenUrl!,
                                              height: 90,
                                              width: 90,
                                              fit: BoxFit.cover,
                                              imageErrorBuilder: (context, error, stackTrace) =>
                                                  const Icon(Icons.fastfood, size: 90, color: Colors.orange),
                                            )
                                          : const Icon(Icons.fastfood, size: 90, color: Colors.orange),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            if (producto.disponible)
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Colors.green,
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Text('Disponible',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.bold)),
                                              ),
                                            const SizedBox(height: 6),
                                            Text('${producto.nombre}\n${producto.presentacion}',
                                                style: const TextStyle(
                                                    fontSize: 18, fontWeight: FontWeight.w600)),
                                            const SizedBox(height: 4),
                                            Text('Bs. ${producto.precio.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                    fontSize: 20, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              _showAddToCartDialog(producto);
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                            child: const Text('+ Carrito', 
                                                style: TextStyle(color: Colors.white)),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.favorite, color: Colors.redAccent),
                                            onPressed: () async {
                                              final user = await SessionService.getCurrentUser();
                                              if (user != null) {
                                                await FavoritesService.removeFromFavorites(
                                                    user.id ?? '', producto.id ?? '');
                                                _loadFavoritos();
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        )
      ],
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(
        size.width / 2, size.height, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}