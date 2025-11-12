import 'package:flutter/material.dart';
import 'pages/login/splash_screen.dart';
import 'pages/conductor/DetallePedidoConductor.dart';
import 'pages/conductor/PedidosConductor.dart';
import 'pages/home/MisPedidos.dart';
import 'pages/home/MapaConductor.dart';
import 'pages/home/HomeSuprema.dart';
import 'services/database_init_service.dart';
import 'models/pedido_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar MongoDB Atlas
  await DatabaseInitService.initializeDatabase();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Suprema App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomeSuprema(),
        '/detalle-pedido-conductor': (context) {
          final pedido = ModalRoute.of(context)!.settings.arguments as PedidoModel;
          return DetallePedidoConductor(pedido: pedido);
        },
        '/pedidos-conductor': (context) => const PedidosConductor(),
        '/mis-pedidos': (context) => const MisPedidos(),
        '/mapa-conductor': (context) {
          final pedido = ModalRoute.of(context)!.settings.arguments as PedidoModel;
          return MapaConductor(pedido: pedido);
        },
      },
    );
  }
}
