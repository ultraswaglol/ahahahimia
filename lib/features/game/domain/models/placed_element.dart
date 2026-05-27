import 'package:flutter/material.dart';
import 'element_model.dart';

class PlacedElement {
  final String id; // Уникальный id инстанса на столе
  final ElementModel model;
  Offset position;

  PlacedElement({
    required this.id,
    required this.model,
    required this.position,
  });
}