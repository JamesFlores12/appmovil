import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../models/ubicacion_model.dart';
import '../../../services/ubicacion_service.dart';
import 'mapa_ubicacion.dart';
import 'editar_ubicacion_modal.dart';

class UbicacionSelector extends StatefulWidget {
  final String userId;

  const UbicacionSelector({super.key, required this.userId});

  @override
  State<UbicacionSelector> createState() => _UbicacionSelectorState();
}

class _UbicacionSelectorState extends State<UbicacionSelector> {
  List<UbicacionModel> ubicaciones = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUbicaciones();
  }

  Future<void> _loadUbicaciones() async {
    final data = await UbicacionService.getUserUbicaciones(widget.userId);
    setState(() {
      ubicaciones = data;
      isLoading = false;
    });
  }

  void _showAddUbicacionDialog() async {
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

  void _mostrarFormularioUbicacion(LatLng coordenadas, String direccionEstimada) {
    final nombreController = TextEditingController();
    final direccionController = TextEditingController(text: direccionEstimada);
    final referenciaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar Ubicación'),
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Coordenadas:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Latitud: ${coordenadas.latitude.toStringAsFixed(6)}'),
                    Text('Longitud: ${coordenadas.longitude.toStringAsFixed(6)}'),
                  ],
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
          TextButton(
            onPressed: () {
              final ubicacionTemporal = UbicacionModel(
                userId: widget.userId,
                nombre: 'Ubicación temporal',
                direccion: direccionEstimada,
                referencia: null,
                latitud: coordenadas.latitude,
                longitud: coordenadas.longitude,
              );
              Navigator.pop(context);
              Navigator.pop(context, ubicacionTemporal);
            },
            child: const Text('Usar sin guardar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreController.text.isNotEmpty && direccionController.text.isNotEmpty) {
                final ubicacion = UbicacionModel(
                  userId: widget.userId,
                  nombre: nombreController.text,
                  direccion: direccionController.text,
                  referencia: referenciaController.text.isNotEmpty ? referenciaController.text : null,
                  latitud: coordenadas.latitude,
                  longitud: coordenadas.longitude,
                );
                
                final success = await UbicacionService.saveUbicacion(ubicacion);
                if (success) {
                  Navigator.pop(context);
                  _loadUbicaciones();
                  Navigator.pop(context, ubicacion);
                }
              }
            },
            child: const Text('Guardar y usar'),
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
              const Text('Seleccionar Ubicación',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: _showAddUbicacionDialog,
                icon: const Icon(Icons.add, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (ubicaciones.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_off, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No tienes ubicaciones guardadas'),
                    Text('Toca + para agregar una nueva'),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: ubicaciones.length,
                itemBuilder: (context, index) {
                  final ubicacion = ubicaciones[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.location_on, color: Colors.red),
                      title: Text(ubicacion.nombre),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ubicacion.direccion),
                          if (ubicacion.referencia != null)
                            Text('Ref: ${ubicacion.referencia}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      onTap: () => Navigator.pop(context, ubicacion),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final result = await showDialog<bool>(
                                context: context,
                                builder: (context) => EditarUbicacionModal(ubicacion: ubicacion),
                              );
                              if (result == true) {
                                _loadUbicaciones();
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              if (ubicacion.id != null) {
                                await UbicacionService.deleteUbicacion(ubicacion.id!);
                                _loadUbicaciones();
                              }
                            },
                          ),
                        ],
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