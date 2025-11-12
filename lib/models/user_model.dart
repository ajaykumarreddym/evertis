// models/user_model.dart

class UserModel {
  final String username;
  final String email;
  final String location;
  final String mobileNumber;
  final bool isSuperAdmin;
  final String? profile_pic;

  UserModel({
    required this.username,
    required this.email,
    required this.location,
    required this.mobileNumber,
    this.isSuperAdmin = false,
    this.profile_pic,
  });

  // Method to convert UserModel to Map (useful for Firebase or other databases)
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'location': location,
      'mobileNumber': mobileNumber,
      'isSuperAdmin': isSuperAdmin,
      'profile_pic': profile_pic
    };
  }
}
