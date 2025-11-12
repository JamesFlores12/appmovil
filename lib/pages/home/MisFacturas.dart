import 'package:flutter/material.dart';
import '../../services/factura_service.dart';

class MisFacturas extends StatefulWidget {
  const MisFacturas({super.key});

  @override
  State<MisFacturas> createState() => _MisFacturasState();
}

class _MisFacturasState extends State<MisFacturas> {
  List<Map<String, dynamic>> facturas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFacturas();
  }

  Future<void> _loadFacturas() async {
    setState(() => isLoading = true);
    final data = await FacturaService.getFacturas();
    setState(() {
      facturas = data;
      isLoading = false;
    });
  }

  void _showAddFacturaModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFacturaModal(onSaved: _loadFacturas),
    );
  }

  void _showEditFacturaModal(Map<String, dynamic> factura) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFacturaModal(
        factura: factura,
        onSaved: _loadFacturas,
      ),
    );
  }

  Future<void> _deleteFactura(String facturaId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Factura'),
        content: const Text('¿Estás seguro de que deseas eliminar esta factura?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await FacturaService.deleteFactura(facturaId);
      if (success) {
        _loadFacturas();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Factura eliminada correctamente')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            ClipPath(
              clipper: TopCurveClipper(),
              child: Container(
                color: const Color(0xFFd6e4f0),
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Icon(Icons.business_outlined, color: Colors.black),
                    const SizedBox(width: 8),
                    const Text(
                      'NITs / Razón Social',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${facturas.length} facturas',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  ElevatedButton(
                    onPressed: _showAddFacturaModal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    ),
                    child: const Text('+ Agregar', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : facturas.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.business_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No tienes facturas registradas',
                                  style: TextStyle(fontSize: 16, color: Colors.grey)),
                              SizedBox(height: 8),
                              Text('Agrega tu primera factura para comenzar',
                                  style: TextStyle(fontSize: 14, color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: facturas.length,
                          itemBuilder: (context, index) {
                            final factura = facturas[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: factura['es_principal'] == true 
                                          ? Colors.green.shade600 
                                          : const Color(0xFF36495d),
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        topRight: Radius.circular(12),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            factura['razon_social'] ?? 'Sin nombre',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (factura['es_principal'] == true)
                                          const Icon(Icons.star, size: 16, color: Colors.white),
                                        PopupMenuButton<String>(
                                          icon: const Icon(Icons.more_vert, color: Colors.white),
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              _showEditFacturaModal(factura);
                                            } else if (value == 'delete') {
                                              _deleteFactura(factura['_id']);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.edit, size: 16),
                                                  SizedBox(width: 8),
                                                  Text('Editar'),
                                                ],
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(Icons.delete, size: 16, color: Colors.red),
                                                  SizedBox(width: 8),
                                                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    color: Colors.grey.shade50,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.badge_outlined, size: 18),
                                            const SizedBox(width: 8),
                                            Text('NIT: ${factura['nit'] ?? 'No especificado'}',
                                                style: const TextStyle(fontSize: 14)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.phone_outlined, size: 18),
                                            const SizedBox(width: 8),
                                            Text('Tel: ${factura['telefono'] ?? 'No especificado'}',
                                                style: const TextStyle(fontSize: 14)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.email_outlined, size: 18),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text('${factura['email'] ?? 'No especificado'}',
                                                  style: const TextStyle(fontSize: 14)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
            )
          ],
        ),
      ),
    );
  }
}

class AddFacturaModal extends StatefulWidget {
  final Map<String, dynamic>? factura;
  final VoidCallback onSaved;

  const AddFacturaModal({super.key, this.factura, required this.onSaved});

  @override
  State<AddFacturaModal> createState() => _AddFacturaModalState();
}

class _AddFacturaModalState extends State<AddFacturaModal> {
  final _formKey = GlobalKey<FormState>();
  final _razonSocialController = TextEditingController();
  final _nitController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  bool _esPrincipal = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.factura != null) {
      _razonSocialController.text = widget.factura!['razon_social'] ?? '';
      _nitController.text = widget.factura!['nit'] ?? '';
      _telefonoController.text = widget.factura!['telefono'] ?? '';
      _emailController.text = widget.factura!['email'] ?? '';
      _esPrincipal = widget.factura!['es_principal'] ?? false;
    }
  }

  Future<void> _saveFactura() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    bool success;
    if (widget.factura == null) {
      success = await FacturaService.createFactura(
        razonSocial: _razonSocialController.text,
        nit: _nitController.text,
        telefono: _telefonoController.text,
        email: _emailController.text,
        esPrincipal: _esPrincipal,
      );
    } else {
      success = await FacturaService.updateFactura(
        facturaId: widget.factura!['_id'],
        razonSocial: _razonSocialController.text,
        nit: _nitController.text,
        telefono: _telefonoController.text,
        email: _emailController.text,
        esPrincipal: _esPrincipal,
      );
    }

    setState(() => _isLoading = false);

    if (success) {
      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.factura == null ? 'Factura creada' : 'Factura actualizada')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar factura')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.factura == null ? 'Nueva Factura' : 'Editar Factura',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _razonSocialController,
                decoration: const InputDecoration(
                  labelText: 'Razón Social',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty == true ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nitController,
                decoration: const InputDecoration(
                  labelText: 'NIT',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty == true ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Establecer como principal'),
                value: _esPrincipal,
                onChanged: (value) => setState(() => _esPrincipal = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveFactura,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.factura == null ? 'Crear Factura' : 'Actualizar Factura',
                          style: const TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 30);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height - 20);
    path.quadraticBezierTo(
        size.width * 0.75, size.height - 40, size.width, size.height - 10);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}