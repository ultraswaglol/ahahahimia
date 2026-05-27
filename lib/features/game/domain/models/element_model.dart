import 'package:flutter/material.dart';

class ElementModel {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final Color color;

  const ElementModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.color,
  });
}
