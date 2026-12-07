import 'package:uuid/uuid.dart';

class InvestmentCategory {
  final String id;
  final String name;

  const InvestmentCategory({required this.id, required this.name});

  factory InvestmentCategory.create(String name) =>
      InvestmentCategory(id: const Uuid().v4(), name: name.trim());

  factory InvestmentCategory.fromMap(Map<String, dynamic> map) =>
      InvestmentCategory(
        id: map['id'] as String,
        name: map['name'] as String,
      );

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is InvestmentCategory && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
