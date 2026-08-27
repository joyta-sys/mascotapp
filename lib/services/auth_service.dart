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

      final bool requiresConfirmation = response.user?.confirmedAt == null;

      return {
        'success': true,
        'user': response.user,
        'requiresConfirmation': requiresConfirmation,
        'message': requiresConfirmation
            ? 'Registro exitoso. Revisa tu correo para confirmar tu cuenta.'
            : 'Usuario registrado exitosamente.',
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

  // ✅ Actualizar contraseña usando token de recuperación
  Future<Map<String, dynamic>> updatePasswordWithToken({
    required String accessToken,
    required String newPassword,
  }) async {
    try {
      // Establecer la sesión con el token de acceso
      await _supabase.auth.setSession(accessToken);
      
      // Actualizar la contraseña
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      return {
        'success': true,
        'message': 'Contraseña actualizada exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar la contraseña: $e',
      };
    }
  }
}