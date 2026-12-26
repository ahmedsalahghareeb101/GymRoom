
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? profileImage;
  final String bio;
  final DateTime createdAt;
  final DateTime? lastActive;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImage,
    this.bio = '',
    required this.createdAt,
    this.lastActive,
  });

  // Convert UserModel to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'bio': bio,
      'createdAt': createdAt,
      'lastActive': lastActive,
    };
  }

  // Create UserModel from Firestore data
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
      bio: map['bio'] ?? '',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
      lastActive: map['lastActive']?.toDate(),
    );
  }
}
