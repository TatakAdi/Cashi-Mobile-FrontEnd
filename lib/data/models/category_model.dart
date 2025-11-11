class CategoryModel {
  final int id;
  final String categoryName;
  final String type;

  CategoryModel({
    required this.id,
    required this.categoryName,
    required this.type,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int
          ? json['id']
          : (json['id'] != null ? int.parse(json['id'].toString()) : 0),
      categoryName: json['categoryName'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'categoryName': categoryName, 'type': type};
  }
}
