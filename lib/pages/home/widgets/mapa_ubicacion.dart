import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class MapaUbicacion extends StatefulWidget {
  final LatLng? ubicacionInicial;
  final Function(LatLng, String) onUbicacionSeleccionada;

  const MapaUbicacion({
    super.key,
    this.ubicacionInicial,
    required this.onUbicacionSeleccionada,
  });

  @override
  State<MapaUbicacion> createState() => _MapaUbicacionState();
}

class _MapaUbicacionState extends State<MapaUbicacion> {
  final MapController _mapController = MapController();
  LatLng _ubicacionSeleccionada = const LatLng(-16.5000, -68.1193);
  bool _cargandoUbicacion = false;
  String _direccionEstimada = '';

  @override
  void initState() {
    super.initState();
    if (widget.ubicacionInicial != null) {
      _ubicacionSeleccionada = widget.ubicacionInicial!;
      _generarDireccionEstimada();
      // Mover el mapa a la ubicación inicial
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(_ubicacionSeleccionada, 15.0);
      });
    } else {
      // Solo obtener ubicación actual si no hay ubicación inicial
      _obtenerUbicacionActual();
    }
  }

  Future<void> _obtenerUbicacionActual() async {
    setState(() => _cargandoUbicacion = true);
    
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _cargandoUbicacion = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _cargandoUbicacion = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _cargandoUbicacion = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _ubicacionSeleccionada = LatLng(position.latitude, position.longitude);
        _cargandoUbicacion = false;
      });
      
      _mapController.move(_ubicacionSeleccionada, 15.0);
      _generarDireccionEstimada();
    } catch (e) {
      setState(() => _cargandoUbicacion = false);
    }
  }

  void _generarDireccionEstimada() {
    final lat = _ubicacionSeleccionada.latitude.toStringAsFixed(4);
    final lng = _ubicacionSeleccionada.longitude.toStringAsFixed(4);
    setState(() {
      _direccionEstimada = 'Ubicación: $lat, $lng';
    });
  }

  void _confirmarUbicacion() {
    print('Confirmando ubicación: $_ubicacionSeleccionada');
    Navigator.pop(context);
    widget.onUbicacionSeleccionada(_ubicacionSeleccionada, _direccionEstimada);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Ubicación'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _cargandoUbicacion ? null : _obtenerUbicacionActual,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _ubicacionSeleccionada,
              initialZoom: 13.0,
              onTap: (tapPosition, point) {
                setState(() {
                  _ubicacionSeleccionada = point;
                });
                _generarDireccionEstimada();
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.la_suprema',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _ubicacionSeleccionada,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ubicación seleccionada:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _direccionEstimada,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirmarUbicacion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('Confirmar Ubicación'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          if (_cargandoUbicacion)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Obteniendo ubicación...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}