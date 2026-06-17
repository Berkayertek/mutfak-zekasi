// lib/models/pantry_item.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PantryItem {
  final String id;
  final String name;
  final DateTime expiryDate;

  PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
  });

  // Firestore'dan gelen veriyi (Map) PantryItem nesnesine çevirir.
  factory PantryItem.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return PantryItem(
      id: doc.id,
      name: data['name'] ?? '',
      expiryDate: (data['expiryDate'] as Timestamp).toDate(),
    );
  }

  // PantryItem nesnesini Firestore'a gönderilecek veriye (Map) çevirir.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'expiryDate': expiryDate,
    };
  }
}