import 'package:flutter/material.dart';
import '../../../models/product_model.dart';
import '../../../widgets/product_detail_modal.dart';

class CategoryCarousel extends StatelessWidget {
  final String title;
  final List<ProductModel> productos;

  const CategoryCarousel({
    super.key,
    required this.title,
    required this.productos,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
            height: 160,
            child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: productos.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final producto = productos[index];
                  return GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => ProductDetailModal(producto: producto),
                      );
                    },
                    child: Container(
                      width: 150,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: producto.imagenUrl != null &&
                                      producto.imagenUrl!.isNotEmpty
                                  ? FadeInImage.assetNetwork(
                                      placeholder: 'lib/assets/loading.gif', 
                                      image: producto.imagenUrl!,
                                      height: 60,
                                      width: 60,
                                      fit: BoxFit.cover,
                                      imageErrorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.fastfood,
                                                  size: 40, color: Colors.orange),
                                    )
                                  : const Icon(Icons.fastfood,
                                      size: 40, color: Colors.orange),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              producto.nombre,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              producto.descripcion,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                })),
        const SizedBox(height: 20),
      ],
    );
  }
}