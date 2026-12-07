import 'package:uuid/uuid.dart';

class InvestmentEntry {
  final String id;
  final String assetId;
  final double value;
  final double added;
  final double removed;
  final double income;
  final DateTime recordedAt;

  const InvestmentEntry({
    required this.id,
    required this.assetId,
    required this.value,
    this.added = 0,
    this.removed = 0,
    this.income = 0,
    required this.recordedAt,
  });

  factory InvestmentEntry.create({
    required String assetId,
    required double value,
    double added = 0,
    double removed = 0,
    double income = 0,
    required DateTime recordedAt,
  }) {
    return InvestmentEntry(
      id: const Uuid().v4(),
      assetId: assetId,
      value: value,
      added: added,
      removed: removed,
      income: income,
      recordedAt: recordedAt,
    );
  }

  factory InvestmentEntry.fromMap(Map<String, dynamic> map) => InvestmentEntry(
        id: map['id'] as String,
        assetId: map['asset_id'] as String,
        value: (map['value'] as num).toDouble(),
        added: (map['added'] as num?)?.toDouble() ?? 0,
        removed: (map['removed'] as num?)?.toDouble() ?? 0,
        income: (map['income'] as num?)?.toDouble() ?? 0,
        recordedAt: DateTime.parse(map['recorded_at'] as String),
      );

  double get consideredValue => value - added + removed;

  Map<String, dynamic> toMap() => {
        'id': id,
        'asset_id': assetId,
        'value': value,
        'added': added,
        'removed': removed,
        'income': income,
        'recorded_at': recordedAt.toIso8601String(),
      };
}
