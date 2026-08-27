import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener el perfil del usuario actual
  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _supabase
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();
      return response;
    } catch (e) {
      print('Error al obtener perfil: $e');
      return null;
    }
  }

  // Obtener todos los perfiles (para buscar usuarios)
  Future<List<Map<String, dynamic>>> getProfiles() async {
    try {
      final response = await _supabase
          .from('profiles')
          .select('*')
          .order('username');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener perfiles: $e');
      return [];
    }
  }

  // Obtener o crear un chat entre dos usuarios
  Future<String> getOrCreateChat(String otherUserId) async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) throw Exception('Usuario no autenticado');

    // Verificar si ya existe un chat entre los dos usuarios
    final myChats = await _supabase
        .from('chat_participants')
        .select('chat_id')
        .eq('profile_id', currentUser.id);

    if (myChats.isEmpty) {
      return await _createNewChat(currentUser.id, otherUserId);
    }

    final chatIds = List<String>.from(myChats.map((e) => e['chat_id']));

    final existingChats = await _supabase
        .from('chat_participants')
        .select('chat_id')
        .eq('profile_id', otherUserId)
        .inFilter('chat_id', chatIds);

    if (existingChats.isNotEmpty) {
      return existingChats[0]['chat_id'] as String;
    }

    return await _createNewChat(currentUser.id, otherUserId);
  }

  // Método auxiliar para crear un nuevo chat
  Future<String> _createNewChat(String userId1, String userId2) async {
    final chatId = 'chat_${DateTime.now().millisecondsSinceEpoch}';

    await _supabase.from('chat_participants').insert([
      {'chat_id': chatId, 'profile_id': userId1},
      {'chat_id': chatId, 'profile_id': userId2},
    ]);

    return chatId;
  }

  // Obtener mensajes de un chat
  Stream<List<Map<String, dynamic>>> getMessages(String chatId) {
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at', ascending: true);
  }

  // Enviar un mensaje
  Future<void> sendMessage({
    required String chatId,
    required String content,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Usuario no autenticado');

    await _supabase.from('messages').insert({
      'chat_id': chatId,
      'sender_id': user.id,
      'content': content,
    });
  }

  // Obtener los chats del usuario actual
  Future<List<Map<String, dynamic>>> getUserChats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await _supabase
          .from('chat_participants')
          .select('chat_id')
          .eq('profile_id', user.id);

      final chatIds = response.map((e) => e['chat_id'] as String).toList();

      if (chatIds.isEmpty) return [];

      final chats = <Map<String, dynamic>>[];
      for (final chatId in chatIds) {
        // Obtener el otro participante
        final participants = await _supabase
            .from('chat_participants')
            .select('profile_id')
            .eq('chat_id', chatId)
            .neq('profile_id', user.id);

        if (participants.isEmpty) continue;

        final otherUserId = participants[0]['profile_id'] as String;

        // Obtener el perfil del otro usuario
        final otherProfile = await _supabase
            .from('profiles')
            .select('*')
            .eq('id', otherUserId)
            .maybeSingle();

        // Obtener el último mensaje
        final lastMessage = await _supabase
            .from('messages')
            .select('*')
            .eq('chat_id', chatId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();

        chats.add({
          'chat_id': chatId,
          'other_user': otherProfile,
          'last_message': lastMessage,
        });
      }

      chats.sort((a, b) {
        final dateA = a['last_message'] != null
            ? DateTime.parse(a['last_message']['created_at'])
            : DateTime(1970);
        final dateB = b['last_message'] != null
            ? DateTime.parse(b['last_message']['created_at'])
            : DateTime(1970);
        return dateB.compareTo(dateA);
      });

      return chats;
    } catch (e) {
      print('Error al obtener chats: $e');
      return [];
    }
  }
}