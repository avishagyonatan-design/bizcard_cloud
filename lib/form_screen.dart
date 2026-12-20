// The form: creates a new card, or edits a card that already exists.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'card_screen.dart';
import 'cards_db.dart';
import 'cards_list_screen.dart';

class FormScreen extends StatefulWidget {
  // null = a new card. A card = edit mode for that card.
  final BizCard? editing;

  const FormScreen({super.key, this.editing});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _job = TextEditingController();
  final _phone = TextEditingController();
  final _site = TextEditingController();

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      // TODO 9: fill the 4 controllers with the fields of widget.editing!
      final card = widget.editing!;
      _name.text = card.name;
      _job.text = card.job;
      _phone.text = card.phone;
      _site.text = card.site;
    }
  }

  // Saves the form: a new card (Create) or the same card (Update).
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final card = BizCard(
      name: _name.text.trim(),
      job: _job.text.trim(),
      phone: _phone.text.trim(),
      site: _site.text.trim(),
    );
    try {
      if (!_isEdit) {
        // ===== Create =====
        final data = card.toMap();
        data['createdAt'] = FieldValue.serverTimestamp();
        // TODO 1: add data to CardsDb.cards, wait for Firestore,
        //         and keep the new document in a variable named doc
        final doc = await CardsDb.cards.add(data);
        // TODO 2: make a copy of card with the id of doc: saved
        final saved = card.withId(doc.id);
        // TODO 3: if (!mounted) return; then: message 'נשמר בענן',
        //         _clearForm(), and open CardScreen with saved
        if (!mounted) return;
           _showMessage('נשמר בענן');
          _clearForm();
           Navigator.push(
           context,
            MaterialPageRoute(builder: (context) => CardScreen(card:saved)),
          );
      } else {
        // ===== Update =====
        // TODO 10: update the document of widget.editing! with card.toMap(),
        //          wait for Firestore, then: if (!mounted) return;
        //          message 'הכרטיס עודכן', and close this screen
        await CardsDb.cards.doc(widget.editing!.id).update(card.toMap());
        if (!mounted) return;
        _showMessage('הכרטיס עודכן');
        Navigator.pop(context);
      }
    } on FirebaseException catch (e) {
      // The security rules said no (or something else went wrong).
      _showMessage('Firestore: ${e.code}');
    }
  }

  // A short message at the bottom. An older message is removed first.
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Empties the 4 fields, so the next card can be typed right away.
  void _clearForm() {
    _name.clear();
    _job.clear();
    _phone.clear();
    _site.clear();
  }

  @override
  void dispose() {
    _name.dispose();
    _job.dispose();
    _phone.dispose();
    _site.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'עריכת כרטיס' : 'כרטיס ביקור'),
        actions: [
          if (!_isEdit)
            IconButton(
              icon: const Icon(Icons.list_alt),
              tooltip: 'הכרטיסים שלי',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CardsListScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'שם מלא',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return 'חובה למלא שם';
                if (text.length > 40) return 'עד 40 תווים';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _job,
              decoration: const InputDecoration(
                labelText: 'תפקיד',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'טלפון',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _site,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'אתר',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: Text(_isEdit ? 'שמור שינויים' : 'צור כרטיס'),
            ),
          ],
        ),
      ),
    );
  }
}