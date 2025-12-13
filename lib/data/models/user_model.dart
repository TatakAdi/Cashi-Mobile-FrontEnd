class UserModel {
  final String email;
  final String? name;
  final int? balance;

  UserModel({required this.email, this.name, this.balance});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'],
      name: json['fullname'],
      balance: json['balance'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'email': email, 'fullname': name, 'balance': balance};
  }
}
