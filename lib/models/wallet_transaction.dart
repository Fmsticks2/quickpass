enum WalletTransactionType { topUp, payment, refund, withdrawal }

class WalletTransaction {
  final String id;
  final double amount;
  final DateTime date;
  final WalletTransactionType type;
  final String description;
  final String? reference;

  WalletTransaction({
    required this.id,
    required this.amount,
    required this.date,
    required this.type,
    required this.description,
    this.reference,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.millisecondsSinceEpoch,
    'type': type.toString(),
    'description': description,
    'reference': reference,
  };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
    id: json['id'],
    amount: json['amount'],
    date: DateTime.fromMillisecondsSinceEpoch(json['date']),
    type: WalletTransactionType.values.firstWhere(
      (e) => e.toString() == json['type'],
      orElse: () => WalletTransactionType.topUp,
    ),
    description: json['description'],
    reference: json['reference'],
  );
}