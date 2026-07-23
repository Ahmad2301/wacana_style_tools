import 'package:flutter/material.dart';

class TouringPlaylistScreen extends StatelessWidget {
  const TouringPlaylistScreen({super.key});

  static const Color _textLight = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.headphones_rounded,
              size: 64,
              color: _textLight.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Playlist',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textLight,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fitur Playlist akan segera hadir',
              style: TextStyle(fontSize: 14, color: _textLight),
            ),
          ],
        ),
      ),
    );
  }
}
