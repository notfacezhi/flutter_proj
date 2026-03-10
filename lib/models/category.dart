import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final Color color;

  Category({
    required this.id,
    required this.name,
    required this.color,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      color: Color(json['color']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color.value,
    };
  }

  static List<Category> defaultCategories = [
    Category(id: '1', name: '餐饮', color: Colors.red),
    Category(id: '2', name: '购物', color: Colors.blue),
    Category(id: '3', name: '交通', color: Colors.green),
    Category(id: '4', name: '娱乐', color: Colors.orange),
    Category(id: '5', name: '医疗', color: Colors.purple),
    Category(id: '6', name: '教育', color: Colors.teal),
  ];
}