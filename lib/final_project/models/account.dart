class Account {
  final int id;
  final String name, email;
  const Account(this.id, this.name, this.email);
  factory Account.fromJson(Map<String, dynamic> json) {
    final fullName = "${json['firstName'] ?? ''} ${json['lastName'] ?? ''}"
        .trim();
    return Account(
      json['id'] as int,
      fullName.isEmpty ? json['username'] as String : fullName,
      json['email'] ?? '',
    );
  }
}
