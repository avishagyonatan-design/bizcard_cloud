// Shows one business card.
import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'form_screen.dart';

class CardScreen extends StatelessWidget {
  final BizCard card;

  const CardScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('הכרטיס'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'ערוך',
            onPressed: () {
              // TODO 8: open FormScreen in edit mode for this card,
              //         INSTEAD of this screen (not on top of it)
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => FormScreen(editing: card),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF6750A4), Color(0xFF3D2A7A)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                card.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                card.job,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 16),
              _line(Icons.phone, card.phone),
              _line(Icons.language, card.site),
            ],
          ),
        ),
      ),
    );
  }

  // One line on the card: an icon and a value (only if there is a value).
  Widget _line(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}