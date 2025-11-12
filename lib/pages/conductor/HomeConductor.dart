import 'package:flutter/material.dart';
import 'PedidosConductor.dart';
import 'EscanearQRSimple.dart';
import 'fragments/inicio_conductor.dart';
import '../login/inicioSesion/IniciarSesion_Cliente.dart';
import '../../services/session_service.dart';
import '../home/PerfilCliente.dart';

class HomeConductor extends StatefulWidget {
  const HomeConductor({super.key});

  @override
  State<HomeConductor> createState() => _HomeConductorState();
}

class _HomeConductorState extends State<HomeConductor> {
  int _selectedIndex = 0;
  int _pedidosPendientes = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const InicioConductor(),
    const EscanearQRSimple(),
    const PedidosConductor(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _updatePedidosPendientes(int count) {
    setState(() {
      _pedidosPendientes = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const ConductorDrawer(),
      body: _selectedIndex == 0 
        ? InicioConductor(onPedidosUpdate: _updatePedidosPendientes)
        : _widgetOptions[_selectedIndex],
      bottomNavigationBar: ClipPath(
        clipper: BottomCurveClipper(),
        child: Container(
          height: 70,
          color: Colors.green.shade100,
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.green,
            unselectedItemColor: Colors.grey.shade600,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined), 
                label: 'Inicio'
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.qr_code_scanner), 
                label: 'Escanear'
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    const Icon(Icons.delivery_dining_outlined),
                    if (_pedidosPendientes > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$_pedidosPendientes',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                label: 'Pedidos'
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, 20);
    path.quadraticBezierTo(size.width / 2, -20, size.width, 20);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class ConductorDrawer extends StatefulWidget {
  const ConductorDrawer({super.key});

  @override
  State<ConductorDrawer> createState() => _ConductorDrawerState();
}

class _ConductorDrawerState extends State<ConductorDrawer> {
  String userName = 'Conductor';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await SessionService.getCurrentUser();
    if (user != null) {
      setState(() {
        userName = '${user.nombre} ${user.apellido}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          ClipPath(
            clipper: TopCurveClipper(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              color: Colors.green,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Hola',
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                    Text(userName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Conductor',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: Colors.green),
            title: const Text('Mi perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PerfilCliente()));
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.description_outlined, color: Colors.green),
            title: Text('Términos y condiciones'),
          ),
          const ListTile(
            leading: Icon(Icons.help_outline, color: Colors.green),
            title: Text('Centro de ayuda'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.green),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              await SessionService.clearSession();
              Navigator.pop(context);
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const IniciarSesionCliente()));
            },
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text('Versión 1.11.1.7727',
                style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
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