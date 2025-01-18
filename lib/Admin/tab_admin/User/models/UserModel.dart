class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final bool isVerified;
  final String role;
  final int createdAt;

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.isVerified,
    required this.role,
    required this.createdAt,
  });

factory UserModel.fromMap(Map<String, dynamic> data) {
  return UserModel(
    uid: data['uid'] ?? 'No UID',
    displayName: data['displayName'] ?? 'No Name',
    email: data['email'] ?? 'No Email',
    photoUrl: data['photoUrl'] ?? 'https://via.placeholder.com/150',
    isVerified: data['isVerified'] ?? false,
    role: data['role'] ?? 'user',
    createdAt: data['createdAt'] ?? 0,
  );
}

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'isVerified': isVerified,
      'role': role,
      'createdAt': createdAt,
    };
  }
}