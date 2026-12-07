class InvestmentMonthSnapshot {
  final DateTime month;
  final double totalConsidered;
  final double totalGross;
  final double income;
  final double added;
  final double removed;
  final double? previousRelation;
  final double? earnings;

  const InvestmentMonthSnapshot({
    required this.month,
    required this.totalConsidered,
    required this.totalGross,
    required this.income,
    required this.added,
    required this.removed,
    required this.previousRelation,
    required this.earnings,
  });

  double get contribution => added - removed;

  double? get earningsToTotalRatio {
    if (totalConsidered == 0) return null;
    return (earnings ?? 0) / totalConsidered;
  }
}
