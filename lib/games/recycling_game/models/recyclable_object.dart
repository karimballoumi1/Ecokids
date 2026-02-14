import 'package:flutter/material.dart';

enum RecyclingCategory {
  plastic,
  battery,
  paper,
  glass,
  metal,
  organic,
  electronic,
  hazardous,
}

class RecyclableObject {
  final String id;
  final String name;
  final String nameAr; // Arabic translation
  final RecyclingCategory category;
  final String modelPath; // Path to 3D model (we'll use emoji/icons for now)
  final String icon;
  final Color color;
  final String description;
  final String descriptionAr;
  final int points;

  RecyclableObject({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.category,
    required this.modelPath,
    required this.icon,
    required this.color,
    required this.description,
    required this.descriptionAr,
    required this.points,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'nameAr': nameAr,
        'category': category.toString(),
        'modelPath': modelPath,
        'icon': icon,
        'color': color.value,
        'description': description,
        'descriptionAr': descriptionAr,
        'points': points,
      };

  factory RecyclableObject.fromJson(Map<String, dynamic> json) {
    return RecyclableObject(
      id: json['id'],
      name: json['name'],
      nameAr: json['nameAr'],
      category: RecyclingCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
      ),
      modelPath: json['modelPath'],
      icon: json['icon'],
      color: Color(json['color']),
      description: json['description'],
      descriptionAr: json['descriptionAr'],
      points: json['points'],
    );
  }
}

class RecyclingBin {
  final RecyclingCategory category;
  final String name;
  final String nameAr;
  final Color color;
  final IconData icon;
  final String description;
  final String descriptionAr;

  RecyclingBin({
    required this.category,
    required this.name,
    required this.nameAr,
    required this.color,
    required this.icon,
    required this.description,
    required this.descriptionAr,
  });
}
