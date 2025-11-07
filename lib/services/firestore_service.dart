import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';

class FirestoreService {
  final CollectionReference<Map<String, dynamic>> _itemsRef =
      FirebaseFirestore.instance.collection('items');

  // CREATE
  Future<void> addItem(Item item) async {
    await _itemsRef.add(item.toMap());
  }

  // READ (real-time stream)
  Stream<List<Item>> getItemsStream() {
    return _itemsRef.orderBy('createdAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Item.fromMap(doc.id, doc.data()),
              )
              .toList(),
        );
  }

  // UPDATE
  Future<void> updateItem(Item item) async {
    if (item.id == null) return;
    await _itemsRef.doc(item.id!).update(item.toMap());
  }

  // DELETE
  Future<void> deleteItem(String id) async {
    await _itemsRef.doc(id).delete();
  }
}
