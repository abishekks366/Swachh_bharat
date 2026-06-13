// Represents a logged-in user of the Swachh Bharat app.
// Currently authentication is handled entirely by Firebase Auth,
// so this model is a placeholder for future role-based profile data
// (e.g. storing the user's assigned zone or collector ID in Firestore).
//
// Usage example when extended:
//   final user = UserModel.fromFirebase(FirebaseAuth.instance.currentUser!);
class UserModel {
  final String uid;       // Firebase Auth UID — unique per user
  final String email;     // Login email address
  final String role;      // 'Admin' or 'Collector'
  final String? zone;     // Campus zone assigned to a collector (nullable for Admin)

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.zone,
  });

  // Construct from a Firestore user document map
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid:   json['uid']   ?? '',
      email: json['email'] ?? '',
      role:  json['role']  ?? 'Collector',
      zone:  json['zone'],
    );
  }

  // Convert to a map for writing back to Firestore
  Map<String, dynamic> toJson() => {
    'uid':   uid,
    'email': email,
    'role':  role,
    'zone':  zone,
  };
}
