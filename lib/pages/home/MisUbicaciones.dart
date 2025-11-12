import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' as latlong;
import '../../models/ubicacion_model.dart';
import '../../services/ubicacion_service.dart';
import '../../services/session_service.dart';
import 'widgets/mapa_ubicacion.dart';
import 'widgets/editar_ubicacion_modal.dart';

class MisUbicaciones extends StatefulWidget {
  const MisUbicaciones({super.key});

  @override
  State<MisUbicaciones> createState() => _MisUbicacionesState();
}

class _MisUbicacionesState extends State<MisUbicaciones> {
  List<UbicacionModel> ubicaciones = [];
  bool isLoading = true;
  String? userId;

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
        final data = await UbicacionService.getUserUbicaciones(userId!);
        setState(() {
          ubicaciones = data;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error cargando ubicaciones: $e');
      setState(() => isLoading = false);
    }
  }

  void _agregarUbicacion() async {
    if (userId == null) return;
    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapaUbicacion(
          onUbicacionSeleccionada: (coordenadas, direccionEstimada) {
            _mostrarFormularioUbicacion(coordenadas, direccionEstimada);
          },
        ),
      ),
    );
  }

  void _mostrarFormularioUbicacion(latlong.LatLng coordenadas, String direccionEstimada) {
    final nombreController = TextEditingController();
    final direccionController = TextEditingController(text: direccionEstimada);
    final referenciaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva Ubicación'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre (ej: Casa, Trabajo)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: direccionController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: referenciaController,
                decoration: const InputDecoration(
                  labelText: 'Referencia (opcional)',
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
              if (nombreController.text.isNotEmpty && direccionController.text.isNotEmpty) {
                final ubicacion = UbicacionModel(
                  userId: userId!,
                  nombre: nombreController.text,
                  direccion: direccionController.text,
                  referencia: referenciaController.text.isNotEmpty ? referenciaController.text : null,
                  latitud: coordenadas.latitude,
                  longitud: coordenadas.longitude,
                );
                
                final success = await UbicacionService.saveUbicacion(ubicacion);
                if (success) {
                  Navigator.pop(context);
                  _loadData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ubicación guardada correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _editarUbicacion(UbicacionModel ubicacion) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => EditarUbicacionModal(ubicacion: ubicacion),
    );
    
    if (result == true) {
      _loadData();
    }
  }

  Future<void> _eliminarUbicacion(UbicacionModel ubicacion) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Ubicación'),
        content: Text('¿Estás seguro de eliminar "${ubicacion.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && ubicacion.id != null) {
      final success = await UbicacionService.deleteUbicacion(ubicacion.id!);
      if (success) {
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ubicación eliminada'),
            backgroundColor: Colors.orange,
          ),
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
                color: Colors.blue.shade100,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 6),
                      const Text(
                        'Mis ubicaciones',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: _agregarUbicacion,
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Agregar',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ubicaciones.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.location_off, size: 80, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text('No tienes ubicaciones guardadas',
                                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                                  SizedBox(height: 8),
                                  Text('Toca "Agregar" para crear una nueva ubicación',
                                      style: TextStyle(fontSize: 14, color: Colors.grey),
                                      textAlign: TextAlign.center),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: ubicaciones.length,
                              itemBuilder: (context, index) {
                                final ubicacion = ubicaciones[index];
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
                                          color: ubicacion.esPrincipal ? Colors.red : Colors.blue,
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        child: Row(
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                if (ubicacion.esPrincipal)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child: const Text(
                                                      'Principal',
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.location_on, color: Colors.white),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      ubicacion.nombre,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Lat: ${ubicacion.latitud.toStringAsFixed(4)}, Lng: ${ubicacion.longitud.toStringAsFixed(4)}',
                                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                                ),
                                              ],
                                            ),
                                            const Spacer(),
                                            PopupMenuButton(
                                              icon: const Icon(Icons.more_vert, color: Colors.white),
                                              itemBuilder: (context) => [
                                                PopupMenuItem(
                                                  value: 'edit',
                                                  child: const Row(
                                                    children: [
                                                      Icon(Icons.edit, color: Colors.blue),
                                                      SizedBox(width: 8),
                                                      Text('Editar'),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: const Row(
                                                    children: [
                                                      Icon(Icons.delete, color: Colors.red),
                                                      SizedBox(width: 8),
                                                      Text('Eliminar'),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                              onSelected: (value) {
                                                if (value == 'edit') {
                                                  _editarUbicacion(ubicacion);
                                                } else if (value == 'delete') {
                                                  _eliminarUbicacion(ubicacion);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: double.infinity,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF5F5F5),
                                          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.location_on_outlined, color: Colors.red, size: 20),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    ubicacion.direccion,
                                                    style: const TextStyle(fontSize: 14),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (ubicacion.referencia != null) ...[
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  const Icon(Icons.info_outline, color: Colors.blue, size: 18),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      'Ref: ${ubicacion.referencia}',
                                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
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