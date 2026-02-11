import '../database.dart';

class LoginHandler {
  Future<bool> validateLogin(String username, String password) async {
    try {
      print('Login attempt - Username: $username, Password: $password');

      final isValid =
          await DatabaseHelper().validateAdminLogin(username, password);

      if (isValid) {
        print('Login successful for user: $username');
      } else {
        print('Login failed for user: $username');
      }

      return isValid;
    } catch (e) {
      print('Error during login: $e');
      return false;
    }
  }
}
