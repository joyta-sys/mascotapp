import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Registrar un nuevo usuario
  Future<Map<String, dynamic>> registerUser({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
    required String rol,
    required String ciudad,
    required String departamento,
  }) async {
    try {
      // 1. Registrar en Supabase Auth
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'nombre': nombre,
          'telefono': telefono,
          'rol': rol,
          'ciudad': ciudad,
          'departamento': departamento,
        },
      );

      if (response.user == null) {
        throw Exception('Error al crear el usuario');
      }

      // 2. El usuario se crea automáticamente en la tabla `usuarios`
      // gracias a la función de Supabase (trigger)
      return {
        'success': true,
        'user': response.user,
        'message': 'Usuario registrado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Iniciar sesión
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Credenciales incorrectas');
      }

      return {
        'success': true,
        'user': response.user,
        'message': 'Inicio de sesión exitoso',
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // Cerrar sesión
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // Obtener el usuario actual
  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  // Verificar si el usuario está autenticado
  bool isAuthenticated() {
    return _supabase.auth.currentUser != null;
  }
}