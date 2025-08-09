class Transaction {
  final String id;
  final String merchant;
  final double amount;
  final DateTime date;
  final String status;
  final String description;

  Transaction({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.date,
    required this.status,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'merchant': merchant,
    'amount': amount,
    'date': date.millisecondsSinceEpoch,
    'status': status,
    'description': description,
  };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'],
    merchant: json['merchant'],
    amount: json['amount'],
    date: DateTime.fromMillisecondsSinceEpoch(json['date']),
    status: json['status'],
    description: json['description'],
  );

  static List<Transaction> getSampleTransactions() => [
    Transaction(
      id: 'tx_001',
      merchant: 'Campus Café',
      amount: 2500.00,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      status: 'Completed',
      description: 'Coffee & Pastry',
    ),
    Transaction(
      id: 'tx_002',
      merchant: 'University Bookstore',
      amount: 18500.00,
      date: DateTime.now().subtract(const Duration(days: 1)),
      status: 'Completed',
      description: 'Textbook - Mathematics',
    ),
    Transaction(
      id: 'tx_003',
      merchant: 'Campus Laundry',
      amount: 1500.00,
      date: DateTime.now().subtract(const Duration(days: 2)),
      status: 'Completed',
      description: 'Wash & Dry Cycle',
    ),
    Transaction(
      id: 'tx_004',
      merchant: 'Student Dining Hall',
      amount: 3200.00,
      date: DateTime.now().subtract(const Duration(days: 3)),
      status: 'Completed',
      description: 'Lunch Combo',
    ),
    Transaction(
      id: 'tx_005',
      merchant: 'Library Print Center',
      amount: 800.00,
      date: DateTime.now().subtract(const Duration(days: 5)),
      status: 'Completed',
      description: 'Document Printing',
    ),
  ];
}