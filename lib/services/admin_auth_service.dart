import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AdminAuthService {
  final String supabaseUrl = dotenv.env['SUPABASE_URL']!;
  final String serviceRoleKey = dotenv.env['SUPABASE_SERVICE_ROLE_KEY']!;

  Future<Map<String, dynamic>> updatePasswordByEmail({
    required String email,
    required String newPassword,
  }) async {
    try {
      print('🔐 === ACTUALIZANDO CONTRASEÑA ===');
      print('📧 Email: $email');

      final url = Uri.parse('$supabaseUrl/functions/v1/reset-password');
      
      print('📡 Llamando a Edge Function: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $serviceRoleKey',
        },
        body: json.encode({
          'email': email,
          'password': newPassword,
        }),
      );

      print('📡 Status code: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Contraseña actualizada',
        };
      } else {
        final data = json.decode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Error al actualizar',
        };
      }
    } catch (e) {
      print('❌ Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}