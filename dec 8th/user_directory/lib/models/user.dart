class User {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String image;
  final int age;
  final String phone;
  final String username;
  final String company;
  final String jobTitle;
  final String address;
  final String city;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    required this.age,
    required this.phone,
    required this.username,
    required this.company,
    required this.jobTitle,
    required this.address,
    required this.city,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>? ?? {};
    final address = json['address'] as Map<String, dynamic>? ?? {};

    return User(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      image: json['image'] ?? '',
      age: json['age'] ?? 0,
      phone: json['phone'] ?? '',
      username: json['username'] ?? '',
      company: company['name'] ?? '',
      jobTitle: company['title'] ?? '',
      address: address['address'] ?? '',
      city: address['city'] ?? '',
    );
  }
}
