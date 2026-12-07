import 'package:uuid/uuid.dart';

class InvestmentAsset {
  final String id;
  final String name;
  final String categoryId;
  final DateTime? maturity;
  final bool isActive;
  final bool hasIncome;
  final DateTime createdAt;

  const InvestmentAsset({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.maturity,
    required this.isActive,
    required this.hasIncome,
    required this.createdAt,
  });

  factory InvestmentAsset.create({
    required String name,
    required String categoryId,
    DateTime? maturity,
    bool isActive = true,
    bool hasIncome = false,
    DateTime? createdAt,
  }) {
    return InvestmentAsset(
      id: const Uuid().v4(),
      name: name.trim(),
      categoryId: categoryId,
      maturity: maturity,
      isActive: isActive,
      hasIncome: hasIncome,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  factory InvestmentAsset.fromMap(Map<String, dynamic> map) => InvestmentAsset(
        id: map['id'] as String,
        name: map['name'] as String,
        categoryId: map['category_id'] as String,
        maturity: _parseDate(map['maturity']),
        isActive: _asBool(map['is_active']),
        hasIncome: _asBool(map['has_income']),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  bool get isDiscontinued => !isActive;

  bool get acceptsNewEntries => isActive;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category_id': categoryId,
        'maturity': maturity?.toIso8601String(),
        'is_active': isActive ? 1 : 0,
        'has_income': hasIncome ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  InvestmentAsset copyWith({
    String? name,
    String? categoryId,
    DateTime? maturity,
    bool clearMaturity = false,
    bool? isActive,
    bool? hasIncome,
  }) {
    return InvestmentAsset(
      id: id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      maturity: clearMaturity ? null : (maturity ?? this.maturity),
      isActive: isActive ?? this.isActive,
      hasIncome: hasIncome ?? this.hasIncome,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static bool _asBool(Object? value) => value == true || value == 1;
}
