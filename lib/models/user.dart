class User {
  final String id;
  final String email;
  final String name;
  String? profileImage;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.profileImage,
  });
}