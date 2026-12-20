// One business card.
import 'package:cloud_firestore/cloud_firestore.dart';

class BizCard {
  // The name of the document in Firestore. '' = not saved yet.
  // It is NOT saved as a field inside the document.
  final String id;
  // The 4 fields that are saved in the document.
  final String name;
  final String job;
  final String phone;
  final String site;

  const BizCard({
    this.id = '',
    required this.name,
    required this.job,
    required this.phone,
    required this.site,
  });

  // From a card to the fields of a document. No id here!
  Map<String, dynamic> toMap() {
    return {'name': name, 'job': job, 'phone': phone, 'site': site};
  }

  // From a document that came from Firestore to a card.
  factory BizCard.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return BizCard(
      id: doc.id,
      name: '${data['name'] ?? ''}',
      job: '${data['job'] ?? ''}',
      phone: '${data['phone'] ?? ''}',
      site: '${data['site'] ?? ''}',
    );
  }

  // The same card, with the id that Firestore gave it.
  BizCard withId(String newId) {
    return BizCard(id: newId, name: name, job: job, phone: phone, site: site);
  }
}