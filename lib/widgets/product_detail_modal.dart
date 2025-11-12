import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/favorites_service.dart';
import '../services/session_service.dart';
import '../services/carrito_service.dart';

class ProductDetailModal extends StatefulWidget {
  final ProductModel producto;

  const ProductDetailModal({super.key, required this.producto});

  @override
  State<ProductDetailModal> createState() => _ProductDetailModalState();
}

class _ProductDetailModalState extends State<ProductDetailModal> {
  bool isFavorite = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    try {
      final user = await SessionService.getCurrentUser();
      if (user != null && user.id != null && widget.producto.id != null) {
        final favorites = await FavoritesService.getUserFavorites(user.id!);
        setState(() {
          isFavorite = favorites.any((fav) => fav.id == widget.producto.id);
        });
      }
    } catch (e) {
      print('Error verificando favorito: $e');
    }
  }

  Future<void> _toggleFavorite() async {
    final user = await SessionService.getCurrentUser();
    if (user == null || user.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión')),
      );
      return;
    }

    setState(() => isLoading = true);
    
    try {
      bool success;
      if (isFavorite) {
        success = await FavoritesService.removeFromFavorites(user.id!, widget.producto.id!);
      } else {
        success = await FavoritesService.addToFavorites(user.id!, widget.producto.id!);
      }

      if (success) {
        setState(() {
          isFavorite = !isFavorite;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isFavorite ? 'Agregado a favoritos' : 'Removido de favoritos'),
            backgroundColor: isFavorite ? Colors.green : Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al actualizar favoritos'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error actualizando favorito: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al actualizar favoritos'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Center(
            child: widget.producto.imagenUrl != null
                ? FadeInImage.assetNetwork(
                    placeholder: 'lib/assets/loading.gif',
                    image: widget.producto.imagenUrl!,
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                    imageErrorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.fastfood, size: 150, color: Colors.orange),
                  )
                : const Icon(Icons.fastfood, size: 150, color: Colors.orange),
          ),
          
          const SizedBox(height: 20),
          
          Text(
            widget.producto.nombre,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            widget.producto.presentacion,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 12),
          
          Text(
            'Bs. ${widget.producto.precio.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          
          const SizedBox(height: 16),
          
          const Text(
            'Descripción',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.producto.descripcion,
            style: const TextStyle(fontSize: 16),
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Icon(
                widget.producto.disponible ? Icons.check_circle : Icons.cancel,
                color: widget.producto.disponible ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                widget.producto.disponible 
                    ? 'Disponible (${widget.producto.stock} en stock)'
                    : 'No disponible',
                style: TextStyle(
                  color: widget.producto.disponible ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _toggleFavorite,
                  icon: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey,
                        ),
                  label: Text(isFavorite ? 'En Favoritos' : 'Agregar a Favoritos'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.producto.disponible ? () async {
                    final user = await SessionService.getCurrentUser();
                    if (user?.id != null) {
                      final success = await CarritoService.addToCarrito(
                        user!.id!, 
                        widget.producto, 
                        1
                      );
                      
                      if (success) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Producto agregado al carrito'),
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
                    }
                  } : null,
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Agregar al Carrito'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}