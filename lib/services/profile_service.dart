import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener el perfil del usuario actual
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('usuarios')
          .select('*')
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error al obtener perfil: $e');
      return null;
    }
  }

  // Actualizar el perfil del usuario
  Future<bool> updateUserProfile({
    required String userId,
    required String nombre,
    required String telefono,
    required String ciudad,
    required String departamento,
    required String fotoPerfil,
  }) async {
    try {
      await _supabase
          .from('usuarios')
          .update({
            'nombre': nombre,
            'telefono': telefono,
            'ciudad': ciudad,
            'departamento': departamento,
            'foto_perfil': fotoPerfil,
          })
          .eq('id', userId);

      return true;
    } catch (e) {
      print('Error al actualizar perfil: $e');
      return false;
    }
  }
}