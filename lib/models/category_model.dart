import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String iconName;
  final int colorValue;
  final String description;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorValue,
    required this.description,
  });

  Color get color => Color(colorValue);

  IconData get icon {
    switch (iconName) {
      case 'scissors':
        return Icons.content_cut;
      case 'build':
        return Icons.build;
      case 'school':
        return Icons.school;
      case 'spa':
        return Icons.spa;
      case 'fitness':
        return Icons.fitness_center;
      case 'home':
        return Icons.home_repair_service;
      case 'health':
        return Icons.health_and_safety;
      case 'pets':
        return Icons.pets;
      default:
        return Icons.miscellaneous_services;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'colorValue': colorValue,
        'description': description,
      };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'] as String,
        name: map['name'] as String,
        iconName: map['iconName'] as String,
        colorValue: map['colorValue'] as int,
        description: map['description'] as String,
      );
}
