// The one place that knows where the cards live in Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';

class CardsDb {
  // Our database. (The automatic tests put a fake database here.)
  static FirebaseFirestore db = FirebaseFirestore.instance;

  // The "cards" collection. Every screen takes it from here.
  static CollectionReference<Map<String, dynamic>> get cards =>
      db.collection('cards');
}