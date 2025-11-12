import 'package:flutter/material.dart';
import '../../../models/factura_model.dart';
import '../../../services/factura_service.dart';

class FacturaSelector extends StatefulWidget {
  final String userId;

  const FacturaSelector({super.key, required this.userId});

  @override
  State<FacturaSelector> createState() => _FacturaSelectorState();
}

class _FacturaSelectorState extends State<FacturaSelector> {
  List<FacturaModel> facturas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFacturas();
  }

  Future<void> _loadFacturas() async {
    final data = await FacturaService.getFacturas();
    setState(() {
      facturas = data.map((f) => FacturaModel.fromJson(f)).toList();
      isLoading = false;
    });
  }

  void _showAddFacturaDialog() {
    final razonSocialController = TextEditingController();
    final nitController = TextEditingController();
    final telefonoController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevos Datos de Facturación'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: razonSocialController,
                decoration: const InputDecoration(
                  labelText: 'Razón Social',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nitController,
                decoration: const InputDecoration(
                  labelText: 'NIT',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (razonSocialController.text.isNotEmpty && nitController.text.isNotEmpty) {
                final success = await FacturaService.createFactura(
                  razonSocial: razonSocialController.text,
                  nit: nitController.text,
                  telefono: telefonoController.text,
                  email: emailController.text,
                );
                if (success) {
                  Navigator.pop(context);
                  _loadFacturas();
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Datos de Facturación',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: _showAddFacturaDialog,
                icon: const Icon(Icons.add, color: Colors.blue),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (facturas.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No tienes datos de facturación'),
                    Text('Toca + para agregar nuevos datos'),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: facturas.length,
                itemBuilder: (context, index) {
                  final factura = facturas[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt, color: Colors.blue),
                      title: Text(factura.razonSocial),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('NIT: ${factura.nit}'),
                          if (factura.telefono != null)
                            Text('Tel: ${factura.telefono}'),
                          if (factura.email != null)
                            Text('Email: ${factura.email}'),
                        ],
                      ),
                      onTap: () => Navigator.pop(context, factura),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          if (factura.id != null) {
                            await FacturaService.deleteFactura(factura.id!);
                            _loadFacturas();
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}