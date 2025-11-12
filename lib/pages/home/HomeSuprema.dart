import 'package:flutter/material.dart';
import 'package:la_suprema/pages/home/fragments/home.fragment.dart';
import 'PerfilCliente.dart';
import 'MisUbicaciones.dart';
import 'MisFacturas.dart';
import 'MisPedidos.dart';
import 'Favoritos.dart';
import 'Carrito.dart';
import '../chatbot/enhanced_smart_chatbot.dart';
import '../login/inicioSesion/IniciarSesion_Cliente.dart';
import '../../services/session_service.dart';

class HomeSuprema extends StatefulWidget {
  const HomeSuprema({super.key});

  @override
  State<HomeSuprema> createState() => _HomeSupremaState();
}

class _HomeSupremaState extends State<HomeSuprema> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const HomeContent(),
    const FavoritosScreen(), 
    const EnhancedSmartChatbot(), 
    const MisPedidos(), 
    const CarritoScreen(), 
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const CustomDrawer(),
      body: SafeArea(child: _widgetOptions[_selectedIndex]),
      bottomNavigationBar: ClipPath(
        clipper: BottomCurveClipper(),
        child: Container(
          height: 70,
          color: Colors.amber.shade100,
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.red,
            unselectedItemColor: Colors.grey.shade600,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined), label: 'Inicio'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border), label: 'Favoritos'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.smart_toy_outlined), label: 'Asistente'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2_outlined), label: 'Pedidos'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart_outlined), label: 'Carrito'),
            ],
          ),
        ),
      ),
    );
  }
}

// class HomeContent extends StatelessWidget {
//   const HomeContent({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Positioned(
//           top: 0,
//           left: 0,
//           right: 0,
//           child: ClipPath(
//             clipper: TopCurveClipper(),
//             child: Container(
//               height: 140,
//               color: Colors.red,
//             ),
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Image.asset(
//                     'lib/assets/portada.png',
//                     height: 80,
//                   ),
//                   Row(
//                     children: [
//                       const Icon(Icons.notifications_none, color: Colors.white),
//                       const SizedBox(width: 16),
//                       Builder(
//                         builder: (context) => IconButton(
//                           icon: const Icon(Icons.menu, color: Colors.white),
//                           onPressed: () => Scaffold.of(context).openDrawer(),
//                         ),
//                       )
//                     ],
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(30),
//                   boxShadow: const [
//                     BoxShadow(
//                       color: Colors.black26,
//                       blurRadius: 4,
//                       offset: Offset(0, 2),
//                     )
//                   ],
//                 ),
//                 child: const TextField(
//                   decoration: InputDecoration(
//                     hintText: '¿Buscas algún producto?',
//                     prefixIcon: Padding(
//                       padding: EdgeInsets.only(left: 12, right: 8, bottom: 2),
//                       child: Icon(Icons.search),
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(vertical: 18),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 10),
//                       const Text(
//                         'Catálogo',
//                         style: TextStyle(
//                             fontSize: 20, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 20),
//                       const CategoryCarousel(title: 'Fideos'),
//                       const CategoryCarousel(title: 'Harina'),
//                       const CategoryCarousel(title: 'Galletas'),
//                       const CategoryCarousel(title: 'Avena'),
//                       const CategoryCarousel(title: 'Queques'),
//                       const SizedBox(height: 100),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

class CategoryCarousel extends StatelessWidget {
  final String title;
  const CategoryCarousel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (context, index) {
              return Container(
                width: 130,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.fastfood,
                          size: 40, color: Colors.orange),
                      const SizedBox(height: 10),
                      Text('$title Suprema',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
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

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String userName = 'Usuario';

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
              color: Colors.red,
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
                  ],
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: Colors.red),
            title: const Text('Mi perfil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PerfilCliente()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined, color: Colors.red),
            title: const Text('Mis ubicaciones'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const MisUbicaciones()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.business_outlined, color: Colors.red),
            title: const Text('NITs / Razón Social'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const MisFacturas()));
            },
          ),

          const Divider(),
          const ListTile(
            leading: Icon(Icons.description_outlined, color: Colors.red),
            title: Text('Términos y condiciones'),
          ),
          const ListTile(
            leading: Icon(Icons.help_outline, color: Colors.red),
            title: Text('Centro de ayuda'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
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
