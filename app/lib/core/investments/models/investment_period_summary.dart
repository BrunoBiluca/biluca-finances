class InvestmentPeriodSummary {
  final double totalPatrimony;
  final double totalEarnings;
  final double? growthRelation;
  final double? averageMonthlyRelation;
  final double invested;
  final double withdrawn;
  final double income;

  const InvestmentPeriodSummary({
    required this.totalPatrimony,
    required this.totalEarnings,
    required this.growthRelation,
    required this.averageMonthlyRelation,
    required this.invested,
    required this.withdrawn,
    required this.income,
  });

  double get contribution => invested - withdrawn;
}
