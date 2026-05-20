class MealModel {
  final String idMeal;
  final String strMeal;
  final String strMealThumb;
  final String? strCategory;
  final String? strArea;
  final String? strInstructions;
  final String? strSource;

  MealModel({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    this.strCategory,
    this.strArea,
    this.strInstructions,
    this.strSource,
  });

  // Factory untuk memetakan JSON dari API list/filter
  factory MealModel.fromJson(Map<String, dynamic> json, {String? fallbackCategory}) {
    return MealModel(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strMealThumb: json['strMealThumb'] ?? '',
      strCategory: json['strCategory'] ?? fallbackCategory,
      strArea: json['strArea'],
      strInstructions: json['strInstructions'],
      strSource: json['strSource'],
    );
  }

  // Mengubah data objek menjadi Map untuk disimpan ke dalam Hive
  Map<String, dynamic> toMap() {
    return {
      'idMeal': idMeal,
      'strMeal': strMeal,
      'strMealThumb': strMealThumb,
      'strCategory': strCategory ?? 'Unknown',
      'strArea': strArea ?? 'Unknown',
    };
  }

  // Membaca data balik dari Hive menjadi Objek
  factory MealModel.fromMap(Map<dynamic, dynamic> map) {
    return MealModel(
      idMeal: map['idMeal'] ?? '',
      strMeal: map['strMeal'] ?? '',
      strMealThumb: map['strMealThumb'] ?? '',
      strCategory: map['strCategory'],
      strArea: map['strArea'],
    );
  }
}