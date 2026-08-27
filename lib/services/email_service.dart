import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static const String _email = 'mascotappadministrador@gmail.com';
  static const String _password = 'pwnayjgfaogukwny';

  Future<bool> sendResetCode({
    required String toEmail,
    required String code,
    required String userName,
  }) async {
    try {
      print('📧 === INICIANDO ENVÍO DE CORREO ===');
      print('📧 Para: $toEmail');
      print('📧 Código: $code');
      print('📧 Usuario: $userName');
      print('📧 Desde: $_email');

      // Configurar SMTP
      final smtpServer = SmtpServer(
        'smtp.gmail.com',
        port: 587,
        ssl: false,
        username: _email,
        password: _password,
        allowInsecure: true,
      );

      print('📧 Servidor SMTP configurado');

      final message = Message()
        ..from = Address(_email, 'MascotApp')
        ..recipients.add(toEmail)
        ..subject = '🔐 Código de recuperación - MascotApp'
        ..html = '''
          <h2>🐾 Hola $userName,</h2>
          <p>Tu código de verificación es:</p>
          <h1 style="font-size: 48px; color: #2E7D32;">$code</h1>
          <p>Expira en 15 minutos.</p>
          <p>El equipo de MascotApp 🐾</p>
        ''';

      print('📧 Mensaje creado, enviando...');

      final sendReport = await send(message, smtpServer);
      print('✅ Correo enviado exitosamente');
      print('📧 Reporte: $sendReport');
      return true;
    } catch (e) {
      print('❌ ERROR DETALLADO: $e');
      print('❌ Tipo de error: ${e.runtimeType}');
      return false;
    }
  }
}