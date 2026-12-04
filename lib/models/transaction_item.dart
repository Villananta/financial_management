class TransactionItem {
  final String id;
  final String userId;
  final String walletId;
  final String? targetWalletId;
  final String? categoryId;
  final String type;
  final double amount;
  final String? note;
  final DateTime transactionDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionItem({
    required this.id,
    required this.userId,
    required this.walletId,
    this.targetWalletId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.note,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) => TransactionItem(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        walletId: json['wallet_id'] as String,
        targetWalletId: json['target_wallet_id'] as String?,
        categoryId: json['category_id'] as String?,
        type: json['type'] as String,
        amount: (json['amount'] as num).toDouble(),
        note: json['note'] as String?,
        transactionDate: DateTime.parse(json['transaction_date'] as String),
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'wallet_id': walletId,
        'target_wallet_id': targetWalletId,
        'category_id': categoryId,
        'type': type,
        'amount': amount,
        'note': (note != null && note!.trim().isNotEmpty) ? note!.trim() : null,
        'transaction_date':
            '${transactionDate.year.toString().padLeft(4, '0')}-${transactionDate.month.toString().padLeft(2, '0')}-${transactionDate.day.toString().padLeft(2, '0')}',
      };

  TransactionItem copyWith({
    String? id,
    String? userId,
    String? walletId,
    String? targetWalletId,
    bool clearTargetWalletId = false,
    String? categoryId,
    bool clearCategoryId = false,
    String? type,
    double? amount,
    String? note,
    bool clearNote = false,
    DateTime? transactionDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      TransactionItem(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        walletId: walletId ?? this.walletId,
        targetWalletId:
            clearTargetWalletId ? null : (targetWalletId ?? this.targetWalletId),
        categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
        type: type ?? this.type,
        amount: amount ?? this.amount,
        note: clearNote ? null : (note ?? this.note),
        transactionDate: transactionDate ?? this.transactionDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
  bool get isTransfer => type == 'transfer';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}