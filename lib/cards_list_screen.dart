// "My cards": a live list of all the cards in Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'card_screen.dart';
import 'cards_db.dart';

class CardsListScreen extends StatefulWidget {
  const CardsListScreen({super.key});

  @override
  State<CardsListScreen> createState() => _CardsListScreenState();
}

class _CardsListScreenState extends State<CardsListScreen> {
  // ===== Delete: ask first, then delete =====
  Future<void> _askDelete(BizCard card) async {
    // showDialog waits until the dialog is closed, and returns
    // what the button sent with Navigator.pop: true or false.
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('מחיקת כרטיס'),
        content: Text('למחוק את הכרטיס של ${card.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ביטול'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('מחק'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      // TODO 12: delete the document of this card from CardsDb.cards,
      //          wait for Firestore, then: if (!mounted) return;
      //          and the message 'נמחק'
      final ref = CardsDb.cards.doc(card.id);
      // Bonus 2: before deleting, keep the original createdAt,
      // so "ביטול" puts the card back in the same place in the list.
      final before = await ref.get();
      final createdAt = before.data()?['createdAt'];
      await ref.delete();
      if (!mounted) return;
      // Taken now: the button may be pressed after this screen is closed.
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('נמחק'),
          // A SnackBar with an action stays until it is closed,
          // unless persist is false.
          persist: false,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'ביטול',
            onPressed: () => _undoDelete(messenger, card, createdAt),
          ),
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      _showMessage('Firestore: ${e.code}');
    }
  }

  // Bonus 2: writes the deleted card back, with the SAME id (set, not add).
  Future<void> _undoDelete(
    ScaffoldMessengerState messenger,
    BizCard card,
    Object? createdAt,
  ) async {
    final data = card.toMap();
    // The original time, or the server time if there was none.
    data['createdAt'] = createdAt ?? FieldValue.serverTimestamp();
    try {
      await CardsDb.cards.doc(card.id).set(data);
      messenger.showSnackBar(const SnackBar(content: Text('הכרטיס שוחזר')));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Firestore: ${e.code}')));
    }
  }

  // A short message at the bottom. An older message is removed first.
  void _showMessage(String text) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('הכרטיסים שלי')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('כרטיס חדש'),
                // The form is under this screen, and it is already empty.
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Expanded(
            // ===== Read: a live stream from Firestore =====
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              // TODO 4: the cards, newest first, as a live stream
              stream: CardsDb.cards
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Firestore: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                // TODO 5: turn every document in snapshot.data!.docs
                //         into a BizCard
                final cards = snapshot.data!.docs
                    .map((doc) => BizCard.fromDoc(doc))
                    .toList();
                    if (cards.isEmpty) {
                    return const Center(child: Text('אין עדיין כרטיסים. צרו את הראשון!'));
                   }
                // TODO 6: how many cards? for example: '3 כרטיסים בענן'
                final countText = '${cards.length} כרטיסים בענן';
                return Column(
                  children: [
                    Text(countText),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final card in cards)
                            ListTile(
                              leading: const Icon(Icons.badge_outlined),
                              title: Text(card.name),
                              subtitle: Text(card.job),
                              onTap: () {
                                // TODO 7: open CardScreen with this card
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CardScreen(card: card),
                                  ),
                                );
                              },
                              onLongPress: () {
                                // TODO 11: ask to delete this card
                                _askDelete(card);
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}