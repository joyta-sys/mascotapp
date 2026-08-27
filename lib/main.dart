import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/reset_password_screen.dart'; // ✅ Agregar import
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'screens/profile_screen.dart';
import 'screens/chats/chat_list_screen.dart';
import 'screens/chats/chat_screen.dart';
import 'screens/chats/user_search_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('Error cargando .env: $e');
  }

  if (dotenv.env['SUPABASE_URL'] != null &&
      dotenv.env['SUPABASE_ANON_KEY'] != null) {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
  } else {
    print('⚠️ SUPABASE_URL o SUPABASE_ANON_KEY no configurados en .env');
  }

  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  void _setupAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.passwordRecovery) {
        print('🔐 Evento de recuperación de contraseña detectado');
        
        // Navegar a la pantalla de nueva contraseña
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState?.pushNamed('/reset-password');
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MascotApp',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/reset-password': (context) => ResetPasswordScreen(email: ''),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/chats': (context) => const ChatListScreen(),
        '/chat': (context) =>
            const ChatScreen(chatId: '', otherUserId: '', otherUserName: ''),
        '/user_search': (context) => const UserSearchScreen(),
      },
      builder: (context, child) {
        return child!;
      },
    );
  }
}