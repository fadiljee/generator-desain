import 'dart:io';
import 'package:flutter/material.dart';

class PosterCanvas extends StatelessWidget {
  final GlobalKey boundaryKey;
  final String title;
  final File? imageFile;
  final double canvasSize = 400.0; // Kita buat kotak 1:1 dulu

  PosterCanvas({
    required this.boundaryKey,
    required this.title,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: boundaryKey,
      child: Container(
        width: canvasSize,
        height: canvasSize,
        color: Colors.white,
        child: Stack(
          children: [
            // 1. Background (Placeholder warna dulu)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade900, Colors.blue.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // 2. Slot Gambar Produk (Dynamic)
            Positioned(
              top: 80,
              left: 50,
              child: Container(
                width: 300,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.file(imageFile!, fit: BoxFit.cover),
                      )
                    : Icon(Icons.add_a_photo, color: Colors.white, size: 50),
              ),
            ),

            // 3. Slot Teks Judul (Dynamic)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Text(
                title.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black45)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}