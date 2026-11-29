import '../../../../core/utils/json.dart';

/// Model kategori dari backend (`GET /owner/categories`).
class CategoryModel {
  CategoryModel({
    required this.id,
    required this.name,
    this.createdAt,
  });

  final int id;
  final String name;
  final DateTime? createdAt;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      createdAt: asDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'created_at': createdAt?.toIso8601String(),
      };
}
