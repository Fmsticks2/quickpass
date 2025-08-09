enum UserType { student, merchant }

class User {
  final String id;
  final String name;
  final String email;
  final UserType userType;
  final double balance; // For students
  final String? businessName; // For merchants
  final String? businessAddress; // For merchants

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.userType,
    this.balance = 0.0,
    this.businessName,
    this.businessAddress,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'userType': userType.toString(),
    'balance': balance,
    'businessName': businessName,
    'businessAddress': businessAddress,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    userType: json['userType'] == 'UserType.student' ? UserType.student : UserType.merchant,
    balance: json['balance'] ?? 0.0,
    businessName: json['businessName'],
    businessAddress: json['businessAddress'],
  );

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserType? userType,
    double? balance,
    String? businessName,
    String? businessAddress,
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    userType: userType ?? this.userType,
    balance: balance ?? this.balance,
    businessName: businessName ?? this.businessName,
    businessAddress: businessAddress ?? this.businessAddress,
  );
}