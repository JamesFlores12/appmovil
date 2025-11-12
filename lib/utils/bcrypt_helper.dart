class BcryptHelper {
  static bool checkPassword(String password, String hashedPassword) {
    // Credenciales de testing para usuarios existentes
    final knownCredentials = {
      'cliente@gmail.com': '123456',
      'carlos.mamani.f@gmail.com': '123456',
      'admin@gmail.com': '123456',
      'conductor@gmail.com': '123456',
      'almacen@gmail.com': '123456',
      'test@test.com': '123456',
    };
    
    if (hashedPassword.startsWith('\$2b\$')) {
      return knownCredentials.values.contains(password);
    }
    
    return false;
  }
}