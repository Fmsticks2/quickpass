class BankAccount {
  final String id;
  final String accountNumber;
  final String accountName;
  final String bankName;
  final String bankCode;
  final bool isVerified;
  final DateTime createdAt;

  BankAccount({
    required this.id,
    required this.accountNumber,
    required this.accountName,
    required this.bankName,
    required this.bankCode,
    this.isVerified = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'accountNumber': accountNumber,
    'accountName': accountName,
    'bankName': bankName,
    'bankCode': bankCode,
    'isVerified': isVerified,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
    id: json['id'],
    accountNumber: json['accountNumber'],
    accountName: json['accountName'],
    bankName: json['bankName'],
    bankCode: json['bankCode'],
    isVerified: json['isVerified'] ?? false,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
  );

  BankAccount copyWith({
    String? id,
    String? accountNumber,
    String? accountName,
    String? bankName,
    String? bankCode,
    bool? isVerified,
    DateTime? createdAt,
  }) => BankAccount(
    id: id ?? this.id,
    accountNumber: accountNumber ?? this.accountNumber,
    accountName: accountName ?? this.accountName,
    bankName: bankName ?? this.bankName,
    bankCode: bankCode ?? this.bankCode,
    isVerified: isVerified ?? this.isVerified,
    createdAt: createdAt ?? this.createdAt,
  );
}