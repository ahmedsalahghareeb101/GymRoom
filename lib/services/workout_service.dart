
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _proposals(
    String roomId,
  ) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('workoutProposals');
  }

  CollectionReference<Map<String, dynamic>> _personalWorkouts(
    String roomId,
  ) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .collection('personalWorkouts');
  }

  // ================= SHARED WORKOUT =================

  Future<bool> submitSharedWorkoutProposal({
    required String roomId,
    required String createdBy,
    required List<Map<String, dynamic>> days,
  }) async {
    final roomDoc = await _firestore
        .collection('rooms')
        .doc(roomId)
        .get();

    if (!roomDoc.exists) {
      throw Exception('Room not found');
    }

    final adminId = roomDoc.data()?['adminId'];

    if (adminId == null) {
      throw Exception('Room admin not found');
    }

    final isAdmin = createdBy == adminId;

    await _proposals(roomId).add({
      'createdBy': createdBy,
      'status': isAdmin ? 'approved' : 'pending',
      'days': days,
      'createdAt': FieldValue.serverTimestamp(),
      if (isAdmin) ...{
        'reviewedBy': createdBy,
        'reviewedAt': FieldValue.serverTimestamp(),
      },
    });

    return isAdmin;
  }

  DateTime _getProposalDate(
    Map<String, dynamic> data,
  ) {
    final timestamp = data['createdAt'];

    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>>
      _sortProposals(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    docs.sort((a, b) {
      return _getProposalDate(a.data())
          .compareTo(_getProposalDate(b.data()));
    });

    return docs;
  }

  // Returns the latest approved proposal as a Map.
  Future<Map<String, dynamic>?> getLatestApprovedSchedule(
    String roomId,
  ) async {
    final snapshot = await _proposals(roomId)
        .where('status', isEqualTo: 'approved')
        .get();

    final docs = _sortProposals(snapshot.docs);

    if (docs.isEmpty) return null;

    return docs.last.data();
  }

  // Live stream of the latest approved proposal.
  Stream<Map<String, dynamic>?> watchSharedSchedule(
    String roomId,
  ) {
    return _proposals(roomId)
        .where('status', isEqualTo: 'approved')
        .snapshots()
        .map((snapshot) {
      final docs = _sortProposals(
        snapshot.docs.toList(),
      );

      if (docs.isEmpty) return null;

      return docs.last.data();
    });
  }

  // Returns pending proposals as a List.
  Future<List<Map<String, dynamic>>> getPendingProposals(
    String roomId,
  ) async {
    final snapshot = await _proposals(roomId)
        .where('status', isEqualTo: 'pending')
        .get();

    return snapshot.docs.map((doc) {
      return {
        ...doc.data(),
        'id': doc.id,
      };
    }).toList();
  }

  Future<void> reviewProposal({
    required String roomId,
    required String proposalId,
    required String adminId,
    required bool approve,
  }) async {
    final roomDoc = await _firestore
        .collection('rooms')
        .doc(roomId)
        .get();

    if (!roomDoc.exists) {
      throw Exception('Room not found');
    }

    final actualAdminId = roomDoc.data()?['adminId'];

    if (actualAdminId != adminId) {
      throw Exception(
        'Only room admin can review proposals',
      );
    }

    final proposalRef =
        _proposals(roomId).doc(proposalId);

    final proposalDoc = await proposalRef.get();

    if (!proposalDoc.exists) {
      throw Exception('Proposal not found');
    }

    if (proposalDoc.data()?['status'] != 'pending') {
      throw Exception(
        'Proposal has already been reviewed',
      );
    }

    await proposalRef.update({
      'status': approve ? 'approved' : 'rejected',
      'reviewedBy': adminId,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= PERSONAL WORKOUT =================

  Future<void> savePersonalWorkout({
    required String roomId,
    required String userId,
    required List<Map<String, dynamic>> days,
  }) async {
    await _personalWorkouts(roomId).doc(userId).set({
      'userId': userId,
      'days': days,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Map<String, dynamic>>> getPersonalWorkout({
    required String roomId,
    required String userId,
  }) async {
    final doc = await _personalWorkouts(roomId)
        .doc(userId)
        .get();

    if (!doc.exists) return [];

    final rawDays = doc.data()?['days'];

    if (rawDays is! List) return [];

    return rawDays
        .whereType<Map>()
        .map((day) => Map<String, dynamic>.from(day))
        .toList();
  }

  Future<void> deletePersonalWorkout({
    required String roomId,
    required String userId,
  }) async {
    await _personalWorkouts(roomId)
        .doc(userId)
        .delete();
  }
}
