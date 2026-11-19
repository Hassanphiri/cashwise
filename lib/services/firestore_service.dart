import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';


class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  String get uid => _auth.currentUser!.uid;


  CollectionReference<Map<String, dynamic>> _userCollection() =>
      _db.collection('users').doc(uid).collection('transactions');


  Future<void> upsertTransaction(TransactionModel t) async {
    await _userCollection().doc(t.id).set(t.toFirestore(), SetOptions(merge: true));
  }


  Stream<List<TransactionModel>> transactionsStream() {
    return _userCollection()
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => TransactionModel.fromFirestore(d)).toList());
  }


  Future<List<TransactionModel>> fetchRemote() async {
    final snap = await _userCollection().get();
    return snap.docs.map((d) => TransactionModel.fromFirestore(d)).toList();
  }


  Future<void> deleteTransaction(String id) async {
    await _userCollection().doc(id).delete();
  }
}