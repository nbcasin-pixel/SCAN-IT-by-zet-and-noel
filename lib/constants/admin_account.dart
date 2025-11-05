/// Admin account credentials for testing purposes
class AdminAccount {
  static const String email = 'admin@test.com';
  static const String password = 'admin123';
  
  /// Check if provided credentials match admin account
  static bool isValid(String email, String password) {
    return email.toLowerCase().trim() == AdminAccount.email && 
           password == AdminAccount.password;
  }
}

