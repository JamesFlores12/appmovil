import 'package:flutter/material.dart';

class DetalleFactura extends StatelessWidget {
  final String numeroFactura;

  const DetalleFactura({super.key, required this.numeroFactura});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text('Mis facturas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Factura Nº $numeroFactura',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 16),
            infoRow('NIT de local:', '3410245'),
            infoRow('ID de local:', '2289685'),
            infoRow('Razón social:', 'Evalina A. Fernandez Quisbert'),
            const SizedBox(height: 8),
            infoRowIcon(Icons.attach_money, 'Efectivo'),
            infoRowIcon(Icons.location_on, 'C. Acanto 17 Llojeta Parada Rosal'),
            infoRowIcon(Icons.calendar_today, 'Fecha emisión: 02/08/2025'),
            infoRowIcon(Icons.monetization_on, 'Total Bs. 62.39', bold: true),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.share),
              label: const Text('Compartir detalle'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Productos pedidos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                ProductoItem(
                  imagen:
                      'https://upload.wikimedia.org/wikipedia/commons/6/69/Coca-Cola_Bottle_Icon.png',
                  nombre: 'Coca-cola 190 Ml Vi',
                  descripcion: '24 u x caja Bs. 1,30 c/u',
                  precio: '31,20',
                  sku: 'SKU 101',
                ),
                ProductoItem(
                  imagen:
                      'https://upload.wikimedia.org/wikipedia/commons/f/fb/Fanta_logo.png',
                  nombre: 'Fanta 190 Ml Vi',
                  descripcion: '24 u x caja Bs. 1,30 c/u',
                  precio: '31,20',
                  sku: 'SKU 102',
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget infoRowIcon(IconData icon, String text, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          )
        ],
      ),
    );
  }
}

class ProductoItem extends StatelessWidget {
  final String imagen;
  final String nombre;
  final String descripcion;
  final String precio;
  final String sku;

  const ProductoItem({
    super.key,
    required this.imagen,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.sku,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Image.network(imagen, height: 60),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.inventory_2_rounded, size: 16),
                    SizedBox(width: 4),
                    Text('1 Caja',
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            color: Colors.green)),
                  ],
                ),
                Text(nombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text(descripcion),
                Text('Bs. $precio',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text(sku, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
