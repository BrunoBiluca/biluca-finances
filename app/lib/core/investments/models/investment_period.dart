enum InvestmentPeriodKind { last12Months, year, last5Years, allTime }

class InvestmentPeriod {
  final InvestmentPeriodKind kind;
  final int? year;

  const InvestmentPeriod._(this.kind, {this.year});

  const InvestmentPeriod.last12Months()
      : this._(InvestmentPeriodKind.last12Months);

  const InvestmentPeriod.last5Years()
      : this._(InvestmentPeriodKind.last5Years);

  const InvestmentPeriod.allTime() : this._(InvestmentPeriodKind.allTime);

  const InvestmentPeriod.forYear(int year)
      : this._(InvestmentPeriodKind.year, year: year);

  String get label => switch (kind) {
        InvestmentPeriodKind.last12Months => 'Últimos 12 meses',
        InvestmentPeriodKind.year => '$year',
        InvestmentPeriodKind.last5Years => 'Últimos 5 anos',
        InvestmentPeriodKind.allTime => 'Tempo Máximo',
      };

  bool get isAllTime => kind == InvestmentPeriodKind.allTime;

  @override
  bool operator ==(Object other) =>
      other is InvestmentPeriod && other.kind == kind && other.year == year;

  @override
  int get hashCode => Object.hash(kind, year);
}
