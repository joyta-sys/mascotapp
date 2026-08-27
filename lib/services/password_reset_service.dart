import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'email_service.dart';

class PasswordResetService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String _generateCode() {
    final random = Random();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }

  // ✅ Método de prueba para verificar la conexión
  Future<void> testConnection() async {
    try {
      print('🔍 === PRUEBA DE CONEXIÓN ===');
      
      final response = await _supabase
          .from('usuarios')
          .select('id, email, nombre')
          .limit(5);
      
      print('📡 Usuarios encontrados: ${response.length}');
      for (var user in response) {
        print('📧 ${user['email']}');
      }
    } catch (e) {
      print('❌ Error en prueba: $e');
    }
  }

  // ✅ Verificar si el correo existe en la tabla `usuarios`
  Future<bool> _emailExists(String email) async {
    try {
      print('🔍 Verificando email en la base de datos: "$email"');
      
      // ✅ Consulta directa sin .maybeSingle() para ver el error
      final response = await _supabase
          .from('usuarios')
          .select('id, email')
          .eq('email', email);
      
      print('📡 Respuesta de Supabase (${response.length} resultados): $response');

      if (response.isNotEmpty) {
        print('✅ Email encontrado: ${response[0]['email']}');
        return true;
      } else {
        print('❌ Email NO encontrado');
        return false;
      }
    } catch (e) {
      print('❌ Error verificando email: $e');
      return false;
    }
  }

  // ✅ Obtener el nombre del usuario por email
  Future<String?> _getUserName(String email) async {
    try {
      final response = await _supabase
          .from('usuarios')
          .select('nombre')
          .eq('email', email)
          .maybeSingle();

      if (response != null) {
        return response['nombre'] ?? 'Usuario';
      }
      return null;
    } catch (e) {
      print('❌ Error obteniendo nombre: $e');
      return null;
    }
  }

  Future<bool> saveResetCode({
    required String email,
    required String code,
  }) async {
    try {
      await _supabase.from('password_reset_codes').insert({
        'email': email,
        'code': code,
        'expires_at': DateTime.now().add(const Duration(minutes: 15)).toIso8601String(),
      });
      print('✅ Código guardado en Supabase');
      return true;
    } catch (e) {
      print('❌ Error guardando código: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> verifyCode({
    required String email,
    required String code,
  }) async {
    try {
      print('🔍 Verificando código para: $email');
      
      final response = await _supabase
          .from('password_reset_codes')
          .select('*')
          .eq('email', email)
          .eq('code', code)
          .eq('used', false)
          .gt('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        print('❌ Código inválido o expirado');
        return {'valid': false, 'message': 'Código inválido o expirado'};
      }

      print('✅ Código verificado correctamente');
      
      await _supabase
          .from('password_reset_codes')
          .update({'used': true})
          .eq('id', response['id']);

      return {'valid': true, 'message': 'Código verificado'};
    } catch (e) {
      print('❌ Error al verificar código: $e');
      return {'valid': false, 'message': 'Error al verificar código'};
    }
  }

  // ✅ Solicitar recuperación
  Future<Map<String, dynamic>> requestReset({
    required String email,
  }) async {
    try {
      print('🔐 === SOLICITUD DE RECUPERACIÓN ===');
      print('📧 Email: "$email"');
      print('📧 Longitud: ${email.length}');

      // ✅ Verificar si el correo existe
      final emailExists = await _emailExists(email);
      print('📧 Email existe: $emailExists');

      if (!emailExists) {
        print('❌ Email no registrado: $email');
        return {
          'success': false,
          'message': 'Este correo no está registrado en MascotApp',
        };
      }

      // ✅ Obtener el nombre del usuario
      final userName = await _getUserName(email);
      print('👤 Usuario: $userName');

      // ✅ Generar y guardar código
      final code = _generateCode();
      print('🔐 Código generado: $code');

      final saved = await saveResetCode(email: email, code: code);
      if (!saved) {
        return {'success': false, 'message': 'Error al guardar el código'};
      }

      // ✅ Enviar correo
      print('📧 Enviando correo a: $email');
      final emailSent = await EmailService().sendResetCode(
        toEmail: email,
        code: code,
        userName: userName ?? 'Usuario',
      );
      print('📧 Correo enviado: $emailSent');

      if (!emailSent) {
        return {
          'success': false,
          'message': 'Error al enviar el correo. Intenta de nuevo.',
        };
      }

      return {
        'success': true,
        'message': 'Código enviado a tu correo',
        'code': code,
      };
    } catch (e) {
      print('❌ Error en requestReset: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}