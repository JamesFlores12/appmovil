import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/pedido_model.dart';
import '../../services/pedido_service.dart';
import 'dart:async';

class MapaConductor extends StatefulWidget {
  final PedidoModel pedido;

  const MapaConductor({super.key, required this.pedido});

  @override
  State<MapaConductor> createState() => _MapaConductorState();
}

class _MapaConductorState extends State<MapaConductor> {
  final MapController _mapController = MapController();
  LatLng? _conductorPosition;
  LatLng? _destinationPosition;
  Timer? _locationTimer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _startLocationUpdates();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    // Obtener ubicación de destino
    if (widget.pedido.datosUbicacion != null) {
      _destinationPosition = LatLng(
        widget.pedido.datosUbicacion!.latitud,
        widget.pedido.datosUbicacion!.longitud,
      );
    }
    
    // Obtener ubicación inicial del conductor
    await _updateConductorLocation();
    
    setState(() => _isLoading = false);
  }

  void _startLocationUpdates() {
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _updateConductorLocation();
    });
  }

  Future<void> _updateConductorLocation() async {
    try {
      final response = await PedidoService.getUbicacionConductor(widget.pedido.id!);
      if (response != null && response['ubicacion_conductor'] != null) {
        final ubicacion = response['ubicacion_conductor'];
        setState(() {
          _conductorPosition = LatLng(
            ubicacion['latitud'].toDouble(),
            ubicacion['longitud'].toDouble(),
          );
        });
      }
    } catch (e) {
      print('Error obteniendo ubicación del conductor: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubicación del Conductor'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.purple.shade50,
            child: Row(
              children: [
                const Icon(Icons.local_shipping, color: Colors.purple, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${widget.pedido.id?.substring(0, 8) ?? 'N/A'}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Text('Tu pedido está en camino', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.purple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'EN CAMINO',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _destinationPosition ?? const LatLng(-17.3895, -66.1568),
                          initialZoom: 15.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.la_suprema',
                          ),
                          MarkerLayer(
                            markers: _buildMarkers(),
                          ),
                          if (_conductorPosition != null && _destinationPosition != null)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: [_conductorPosition!, _destinationPosition!],
                                  strokeWidth: 3.0,
                                  color: Colors.purple,
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (_conductorPosition == null)
                        Container(
                          color: Colors.black54,
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.location_searching, size: 64, color: Colors.white),
                                SizedBox(height: 16),
                                Text(
                                  'Esperando ubicación del conductor...',
                                  style: TextStyle(color: Colors.white, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _centerMap,
                          backgroundColor: Colors.purple,
                          child: const Icon(Icons.my_location, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Información de entrega',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                if (widget.pedido.datosUbicacion != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(widget.pedido.datosUbicacion!.direccion),
                      ),
                    ],
                  ),
                  if (widget.pedido.datosUbicacion!.referencia != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.grey, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Ref: ${widget.pedido.datosUbicacion!.referencia}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.shopping_bag, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text('${widget.pedido.items.length} productos'),
                    const Spacer(),
                    Text(
                      'Total: Bs. ${widget.pedido.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers() {
    List<Marker> markers = [];

    // Marcador del conductor
    if (_conductorPosition != null) {
      markers.add(
        Marker(
          point: _conductorPosition!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.purple,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(
              Icons.local_shipping,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }

    // Marcador de destino
    if (_destinationPosition != null) {
      markers.add(
        Marker(
          point: _destinationPosition!,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Icon(
              Icons.location_on,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }

    return markers;
  }

  void _centerMap() {
    if (_conductorPosition != null && _destinationPosition != null) {
      // Centrar entre conductor y destino
      final bounds = LatLngBounds.fromPoints([_conductorPosition!, _destinationPosition!]);
      _mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)));
    } else if (_destinationPosition != null) {
      _mapController.move(_destinationPosition!, 16.0);
    }
  }
}