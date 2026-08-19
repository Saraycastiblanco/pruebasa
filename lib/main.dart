import 'dart:async';
import 'package:flutter/material.dart';

// Simple carrito global (mini-estado):
class CartItem {
  final String id;
  final String title;
  final String subtitle;
  final int price; // en COP, sin separadores
  int qty;
  final String imageUrl;

  CartItem({required this.id, required this.title, required this.subtitle, required this.price, this.qty = 1, required this.imageUrl});
}

class CartModel extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get total => _items.values.fold(0, (s, it) => s + it.price * it.qty);

  int get count => _items.values.fold(0, (s, it) => s + it.qty);

  void add(CartItem item) {
    if (_items.containsKey(item.id)) {
      _items[item.id]!.qty += 1;
    } else {
      _items[item.id] = item;
    }
    notifyListeners();
  }

  void remove(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void changeQty(String id, int delta) {
    if (!_items.containsKey(id)) return;
    _items[id]!.qty += delta;
    if (_items[id]!.qty <= 0) _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

final CartModel cart = CartModel();

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Enviar errores Flutter a la consola
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  // Ejecutar la app dentro de una zona para capturar errores no manejados
  runZonedGuarded<Future<void>>(() async {
    // Mostrar errores fatales en pantalla para evitar pantalla en blanco
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Material(
        color: const Color(0xFF09090B),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Se produjo un error:\n${details.exceptionAsString()}',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    };

    runApp(const GymZoneApp());
  }, (error, stack) {
    // Esto aparecerá en la salida del terminal y en la consola del host
    // cuando el usuario ejecute `flutter run` o abra DevTools.
    // Mantener simple: imprimimos la excepción y la traza.
    // El ErrorWidget.builder también mostrará un mensaje en pantalla.
    // ignore: avoid_print
    print('Unhandled zone error:');
    // ignore: avoid_print hola
    print(error);
    // ignore: avoid_print
    print(stack);
  });
}

class GymZoneApp extends StatelessWidget {
  const GymZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF90EE00); // Verde neón de Figma
    
    return MaterialApp(
      title: 'GymZone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF09090B),
        primaryColor: primaryGreen,
        colorScheme: const ColorScheme.dark(
          primary: primaryGreen,
          surface: Color(0xFF18181B),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    FitMenuScreen(),
    RoutinesScreen(),
    PlansScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    const greenColor = Color(0xFF90EE00);

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF121214),
        selectedItemColor: greenColor,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_outlined),
            activeIcon: Icon(Icons.restaurant),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_outlined),
            activeIcon: Icon(Icons.fitness_center),
            label: 'Rutinas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card_outlined),
            activeIcon: Icon(Icons.credit_card),
            label: 'Planes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
 
// Diálogos de autenticación (login / registro) y pantalla de perfil
const _authCardBg = Color(0xFF131A26);
const _authFieldBg = Color(0xFF05070A);
const _authLabelColor = Color(0xFF8FA6B8);

class _AuthCornerPainter extends CustomPainter {
  const _AuthCornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = HomeScreen.greenColor;
    const corner = 22.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(corner, 0)
        ..lineTo(0, corner)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height)
        ..lineTo(size.width - corner, size.height)
        ..lineTo(size.width, size.height - corner)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _authField(String label, String hint, {bool obscureText = false, TextInputType? keyboardType, TextEditingController? controller, Widget? trailing}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: _authLabelColor, fontSize: 12, letterSpacing: 0.8))),
          ?trailing,
        ],
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF6B7684)),
          filled: true,
          fillColor: _authFieldBg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: HomeScreen.greenColor), borderRadius: BorderRadius.zero),
        ),
      ),
    ],
  );
}

Widget _authShell(BuildContext context, {VoidCallback? onBack, required List<Widget> children}) {
  return Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(24),
    child: CustomPaint(
      foregroundPainter: const _AuthCornerPainter(),
      child: Container(
        width: 380,
        decoration: BoxDecoration(
          color: _authCardBg,
          border: Border.all(color: HomeScreen.greenColor),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (onBack != null)
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, color: Colors.white70),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _authTitle(String text, {IconData? icon, bool centered = false}) {
  return Column(
    crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          if (icon != null) ...[Icon(icon, color: HomeScreen.greenColor, size: 22), const SizedBox(width: 8)],
          Flexible(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w300, letterSpacing: 1))),
        ],
      ),
      const SizedBox(height: 8),
      Container(width: 64, height: 3, color: HomeScreen.greenColor),
    ],
  );
}

Widget _authPrimaryButton(String label, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: HomeScreen.greenColor,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: const RoundedRectangleBorder(),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5)),
    ),
  );
}

Widget _authSecondaryButton(String label, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Color(0xFF3A4654)),
        shape: const RoundedRectangleBorder(),
      ),
      child: Text(label, style: const TextStyle(color: _authLabelColor, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    ),
  );
}

Widget _authFooter(String text, String link, VoidCallback onTap) {
  return Center(
    child: Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(text, style: const TextStyle(color: _authLabelColor, fontSize: 13)),
        GestureDetector(
          onTap: onTap,
          child: Text(link, style: const TextStyle(color: HomeScreen.greenColor, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

Future<void> showLoginDialog(BuildContext context) async {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _authShell(
      dialogContext,
      children: [
        _authTitle('INICIAR SESIÓN'),
        const SizedBox(height: 20),
        _authField('EMAIL', 'tu@email.com', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _authField(
          'CONTRASEÑA',
          '••••••••',
          obscureText: true,
          trailing: GestureDetector(
            onTap: () {
              Navigator.of(dialogContext).pop();
              showForgotPasswordDialog(context);
            },
            child: const Text('¿OLVIDASTE TU CONTRASEÑA?', style: TextStyle(color: HomeScreen.greenColor, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 20),
        _authPrimaryButton('INICIAR SESIÓN', () => Navigator.of(dialogContext).pop()),
        const SizedBox(height: 16),
        _authFooter('¿No tienes cuenta? ', 'Regístrate aquí', () {
          Navigator.of(dialogContext).pop();
          showRegisterDialog(context);
        }),
      ],
    ),
  );
}

Future<void> showRegisterDialog(BuildContext context) async {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _authShell(
      dialogContext,
      children: [
        _authTitle('REGÍSTRATE'),
        const SizedBox(height: 20),
        _authField('NOMBRE COMPLETO', 'Tu nombre'),
        const SizedBox(height: 16),
        _authField('EMAIL', 'tu@email.com', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _authField('CONTRASEÑA', '••••••••', obscureText: true),
        const SizedBox(height: 16),
        _authField('TELÉFONO', '+57 123 456 789', keyboardType: TextInputType.phone),
        const SizedBox(height: 20),
        _authPrimaryButton('CREAR CUENTA', () => Navigator.of(dialogContext).pop()),
        const SizedBox(height: 16),
        _authFooter('¿Ya tienes cuenta? ', 'Inicia sesión', () {
          Navigator.of(dialogContext).pop();
          showLoginDialog(context);
        }),
      ],
    ),
  );
}

Future<void> showForgotPasswordDialog(BuildContext context) async {
  final emailCtrl = TextEditingController();
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _authShell(
      dialogContext,
      onBack: () {
        Navigator.of(dialogContext).pop();
        showLoginDialog(context);
      },
      children: [
        _authTitle('RECUPERAR CONTRASEÑA', icon: Icons.mail_outline),
        const SizedBox(height: 16),
        const Text(
          'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.',
          style: TextStyle(color: _authLabelColor, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 20),
        _authField('CORREO ELECTRÓNICO', 'tu@email.com', keyboardType: TextInputType.emailAddress, controller: emailCtrl),
        const SizedBox(height: 20),
        _authPrimaryButton('ENVIAR ENLACE', () {
          final email = emailCtrl.text.trim();
          Navigator.of(dialogContext).pop();
          showRecoveryEmailSentDialog(context, email);
        }),
        const SizedBox(height: 12),
        _authSecondaryButton('VOLVER AL LOGIN', () {
          Navigator.of(dialogContext).pop();
          showLoginDialog(context);
        }),
      ],
    ),
  );
}

Future<void> showRecoveryEmailSentDialog(BuildContext context, String email) async {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _authShell(
      dialogContext,
      onBack: () {
        Navigator.of(dialogContext).pop();
        showForgotPasswordDialog(context);
      },
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: HomeScreen.greenColor.withAlpha(30),
              shape: BoxShape.circle,
              border: Border.all(color: HomeScreen.greenColor, width: 2),
            ),
            child: const Icon(Icons.check_circle_outline, color: HomeScreen.greenColor, size: 34),
          ),
        ),
        const SizedBox(height: 20),
        Center(child: _authTitle('¡CORREO ENVIADO!', centered: true)),
        const SizedBox(height: 20),
        const Center(
          child: Text('Enviamos un enlace de recuperación a:', style: TextStyle(color: _authLabelColor, fontSize: 13)),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            email.isEmpty ? 'tu@email.com' : email,
            style: const TextStyle(color: HomeScreen.greenColor, fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Revisa tu bandeja de entrada y carpeta de spam.',
            style: TextStyle(color: Color(0xFF6B7684), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 20),
        _authPrimaryButton('VOLVER AL LOGIN', () {
          Navigator.of(dialogContext).pop();
          showLoginDialog(context);
        }),
      ],
    ),
  );
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoggedIn = false;
  String userName = 'Juan Pérez';
  String userEmail = 'juan@example.com';
  String userPhone = '+57 300 1234567';
  String userPlan = 'Plan Elite';

  @override
  Widget build(BuildContext context) {
    const greenColor = Color(0xFF90EE00);
    const cardBg = Color(0xFF18181B);

    if (!isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('MI PERFIL', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_outline, size: 80, color: greenColor),
                const SizedBox(height: 24),
                const Text(
                  '¿Aún no eres miembro?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Únete a GYMZONE y comienza tu transformación hoy',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => showLoginDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('INICIAR SESIÓN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => showRegisterDialog(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: greenColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('REGISTRARSE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: greenColor)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('MI PERFIL', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => setState(() => isLoggedIn = false),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER CON DATOS DEL USUARIO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: greenColor.withAlpha(128)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: greenColor.withAlpha(50),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: const Icon(Icons.person, size: 40, color: greenColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userPlan,
                          style: const TextStyle(fontSize: 12, color: greenColor, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: greenColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Activo',
                            style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // INFORMACIÓN PERSONAL
            const Text('INFORMACIÓN PERSONAL', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            _buildInfoTile('Email', userEmail, Icons.email_outlined),
            _buildInfoTile('Teléfono', userPhone, Icons.phone_outlined),
            _buildInfoTile('Ubicación', 'Bogotá, Colombia', Icons.location_on_outlined),

            const SizedBox(height: 24),

            // MI PLAN
            const Text('MI PLAN', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: greenColor.withAlpha(128)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Plan Elite', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: greenColor)),
                          const SizedBox(height: 4),
                          const Text('\$100.000/mes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                          const SizedBox(height: 8),
                          const Text('Renovación: 15 Septiembre 2025', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () => showLoginDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: greenColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: const Text('CAMBIAR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // HISTORIAL DE ACTIVIDAD
            const Text('ACTIVIDAD RECIENTE', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            _buildActivityTile('Última visita', 'Hoy a las 6:30 PM', Icons.fitness_center),
            _buildActivityTile('Última compra', 'Ayer - Shake Proteico', Icons.shopping_bag_outlined),
            _buildActivityTile('Clases tomadas', '12 este mes', Icons.school_outlined),

            const SizedBox(height: 24),

            // PREFERENCIAS Y CONFIGURACIÓN
            const Text('CONFIGURACIÓN', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Notificaciones', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Privacidad', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ayuda y Soporte', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              onTap: () {},
            ),

            const SizedBox(height: 24),

            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => showLoginDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: greenColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('INICIAR SESIÓN / REGISTRARSE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF90EE00), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF90EE00), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Pantalla de Carrito + Checkout PSE
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CARRITO', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, _) {
          final items = cart.items;
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Tu carrito está vacío', style: TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('Agrega productos para comenzar', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final it = items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: HomeScreen.cardBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              it.imageUrl,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) => Container(
                                width: 72,
                                height: 72,
                                color: Colors.white10,
                                child: const Icon(Icons.image_not_supported, color: Colors.white24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(it.subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('\$${(it.price * it.qty).toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}', style: const TextStyle(fontWeight: FontWeight.bold, color: HomeScreen.greenColor, fontSize: 13)),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, size: 16, color: HomeScreen.greenColor),
                                      onPressed: () => cart.changeQty(it.id, -1),
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Text('${it.qty}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add, size: 16, color: HomeScreen.greenColor),
                                      onPressed: () => cart.changeQty(it.id, 1),
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: HomeScreen.cardBg,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text('\$${cart.total.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Envío', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        const Text('Gratis', style: TextStyle(color: HomeScreen.greenColor, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('\$${cart.total.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: HomeScreen.greenColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await showLoginDialog(context);
                          if (context.mounted) showCheckoutPSE(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HomeScreen.greenColor,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('PROCEDER AL PAGO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => cart.clear(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Vaciar Carrito', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

// Panel deslizante de carrito (coincide con el diseño: panel lateral con
// encabezado "CARRITO (n)", ícono de basura por ítem, stepper de cantidad
// y resumen con botón "PROCEDER AL PAGO").
Future<void> showCartPanel(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Carrito',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, anim1, anim2) {
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: const Color(0xFF0E0E10),
          child: SizedBox(
            width: 400,
            height: double.infinity,
            child: SafeArea(child: _CartPanel()),
          ),
        ),
      );
    },
    transitionBuilder: (dialogContext, anim1, anim2, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
        child: child,
      );
    },
  );
}

class _CartPanel extends StatelessWidget {
  const _CartPanel();

  String _fmt(int n) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        final items = cart.items;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart_outlined, color: HomeScreen.greenColor, size: 20),
                  const SizedBox(width: 8),
                  Text('CARRITO (${cart.count})', style: const TextStyle(color: HomeScreen.greenColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.shopping_cart_outlined, size: 56, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('Tu carrito está vacío', style: TextStyle(color: Colors.white, fontSize: 15)),
                          SizedBox(height: 6),
                          Text('Agrega productos para comenzar', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final it = items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  it.imageUrl,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => Container(width: 56, height: 56, color: Colors.white10, child: const Icon(Icons.image_not_supported, color: Colors.white24, size: 20)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: Text(it.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))),
                                        InkWell(
                                          onTap: () => cart.remove(it.id),
                                          child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                        ),
                                      ],
                                    ),
                                    if (it.subtitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(it.subtitle, style: const TextStyle(color: HomeScreen.greenColor, fontSize: 11)),
                                    ],
                                    const SizedBox(height: 2),
                                    Text('\$${_fmt(it.price)} COP', style: const TextStyle(color: HomeScreen.greenColor, fontSize: 12, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.remove, size: 14, color: Colors.white),
                                                onPressed: () => cart.changeQty(it.id, -1),
                                                padding: const EdgeInsets.all(6),
                                                constraints: const BoxConstraints(),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                                child: Text('${it.qty}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.add, size: 14, color: Colors.white),
                                                onPressed: () => cart.changeQty(it.id, 1),
                                                padding: const EdgeInsets.all(6),
                                                constraints: const BoxConstraints(),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Spacer(),
                                        Text('\$${_fmt(it.price * it.qty)} COP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            if (items.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text('\$${_fmt(cart.total)} COP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white12),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('\$${_fmt(cart.total)} COP', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: HomeScreen.greenColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await showLoginDialog(context);
                          if (context.mounted) showCheckoutPSE(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: HomeScreen.greenColor,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        icon: const Icon(Icons.shopping_cart_checkout, size: 18),
                        label: const Text('PROCEDER AL PAGO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

Future<void> showCheckoutPSE(BuildContext context) async {
  final banks = [
    'Bancolombia',
    'Banco de Bogotá',
    'Davivienda',
    'BBVA Colombia',
    'Banco Popular',
    'Banco de Occidente',
    'Banco Agrario',
    'Banco Caja Social',
    'Scotiabank Colpatria',
    'Itaú',
    'Bancoomeva',
    'Banco AV Villas',
  ];
  String? selected = banks.first;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF0E0E10),
      title: const Text('PSE - Selecciona tu banco'),
      content: StatefulBuilder(builder: (context, setState) {
        return Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButton<String>(value: selected, dropdownColor: const Color(0xFF0E0E10), items: banks.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(), onChanged: (v) => setState(() => selected = v)),
          const SizedBox(height: 12),
          Text('Total: \$${cart.total} COP', style: const TextStyle(fontWeight: FontWeight.bold)),
        ]);
      }),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('CANCELAR')),
        ElevatedButton(onPressed: () { Navigator.of(context).pop(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Redirigiendo a PSE - Banco: $selected'))); }, child: const Text('CONFIRMAR')),
      ],
    ),
  );
}

// ==========================================
// PANTALLA 1: INICIO (HOME)
// ==========================================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const greenColor = Color(0xFF90EE00);
  static const cardBg = Color(0xFF18181B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.fitness_center, color: greenColor, size: 22),
            SizedBox(width: 8),
            Text.rich(
              TextSpan(
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: 1.2),
                children: [
                  TextSpan(text: 'GYM', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'ZONE', style: TextStyle(color: greenColor)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: cart,
            builder: (context, _) {
              return IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                    if (cart.count > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Center(
                            child: Text(
                              '${cart.count}',
                              style: const TextStyle(fontSize: 10, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () => showCartPanel(context),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HERO BANNER
            Container(
              height: 180,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&q=80'),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'BIENVENIDO A',
                        style: TextStyle(color: greenColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                          children: [
                            TextSpan(text: 'GYM', style: TextStyle(color: Colors.white)),
                            TextSpan(text: 'ZONE', style: TextStyle(color: greenColor)),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Transversal 94 80a 29, Bogotá',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: ElevatedButton(
                      onPressed: () => showLoginDialog(context),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(greenColor),
                        foregroundColor: WidgetStateProperty.all(Colors.black),
                        elevation: WidgetStateProperty.all(2),
                        shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        side: WidgetStateProperty.all(BorderSide.none),
                        overlayColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.hovered) ? Colors.white12 : null),
                      ),
                      child: const Text('ÚNETE', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('ACCESO RÁPIDO', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),

            // BOTONES ACCESO RÁPIDO
            Row(
              children: [
                QuickCard(icon: Icons.fitness_center, title: 'Rutinas', isSelected: true),
                const SizedBox(width: 12),
                QuickCard(icon: Icons.restaurant, title: 'Menú'),
                const SizedBox(width: 12),
                QuickCard(icon: Icons.credit_card, title: 'Planes'),
                const SizedBox(width: 12),
                QuickCard(icon: Icons.person, title: 'Mi Cuenta'),
              ],
            ),

            const SizedBox(height: 24),

            // CLASES DE HOY
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('CLASES DE HOY', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                TextButton(
                  onPressed: () {},
                  child: Row(
                    children: const [
                      Text('Ver más ', style: TextStyle(color: greenColor, fontSize: 12)),
                      Icon(Icons.arrow_forward_ios, color: greenColor, size: 10),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            _buildClassTile('Spinning', 'Ana López', '7:00 AM', '3 cupos'),
            _buildClassTile('CrossFit', 'Juan Pérez', '6:00 PM', '5 cupos'),
            _buildClassTile('Yoga', 'M. González', '9:00 AM', '12 cupos'),

            const SizedBox(height: 24),

            // NUESTROS SERVICIOS
            const Text('NUESTROS SERVICIOS', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.6,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: const [
                _ServiceCard(icon: Icons.fitness_center, title: 'Fuerza', subtitle: 'Pesas & máquinas'),
                _ServiceCard(icon: Icons.favorite, title: 'Cardio', subtitle: 'Spinning & HIIT'),
                _ServiceCard(icon: Icons.groups, title: 'Clases', subtitle: 'Yoga, Zumba y otras clases'),
                _ServiceCard(icon: Icons.bolt, title: 'Personal', subtitle: 'Entrenador 1:1'),
              ],
            ),

            const SizedBox(height: 20),

            // PLAN ELITE
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [greenColor.withAlpha(45), cardBg],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: greenColor.withAlpha(128)),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(128), blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('PLAN ELITE', style: TextStyle(color: greenColor, fontWeight: FontWeight.bold, fontSize: 12)),
                      SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '\$100.000', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            TextSpan(text: '/mes', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('Acceso total + entrenador personal', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () => showLoginDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenColor,
                      foregroundColor: Colors.black,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    child: const Text('VER PLANES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  static Widget _buildClassTile(String name, String trainer, String time, String spots) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: greenColor.withAlpha(38),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: greenColor.withAlpha(90)),
            ),
            child: const Icon(Icons.play_arrow, color: greenColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(trainer, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time, style: const TextStyle(color: greenColor, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(spots, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ServiceCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(128), blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF90EE00).withAlpha(38),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF90EE00).withAlpha(90)),
            ),
            child: Icon(icon, color: const Color(0xFF90EE00), size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11), overflow: TextOverflow.ellipsis),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA: RUTINAS (diseño inicial)
// ==========================================
class _RoutineInfo {
  final String title;
  final String subtitle;
  final String duration;
  final String level;
  final IconData icon;
  final List<String> bullets;
  const _RoutineInfo(this.title, this.subtitle, this.duration, this.level, this.icon, this.bullets);
}

class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key});

  static const _routines = [
    _RoutineInfo('FUERZA', 'Construcción muscular y potencia', '45-60 min', 'Todos los niveles', Icons.fitness_center,
        ['Pesas libres y máquinas', 'Series progresivas', 'Enfoque en técnica', 'Ganancia de fuerza real']),
    _RoutineInfo('HIIT', 'Alta intensidad para quemar grasa', '30-40 min', 'Intermedio - Avanzado', Icons.flash_on,
        ['Intervalos de alta intensidad', 'Quema calórica elevada', 'Sesiones cortas y efectivas', 'Mejora la resistencia']),
    _RoutineInfo('FUNCIONAL', 'Movimientos naturales del cuerpo', '45 min', 'Todos los niveles', Icons.directions_run,
        ['Kettlebells y TRX', 'Mejora de movilidad', 'Prevención de lesiones', 'Trabajo de core']),
    _RoutineInfo('CROSSFIT', 'Entrenamiento de élite', '60 min', 'Avanzado', Icons.show_chart,
        ['Comunidad competitiva', 'Fuerza y resistencia', 'Variedad constante', 'Retos diarios (WOD)']),
    _RoutineInfo('CARDIO', 'Resistencia y salud cardiovascular', '30-45 min', 'Todos los niveles', Icons.favorite,
        ['Cinta, bici y remo', 'Clases de spinning', 'Quema de calorías', 'Mejora de resistencia']),
    _RoutineInfo('CIRCUITO', 'Combinación perfecta de todo', '45 min', 'Intermedio', Icons.timer,
        ['Estaciones rotativas', 'Cardio + Fuerza', 'Trabajo en grupo', 'Resultados rápidos']),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('RUTINAS', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: HomeScreen.greenColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('ENTRENA CON PROPÓSITO', style: TextStyle(color: HomeScreen.greenColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5)),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  children: [
                    const TextSpan(text: 'NUESTRAS ', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'RUTINAS', style: TextStyle(color: HomeScreen.greenColor)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 28, height: 2, color: HomeScreen.greenColor),
                  const SizedBox(width: 8),
                  const Text('PROGRAMAS DISEÑADOS PARA RESULTADOS', style: TextStyle(color: HomeScreen.greenColor, fontSize: 11, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Container(width: 28, height: 2, color: HomeScreen.greenColor),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < _routines.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildRoutineCard(_routines[i])),
                      const SizedBox(width: 12),
                      if (i + 1 < _routines.length)
                        Expanded(child: _buildRoutineCard(_routines[i + 1]))
                      else
                        const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: HomeScreen.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  const Text(
                    '¿No sabes por dónde empezar? Nuestros coaches diseñarán el plan perfecto para ti',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => showLoginDialog(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: HomeScreen.greenColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: const Text('COMIENZA HOY', style: TextStyle(color: HomeScreen.greenColor, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutineCard(_RoutineInfo r) {
    final card = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(border: Border.all(color: const Color(0xFF90EE00)), borderRadius: BorderRadius.circular(8), color: Colors.transparent),
            child: Icon(r.icon, color: const Color(0xFF90EE00), size: 20),
          ),
          const SizedBox(height: 10),
          Text(r.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(r.subtitle, style: const TextStyle(color: HomeScreen.greenColor, fontSize: 11.5)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DURACIÓN', style: TextStyle(color: Color(0xFF90EE00), fontSize: 10, fontWeight: FontWeight.bold)),
                    Text(r.duration, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('NIVEL', style: TextStyle(color: Color(0xFF90EE00), fontSize: 10, fontWeight: FontWeight.bold)),
                    Text(r.level, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.white12),
          const SizedBox(height: 6),
          ...r.bullets.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Transform.rotate(
                        angle: 0.785398,
                        child: Container(width: 6, height: 6, color: const Color(0xFF90EE00)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(b, style: const TextStyle(color: Colors.white70, fontSize: 11.5))),
                  ],
                ),
              )),
        ],
      ),
    );

    return _HoverCard(child: card);
  }
}

// Small reusable hover card for routines and other lists
class _HoverCard extends StatefulWidget {
  final Widget child;
  const _HoverCard({required this.child});

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hover = false;

  void _onEnter(PointerEvent _) => setState(() => _hover = true);
  void _onExit(PointerEvent _) => setState(() => _hover = false);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
          boxShadow: _hover ? [BoxShadow(color: Color(0xFF90EE00).withAlpha(20), blurRadius: 12, offset: const Offset(0, 6))] : null,
        ),
        child: widget.child,
      ),
    );
  }
}

// ==========================================
// PANTALLA 2: MENÚ FIT (NUTRITION)
// ==========================================
class FitMenuScreen extends StatelessWidget {
  const FitMenuScreen({super.key});

  static const greenColor = Color(0xFF90EE00);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.fitness_center, color: greenColor, size: 20),
            SizedBox(width: 8),
            Text('MENÚ FIT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white), onPressed: () => showCartPanel(context)),
          IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('MENÚ SALUDABLE', style: TextStyle(color: greenColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 2),
            Row(
              children: const [
                Text('NUTRICIÓN ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                Text('FITNESS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: greenColor)),
              ],
            ),
            const SizedBox(height: 20),

            _buildSectionHeader('Shakes de Proteína'),
            _buildMenuItem(
              context,
              title: 'CLÁSICO',
              subtitle: 'Elige tu sabor ideal',
              description: 'Batido en agua con 18 gr de proteína, vitaminas y minerales. Bajo en calorías y diseñado para complementar tu dieta diaria sin sacrificar sabor.',
              details: 'Caffe Latte - Chocoavellana - Cookies and Cream',
              price: '\$7.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'ESPECIAL',
              subtitle: 'Elige tu sabor ideal',
              description: 'Batido en agua con 27 gr de proteína. Incluye dos toppings, variedad de sabores y crema opcional para una experiencia más indulgente.',
              details: 'Nevado de Café - Explosión de Chocolate',
              price: '\$9.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1577805947697-89e18249d767?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 16),
            _buildSectionHeader('Bebidas Frías'),
            _buildMenuItem(
              context,
              title: 'ICE DRINK',
              subtitle: 'Frutos Rojos',
              description: 'Bebida sin azúcar, baja en calorías con una base de colágeno hidrolizado, ideal para recuperación y salud de la piel.',
              price: '\$9.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'GOLDEN CÚRCUMA',
              description: 'Bebida antiinflamatoria y refrescante a base de cúrcuma, con toques tropicales de piña y jengibre para mejorar la digestión.',
              price: '\$9.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1621263764928-df1444c5e859?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 16),
            _buildSectionHeader('Tu Mejor Elección'),
            _buildMenuItem(
              context,
              title: 'WAFFLES DE PROTEÍNA',
              description: 'Nuestra receta de waffle está elaborada con harina de avena y proteína vegetal, baja en azúcares y rica en fibra. Perfecto como snack post-entrenamiento o merienda saludable.',
              details: 'Chocolate - Vainilla - Banana',
              price: '\$8.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1562376552-0d160a2f238d?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'BROWNIE FIT',
              description: 'Delicioso brownie de chocolate bajo en azúcar y alto en proteína. Un postre nutritivo y satisfactorio que acompaña tus objetivos de entrenamiento.',
              price: '\$7.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'PAN PROTEICO',
              description: 'Pan artesanal con chips de chocolate, alto en proteína y bajo en carbohidratos. Ideal para acompañar tu desayuno o merienda con un aporte extra de proteínas.',
              price: '\$7.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 16),
            _buildSectionHeader('Bowl Proteico'),
            _buildMenuItem(
              context,
              title: 'BOWL PROTEICO',
              description: 'Rico batido a base de fresas, arándanos, banano, coco y granola.',
              price: '\$10.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1590301157890-4810ed352733?auto=format&fit=crop&q=80',
            ),
            const SizedBox(height: 12),

            // Bebidas Calientes
            _buildSectionHeader('Bebidas Calientes'),
            _buildMenuItem(
              context,
              title: 'TÉ',
              subtitle: 'Variedades',
              description: 'Bebida a base de té negro, té verde y hierbas naturales. Antioxidante y digestiva.',
              details: 'Digestivo Te - Energy Te - Menta Relax',
              price: '\$7.500 COP',
              // Cambié la imagen por una alternativa fiable
              imageUrl: 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'LATTE',
              subtitle: 'Calientes',
              description: 'Bebida nutricional caliente sin lactosa, a base de proteína vegetal.',
              details: 'Chai Latte - Cacao Latte - Cafe Latte',
              price: '\$7.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 12),

            // Combos
            _buildSectionHeader('Combos'),
            _buildMenuItem(
              context,
              title: 'SHAKE O ICE DRINK + WAFFLE',
              description: 'Combina tu bebida favorita con un delicioso waffle',
              price: '\$17.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'BEBIDA CALIENTE + WAFFLE',
              description: 'El combo perfecto para empezar el día',
              price: '\$17.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1562376552-0d160a2f238d?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 12),

            // Planes
            _buildSectionHeader('Planes: Tu Mejor Versión'),
            _buildMenuItem(
              context,
              title: 'PERDIDA DE PESO',
              subtitle: 'Básico',
              description: 'Batido de 18 gr de proteína + bebida antioxidante con Aloe Vera',
              price: '\$9.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'PERDIDA DE PESO',
              subtitle: 'Avanzado',
              description: 'Batido de 18 gr de proteína + bebida detox',
              price: '\$10.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1577805947697-89e18249d767?auto=format&fit=crop&q=80',
            ),
            _buildMenuItem(
              context,
              title: 'AUMENTO DE MASA MUSCULAR',
              subtitle: 'Básico',
              description: 'Batido de 18 gr de proteína especialmente formulado para ganancia muscular',
              price: '\$7.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&q=80',
            ),

            _buildMenuItem(
              context,
              title: 'AUMENTO DE MASA MUSCULAR',
              subtitle: 'Avanzado',
              description: 'Batido de 27 gr de proteína para ganancia muscular acelerada con creatina opcional',
              price: '\$8.500 COP',
              imageUrl: 'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&q=80',
            ),

            _buildMenuItem(
              context,
              title: 'RECUPERADOR MUSCULAR',
              description: 'Ayuda a la recuperación post-entrenamiento',
              price: '\$10.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&q=80',
            ),

            _buildMenuItem(
              context,
              title: 'BOTELLA DETOX',
              description: 'Limpia tu organismo naturalmente',
              price: '\$9.000 COP',
              imageUrl: 'https://images.unsplash.com/photo-1562376552-0d160a2f238d?auto=format&fit=crop&q=80',
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  static Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: greenColor,
          fontStyle: FontStyle.italic,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  static Widget _buildMenuItem(BuildContext context, {
    required String title,
    String? subtitle,
    required String description,
    String? details,
    required String price,
    required String imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(128), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              width: 86,
              height: 86,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(width: 86, height: 86, color: Colors.white10, child: const Icon(Icons.broken_image, color: Colors.white24, size: 28)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
                const SizedBox(height: 6),
                Text(description, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                if (details != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    details.split(RegExp(r'\s*-\s*')).map((s) => s.trim()).where((s) => s.isNotEmpty).join(' · '),
                    style: const TextStyle(color: Color(0xFF8FB6D8), fontSize: 11.5),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                      child: Text(price, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    Builder(builder: (ctx) {
                      return ElevatedButton.icon(
                        onPressed: () {
                          final parsed = int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                          final id = '${title.replaceAll(' ', '_')}_$parsed';
                          cart.add(CartItem(id: id, title: title, subtitle: subtitle ?? '', price: parsed, imageUrl: imageUrl));
                          ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Añadido: $title')));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FitMenuScreen.greenColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.shopping_cart, size: 16, color: Colors.black),
                        label: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black)),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuickCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final bool isSelected;

  const QuickCard({super.key, required this.icon, required this.title, this.isSelected = false});

  @override
  State<QuickCard> createState() => _QuickCardState();
}

class _QuickCardState extends State<QuickCard> {
  bool _hover = false;

  void _onEnter(PointerEvent _) => setState(() => _hover = true);
  void _onExit(PointerEvent _) => setState(() => _hover = false);

  @override
  Widget build(BuildContext context) {
    final selected = widget.isSelected;
    final bg = HomeScreen.cardBg;
    final green = HomeScreen.greenColor;

    return Expanded(
      child: MouseRegion(
        onEnter: _onEnter,
        onExit: _onExit,
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            final t = widget.title.toLowerCase();
            if (t.contains('rutina') || t.contains('rutinas')) {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoutinesScreen()));
            } else if (t.contains('men') || t.contains('nutric')) {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FitMenuScreen()));
            } else if (t.contains('plan') || t.contains('planes')) {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PlansScreen()));
            } else if (t.contains('mi') || t.contains('perfil') || t.contains('cuenta')) {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            transform: _hover ? Matrix4.diagonal3Values(1.01, 1.01, 1.0) : null,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? null : bg,
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [green.withAlpha(60), bg],
                    )
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: selected ? Border.all(color: green) : null,
            ),
            child: Column(
              children: [
                Icon(widget.icon, color: selected ? green : Colors.white70, size: 20),
                const SizedBox(height: 6),
                Text(widget.title, style: TextStyle(fontSize: 11, color: selected ? Colors.white : Colors.grey, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PANTALLA: PLANES
// Contenido replicando las capturas (Básico, Premium, Elite, Anual Elite)
// ==========================================
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  Widget _planCard(BuildContext context, String title, String price, List<String> bullets, {bool highlighted = false, String? subtitle}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HomeScreen.cardBg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(153), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 6),
                Row(children: [Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: HomeScreen.greenColor)), const SizedBox(width: 6), Text(subtitle ?? '/mes', style: const TextStyle(color: Colors.grey))]),
              ]),
              ElevatedButton(
                onPressed: () => showLoginDialog(context),
                style: ElevatedButton.styleFrom(backgroundColor: HomeScreen.greenColor, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text('ELEGIR'),
              ),
            ],
          ),
          const SizedBox(height: 12),
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    ...bullets.map((b) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: HomeScreen.greenColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.check,
              size: 14,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              b,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    )),
    if (highlighted) const SizedBox(height: 6),
  ],
),
        ],
      ),
    );
  } 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('PLANES', style: TextStyle(fontWeight: FontWeight.bold)), actions: [IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PLANES Y PRECIOS', style: TextStyle(color: HomeScreen.greenColor, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ELIGE TU PLAN', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 12),
          _planCard(context, 'BÁSICO', '\$60.000', ['Acceso al gimnasio 24/7', 'Área de pesas y cardio', 'Vestuarios y duchas', 'Wi-Fi gratuito', 'App móvil de seguimiento']),
          _planCard(context, 'PREMIUM', '\$80.000', ['Todo lo del plan Básico', 'Clases grupales ilimitadas', '1 sesión de entrenamiento personal/mes', 'Descuentos en nutrición', 'Invitaciones para amigos']),
          _planCard(context, 'ELITE', '\$100.000', ['Todo lo del plan Premium', '4 sesiones de entrenamiento personal/mes', 'Plan nutricional personalizado', 'Masajes deportivos mensuales', 'Parking privado', 'Toallas y amenities premium']),
          _planCard(context, 'ANUAL ELITE', '\$900.000', ['Todo lo del plan Elite', 'Ahorra \$300.000 al año', '12 meses por el precio de 9', 'Sesiones de entrenamiento ilimitadas', '2 meses de plan nutricional GRATIS', 'Evaluaciones físicas trimestrales'], subtitle: '/año'),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}