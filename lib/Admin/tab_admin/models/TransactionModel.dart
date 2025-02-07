class Transaction {
  final String id;
  final double amount;
  final String status;
  final DateTime date;
  final String user;
  final String type;

  Transaction({
    required this.id,
    required this.amount,
    required this.status,
    required this.date,
    required this.user,
    required this.type,
  });
}