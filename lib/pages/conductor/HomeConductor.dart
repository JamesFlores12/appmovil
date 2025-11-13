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
      bottomNavigationBar: Builder(
        builder: (context) {
          final screenHeight = MediaQuery.of(context).size.height;
          final isSmallScreen = screenHeight < 700;
          final isVerySmallScreen = screenHeight < 600;
          
          return ClipPath(
            clipper: BottomCurveClipper(),
            child: Container(
              height: isVerySmallScreen ? 55 : (isSmallScreen ? 60 : 70),
              color: Colors.green.shade100,
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                selectedItemColor: Colors.green,
                unselectedItemColor: Colors.grey.shade600,
                showSelectedLabels: !isVerySmallScreen,
                showUnselectedLabels: !isVerySmallScreen,
                selectedFontSize: isSmallScreen ? 10 : 12,
                unselectedFontSize: isSmallScreen ? 9 : 11,
                iconSize: isVerySmallScreen ? 18 : (isSmallScreen ? 20 : 24),
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined), 
                    label: isVerySmallScreen ? '' : 'Inicio'
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.qr_code_scanner), 
                    label: isVerySmallScreen ? '' : 'Escanear'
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
                              padding: EdgeInsets.all(isSmallScreen ? 1 : 2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: BoxConstraints(
                                minWidth: isSmallScreen ? 12 : 16,
                                minHeight: isSmallScreen ? 12 : 16,
                              ),
                              child: Text(
                                '$_pedidosPendientes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isSmallScreen ? 8 : 10,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                    label: isVerySmallScreen ? '' : 'Pedidos'
                  ),
                ],
              ),
            ),
          );
        },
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
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    
    return Drawer(
      width: screenWidth * 0.75,
      child: Column(
        children: [
          ClipPath(
            clipper: TopCurveClipper(),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(isSmallScreen ? 20 : 32),
              color: Colors.green,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola',
                      style: TextStyle(
                        color: Colors.white, 
                        fontSize: isSmallScreen ? 14 : 18
                      ),
                    ),
                    Text(
                      userName,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 16 : 20,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    SizedBox(height: isSmallScreen ? 4 : 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 8 : 12, 
                        vertical: isSmallScreen ? 2 : 4
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Conductor',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: isSmallScreen ? 10 : 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.person_outline, 
                    color: Colors.green,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  title: Text(
                    'Mi perfil',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 16),
                  ),
                  dense: isSmallScreen,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const PerfilCliente()));
                  },
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.description_outlined, 
                    color: Colors.green,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  title: Text(
                    'Términos y condiciones',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 16),
                  ),
                  dense: isSmallScreen,
                ),
                ListTile(
                  leading: Icon(
                    Icons.help_outline, 
                    color: Colors.green,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  title: Text(
                    'Centro de ayuda',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 16),
                  ),
                  dense: isSmallScreen,
                ),
                ListTile(
                  leading: Icon(
                    Icons.logout, 
                    color: Colors.green,
                    size: isSmallScreen ? 20 : 24,
                  ),
                  title: Text(
                    'Cerrar sesión',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 16),
                  ),
                  dense: isSmallScreen,
                  onTap: () async {
                    await SessionService.clearSession();
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const IniciarSesionCliente()));
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 16),
            child: Text(
              'Versión 1.11.1.7727',
              style: TextStyle(
                color: Colors.grey,
                fontSize: isSmallScreen ? 10 : 12,
              ),
            ),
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