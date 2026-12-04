class WalletBalance {
  final String id;
  final String userId;
  final String name;
  final String type;
  final double initialBalance;
  final double currentBalance;

  const WalletBalance({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.currentBalance,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) => WalletBalance(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        initialBalance: (json['initial_balance'] as num).toDouble(),
        currentBalance: (json['current_balance'] as num).toDouble(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletBalance && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}