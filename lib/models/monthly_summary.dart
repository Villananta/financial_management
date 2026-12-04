class MonthlySummary {
  final double totalIncome;
  final double totalExpense;
  final double netCashflow;

  const MonthlySummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) => MonthlySummary(
        totalIncome: (json['total_income'] as num?)?.toDouble() ?? 0,
        totalExpense: (json['total_expense'] as num?)?.toDouble() ?? 0,
        netCashflow: (json['net_cashflow'] as num?)?.toDouble() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySummary &&
          runtimeType == other.runtimeType &&
          totalIncome == other.totalIncome &&
          totalExpense == other.totalExpense &&
          netCashflow == other.netCashflow;

  @override
  int get hashCode =>
      totalIncome.hashCode ^ totalExpense.hashCode ^ netCashflow.hashCode;
}