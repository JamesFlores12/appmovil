import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../services/chatbot_service.dart';
import '../../services/pedido_service.dart';
import '../../services/session_service.dart';
import 'dart:async';

class EnhancedSmartChatbot extends StatefulWidget {
  const EnhancedSmartChatbot({super.key});

  @override
  State<EnhancedSmartChatbot> createState() => _EnhancedSmartChatbotState();
}

class _EnhancedSmartChatbotState extends State<EnhancedSmartChatbot> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  
  late FlutterTts _tts;
  bool _isLoading = false;
  late AnimationController _animationController;
  
  String? _pendingProductId;
  int? _pendingQuantity;

  @override
  void initState() {
    super.initState();
    _initializeTTS();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _addWelcomeMessage();
  }

  void _initializeTTS() async {
    _tts = FlutterTts();
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.setVolume(0.8);
  }

  void _speakMessage(String text) async {
    String cleanText = text
        .replaceAll(RegExp(r'\*\*([^*]+)\*\*'), r'\1')
        .replaceAll(RegExp(r'[🍝🛒📦🚗🌟🛠️💰📊✅⏳👨🍳🎉🔥💬📱🔍📋]'), '')
        .replaceAll('\n', '. ');
    
    await _tts.speak(cleanText);
  }

  void _addWelcomeMessage() {
    setState(() {
      _messages.add(ChatMessage(
        text: '¡Hola! 👋 Soy tu asistente virtual de La Suprema.\n\nPuedo ayudarte con:\n• 🍝 Ver catálogo y precios\n• 🛒 Agregar productos al carrito\n• 📦 Generar pedidos completos\n• 🚗 Consultar estado y ubicación\n• 🌟 Recomendaciones personalizadas\n• 🛠️ Soporte técnico\n\n¿En qué puedo ayudarte hoy?',
        isUser: false,
        timestamp: DateTime.now(),
        hasActions: true,
      ));
    });
  }

  void _sendMessage([String? text]) async {
    final message = text ?? _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _controller.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await ChatbotService.sendMessage(message);
      final botMessage = ChatMessage(
        text: response['response'] ?? 'No pude procesar tu mensaje',
        isUser: false,
        timestamp: DateTime.now(),
        intent: response['intent'],
        hasActions: response['action'] == 'confirm_add_to_cart' || 
                   response['intent'] == 'catalog' || 
                   response['intent'] == 'order_status' ||
                   response['action'] == 'need_location' ||
                   response['action'] == 'select_location' ||
                   response['action'] == 'need_billing' ||
                   response['action'] == 'select_billing',
        action: response['action'],
        productId: response['product']?['_id'],
        quantity: response['quantity'],
        ubicaciones: response['ubicaciones'],
        facturas: response['facturas'],
      );
      
      if (response['action'] == 'confirm_add_to_cart') {
        _pendingProductId = response['product']?['_id'];
        _pendingQuantity = response['quantity'];
      }

      setState(() {
        _messages.add(botMessage);
        _isLoading = false;
      });
      
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'Error al procesar tu mensaje. Intenta nuevamente.',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Acciones Rápidas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildQuickActionButton('🍝 Catálogo', () {
              Navigator.pop(context);
              _sendMessage('Catálogo');
            }),
            _buildQuickActionButton('🛒 Mi Carrito', () {
              Navigator.pop(context);
              _sendMessage('Ver carrito');
            }),
            _buildQuickActionButton('📦 Estado Pedido', () {
              Navigator.pop(context);
              _sendMessage('Estado pedido');
            }),
            _buildQuickActionButton('🌟 Recomendaciones', () {
              Navigator.pop(context);
              _sendMessage('Recomienda');
            }),
            _buildQuickActionButton('🗑️ Vaciar Carrito', () {
              Navigator.pop(context);
              _sendMessage('Vaciar carrito');
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(String text, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade50,
          foregroundColor: Colors.green.shade700,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(text, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Future<void> _confirmAddToCart(String productId, int quantity) async {
    setState(() => _isLoading = true);
    
    try {
      final response = await ChatbotService.confirmAddToCart(productId, quantity);
      
      final botMessage = ChatMessage(
        text: response['response'] ?? 'Producto agregado al carrito',
        isUser: false,
        timestamp: DateTime.now(),
      );
      
      setState(() {
        _messages.add(botMessage);
        _isLoading = false;
        _pendingProductId = null;
        _pendingQuantity = null;
      });
      
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'Error al agregar al carrito: ${e.toString()}',
          isUser: false,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.smart_toy, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Asistente La Suprema', 
                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text('En línea • IA', 
                       style: TextStyle(fontSize: 12, color: Colors.green)),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showQuickActions,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  return _buildLoadingMessage();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(17.5),
              ),
              child: const Icon(Icons.smart_toy, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.green : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(message.isUser ? 20 : 5),
                  bottomRight: Radius.circular(message.isUser ? 5 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  if (message.hasActions) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (message.action == 'confirm_add_to_cart') ...[
                          _buildActionChip('🛒 Agregar al Carrito', () => _confirmAddToCart(message.productId!, message.quantity!)),
                          _buildActionChip('❌ Cancelar', () => _sendMessage('Cancelar')),
                        ] else if (message.action == 'show_orders') ...[
                          _buildActionChip('📱 Ver Mis Pedidos', () => Navigator.pushNamed(context, '/mis-pedidos')),
                          _buildActionChip('🔍 Rastrear Pedido', () => _sendMessage('Rastrear mi pedido')),
                        ] else if (message.action == 'show_cart_items') ...[
                          _buildActionChip('📋 Generar Pedido', () => _sendMessage('Generar pedido')),
                          _buildActionChip('🗑️ Vaciar Carrito', () => _sendMessage('Vaciar carrito')),
                          _buildActionChip('🛒 Seguir Comprando', () => _sendMessage('Mostrar catálogo')),
                        ] else if (message.action?.contains('products') == true) ...[
                          _buildActionChip('🛒 Agregar Producto', () => _sendMessage('Quiero 1 del primer producto')),
                          _buildActionChip('📋 Ver Catálogo', () => _sendMessage('Mostrar catálogo completo')),
                        ] else if (message.intent == 'order_status') ...[
                          _buildActionChip('📱 Ir a Mis Pedidos', () => Navigator.pushNamed(context, '/mis-pedidos')),
                        ] else if (message.action == 'need_location') ...[
                          _buildActionChip('📍 Ir a Mis Ubicaciones', () => Navigator.pushNamed(context, '/mis-ubicaciones')),
                        ] else if (message.action == 'select_location') ...[
                          if (message.ubicaciones != null)
                            ...List.generate(
                              message.ubicaciones!.length,
                              (index) => _buildActionChip(
                                '📍 Opción ${index + 1}',
                                () => _sendMessage('Opción ${index + 1}'),
                              ),
                            ),
                        ] else if (message.action == 'need_billing') ...[
                          _buildActionChip('🧾 Ir a Mis Facturas', () => Navigator.pushNamed(context, '/mis-facturas')),
                        ] else if (message.action == 'select_billing') ...[
                          if (message.facturas != null)
                            ...List.generate(
                              message.facturas!.length,
                              (index) => _buildActionChip(
                                '🧾 Opción ${index + 1}',
                                () => _sendMessage('Opción ${index + 1}'),
                              ),
                            ),
                        ] else ...[
                          _buildActionChip('🍝 Catálogo', () => _sendMessage('Muéstrame el catálogo')),
                          _buildActionChip('🛒 Mi Carrito', () => _sendMessage('Ver mi carrito')),
                          _buildActionChip('📦 Estado', () => _sendMessage('Estado de mi pedido')),
                          _buildActionChip('🌟 Recomendar', () => _sendMessage('¿Qué me recomiendas?')),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade600],
                ),
                borderRadius: BorderRadius.circular(17.5),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.green.shade700, 
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade400, Colors.green.shade600],
              ),
              borderRadius: BorderRadius.circular(17.5),
            ),
            child: const Icon(Icons.smart_toy, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade400),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Escribiendo...', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Escribe tu mensaje...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _sendMessage(),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? intent;
  final bool hasActions;
  final String? action;
  final String? productId;
  final int? quantity;
  final List<dynamic>? ubicaciones;
  final List<dynamic>? facturas;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.intent,
    this.hasActions = false,
    this.action,
    this.productId,
    this.quantity,
    this.ubicaciones,
    this.facturas,
  });
}