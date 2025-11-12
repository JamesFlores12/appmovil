import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../models/ubicacion_model.dart';
import '../../../services/ubicacion_service.dart';
import 'mapa_ubicacion.dart';

class EditarUbicacionModal extends StatefulWidget {
  final UbicacionModel ubicacion;

  const EditarUbicacionModal({super.key, required this.ubicacion});

  @override
  State<EditarUbicacionModal> createState() => _EditarUbicacionModalState();
}

class _EditarUbicacionModalState extends State<EditarUbicacionModal> {
  late TextEditingController _nombreController;
  late TextEditingController _direccionController;
  late TextEditingController _referenciaController;
  late double _latitud;
  late double _longitud;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.ubicacion.nombre);
    _direccionController = TextEditingController(text: widget.ubicacion.direccion);
    _referenciaController = TextEditingController(text: widget.ubicacion.referencia ?? '');
    _latitud = widget.ubicacion.latitud;
    _longitud = widget.ubicacion.longitud;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _direccionController.dispose();
    _referenciaController.dispose();
    super.dispose();
  }

  void _abrirMapa() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapaUbicacion(
          ubicacionInicial: LatLng(_latitud, _longitud),
          onUbicacionSeleccionada: (coordenadas, direccionEstimada) {
            setState(() {
              _latitud = coordenadas.latitude;
              _longitud = coordenadas.longitude;
              if (_direccionController.text.isEmpty) {
                _direccionController.text = direccionEstimada;
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _guardarCambios() async {
    if (_nombreController.text.isEmpty || _direccionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre y dirección son obligatorios'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final ubicacionActualizada = UbicacionModel(
        id: widget.ubicacion.id,
        userId: widget.ubicacion.userId,
        nombre: _nombreController.text,
        direccion: _direccionController.text,
        referencia: _referenciaController.text.isNotEmpty ? _referenciaController.text : null,
        latitud: _latitud,
        longitud: _longitud,
        esPrincipal: widget.ubicacion.esPrincipal,
      );

      final success = await UbicacionService.updateUbicacion(ubicacionActualizada);
      
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ubicación actualizada correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al actualizar la ubicación'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al actualizar la ubicación'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_location, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Editar Ubicación',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre *',
                        hintText: 'Ej: Casa, Trabajo',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: _direccionController,
                      decoration: const InputDecoration(
                        labelText: 'Dirección *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    
                    TextField(
                      controller: _referenciaController,
                      decoration: const InputDecoration(
                        labelText: 'Referencia (opcional)',
                        hintText: 'Ej: Cerca del parque',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.info),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Coordenadas y botón de mapa
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.map, color: Colors.blue),
                              const SizedBox(width: 8),
                              const Text(
                                'Coordenadas:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: _abrirMapa,
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Cambiar'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Latitud: ${_latitud.toStringAsFixed(6)}'),
                          Text('Longitud: ${_longitud.toStringAsFixed(6)}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Footer
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardarCambios,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}