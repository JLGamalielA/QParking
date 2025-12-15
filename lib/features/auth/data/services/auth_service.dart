/**
 * Company: CETAM
 * Project: QParking
 * File: auth_service.dart
 * Created on: 14/12/2025
 * Created by: Fix Bot
 * Description: Service layer to handle user authentication (login/registration) with the backend API.
 * Prepared for Laragon/API connection.
 */

class AuthService {
  // CONFIGURATION FOR LARAGON / LOCALHOST
  // static const String _baseUrl = 'http://10.0.2.2/qparking/api';

  /// Simulates a user login API call.
  /// Throws an exception if credentials fail or if the network request fails.
  Future<Map<String, dynamic>> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // --- MOCK LOGIC (Replace with real HTTP request to Laragon API) ---
    // Use 'user@cetam.mx' and 'password123' for successful login.
    if (email == 'user@cetam.mx' && password == '12345') {
      return {
        'token': 'mock-jwt-token',
        'user_id': '12345',
        'is_first_login': true, // Simulates first login -> Mandates subscription setup
      };
    } else if (email == 'known@user.com' && password == '12345') {
      return {
        'token': 'mock-jwt-token',
        'user_id': '67890',
        'is_first_login': false, // Simulates returning user -> Goes directly to Home
      };
    } else if (email == 'error@cetam.mx') {
      // Simulate API/Network Error
      throw Exception('Network connection failed.');
    } else {
      // Simulate Invalid Credentials response
      throw Exception('Credenciales inválidas. Verifica tu correo y contraseña.');
    }
  }

  /// Basic email validation utility.
  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}