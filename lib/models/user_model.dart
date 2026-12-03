class UserModel {
  final String uid, name, email;
  const UserModel({required this.uid, required this.name, required this.email});
  Map<String, dynamic> toMap() => {'uid': uid, 'name': name, 'email': email};
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(uid: map['uid'] as String? ?? '', name: map['name'] as String? ?? '', email: map['email'] as String? ?? '');
}
