import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference get users => _firestore.collection('users');
  static CollectionReference get courses => _firestore.collection('courses');
  static CollectionReference get feedback => _firestore.collection('feedback');
  static CollectionReference get activities => _firestore.collection('activities');
  static CollectionReference get results => _firestore.collection('results');

  static Stream<DocumentSnapshot> userDocumentStream(String uid) {
    return users.doc(uid).snapshots();
  }

  static Future<DocumentSnapshot> userDocument(String uid) {
    return users.doc(uid).get();
  }

  static Stream<QuerySnapshot> usersByRole(String role) {
    return users.where('role', isEqualTo: role).snapshots();
  }

  static Stream<QuerySnapshot> blockedUsers() {
    return users.where('blocked', isEqualTo: true).snapshots();
  }

  static Future<void> addStudent(Map<String, dynamic> data) {
    return users.add(data);
  }

  static Future<void> addTeacher(Map<String, dynamic> data) {
    return users.add(data);
  }

  static Future<void> removeUser(String uid) {
    return users.doc(uid).delete();
  }

  static Future<void> blockUser(String uid, String reason) {
    return users.doc(uid).update({'blocked': true, 'blockedReason': reason});
  }

  static Future<void> updateUser(String uid, Map<String, dynamic> data) {
    return users.doc(uid).update(data);
  }

  static Future<void> submitFeedback(Map<String, dynamic> data) {
    return feedback.add(data);
  }

  static Future<void> submitResult(Map<String, dynamic> data) {
    return results.add(data);
  }

  static Future<void> addActivity(String description, String type) {
    return activities.add({
      'description': description,
      'type': type,
      'timestamp': Timestamp.now(),
    });
  }
}
