// lib/services/pantry_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mutfak_zekasi/models/pantry_item.dart';

class PantryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Kullanıcının kiler koleksiyonuna referans
  CollectionReference _getPantryCollection() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("Kullanıcı giriş yapmamış!");
    }
    return _firestore.collection('users').doc(user.uid).collection('pantry');
  }

  // Kilere yeni malzeme ekleme
  Future<void> addItemToPantry(String itemName) async {
    await _getPantryCollection().add({
      'name': itemName,
      'expiryDate': DateTime.now().add(const Duration(days: 7)), // Şimdilik 7 gün sonrası
    });
  }

  // Kilerden malzeme silme
  Future<void> deleteItemFromPantry(String itemId) async {
    await _getPantryCollection().doc(itemId).delete();
  }

  // Kilerdeki malzemelerin anlık listesini alma (Stream)
  Stream<List<PantryItem>> getPantryItems() {
    return _getPantryCollection().snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => PantryItem.fromFirestore(doc)).toList();
    });
  }
}