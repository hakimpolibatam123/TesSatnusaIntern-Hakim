
class User {
  final int id;
  final String name;
  final String email;
  final String username;
  final String companyName;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.companyName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],             
      email: json['email'],              
      username: json['username'],     
      companyName: json['company']['name'], 
    );
  }

  bool get isOnline => id % 3 != 0;
}