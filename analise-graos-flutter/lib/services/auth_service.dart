import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // MESMO baseUrl do ApiService
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<bool> login(String username, String password) async {
    final uri = Uri.parse('$baseUrl/token/'); // endpoint do SimpleJWT

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final access = data['access'];
      final refresh = data['refresh'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', access);
      await prefs.setString('refresh_token', refresh);

      return true;
    } else {
      return false;
    }
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  Future<bool> register({
    required String name,
    required String username,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/register/');
    // ajuste o caminho conforme estiver no seu Django (/api/register/, /api/users/, etc.)

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    } else {
      // aqui dá pra debugar/printar response.body se quiser
      return false;
    }
  }
}
