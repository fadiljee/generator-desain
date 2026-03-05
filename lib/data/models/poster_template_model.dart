import 'package:flutter/material.dart';

class PosterTemplate {
  final String id;
  final String name;
  final String backgroundImage; // Path ke asset background
  final Offset titlePosition;   // Koordinat X,Y Judul
  final Offset imagePosition;   // Koordinat X,Y Gambar Produk
  final Color defaultColor;

  PosterTemplate({
    required this.id,
    required this.name,
    required this.backgroundImage,
    required this.titlePosition,
    required this.imagePosition,
    this.defaultColor = Colors.black,
  });
}