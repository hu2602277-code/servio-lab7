import 'store.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Cloud extends Store {
  final auth = FirebaseAuth.instance;
  CollectionReference<Map<String, dynamic>> records(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('services');
  @override
  Stream<String?> get sessions =>
      auth.authStateChanges().map((user) => user?.uid);
  @override
  Future<void> enter(String email, String password, bool create) async {
    if (create) {
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } else {
      await auth.signInWithEmailAndPassword(email: email, password: password);
    }
  }

  @override
  Future<void> logout() => auth.signOut();
  @override
  Stream<List<Item>> watch(String uid) =>
      records(uid)
          .orderBy('title')
          .snapshots()
          .map(
            (s) => s.docs
                .map<Item>(
                  (d) => (
                    id: d.id,
                    title: d['title'] as String,
                    description: d['description'] as String,
                    icon: d['icon'] as int,
                  ),
                )
                .toList(),
          );
  @override
  Future<void> save(String uid, Item item) async {
    final data = {
      'title': item.title,
      'description': item.description,
      'icon': item.icon,
    };
    if (item.id.isEmpty) {
      await records(uid).add(data);
    } else {
      await records(uid).doc(item.id).update(data);
    }
  }

  @override
  Future<void> remove(String uid, String id) => records(uid).doc(id).delete();
}
