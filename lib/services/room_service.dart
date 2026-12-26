
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/room_model.dart';

class RoomService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  String _generateInviteCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();

    return List.generate(
      8,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }

  Future<RoomModel> createRoom({
    required String roomName,
    required String description,
    required String adminId,
  }) async {
    for (int attempt = 0; attempt < 5; attempt++) {
      final roomRef = _firestore.collection('rooms').doc();
      final inviteCode = _generateInviteCode();
      final inviteRef =
          _firestore.collection('inviteCodes').doc(inviteCode);

      final room = RoomModel(
        roomId: roomRef.id,
        roomName: roomName.trim(),
        description: description.trim(),
        adminId: adminId,
        inviteCode: inviteCode,
        createdAt: DateTime.now(),
        memberCount: 1,
      );

      try {
        await _firestore.runTransaction((transaction) async {
          final inviteDoc = await transaction.get(inviteRef);

          if (inviteDoc.exists) {
            throw Exception('INVITE_CODE_EXISTS');
          }

          transaction.set(roomRef, room.toMap());

          transaction.set(
            roomRef.collection('members').doc(adminId),
            {
              'role': 'admin',
              'joinedAt': FieldValue.serverTimestamp(),
              'status': 'active',
            },
          );

          transaction.set(
            _firestore
                .collection('users')
                .doc(adminId)
                .collection('roomMemberships')
                .doc(roomRef.id),
            {
              'roomId': roomRef.id,
              'role': 'admin',
              'joinedAt': FieldValue.serverTimestamp(),
            },
          );

          transaction.set(inviteRef, {
            'roomId': roomRef.id,
            'createdBy': adminId,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });

        return room;
      } catch (e) {
        if (e.toString().contains('INVITE_CODE_EXISTS')) {
          continue;
        }
        rethrow;
      }
    }

    throw Exception('Could not generate a unique invite code.');
  }

  Future<List<RoomModel>> getUserRooms(String uid) async {
    final memberships = await _firestore
        .collection('users')
        .doc(uid)
        .collection('roomMemberships')
        .get();

    final List<RoomModel> rooms = [];

    for (final membership in memberships.docs) {
      final roomId = membership.id;

      final roomDoc = await _firestore
          .collection('rooms')
          .doc(roomId)
          .get();

      if (roomDoc.exists && roomDoc.data() != null) {
        rooms.add(
          RoomModel.fromMap(roomDoc.id, roomDoc.data()!),
        );
      }
    }

    return rooms;
  }

  Future<RoomModel> joinRoom({
    required String inviteCode,
    required String userId,
  }) async {
    final code = inviteCode.trim().toUpperCase();

    if (code.isEmpty) {
      throw Exception('Please enter an invite code.');
    }

    final inviteDoc = await _firestore
        .collection('inviteCodes')
        .doc(code)
        .get();

    if (!inviteDoc.exists || inviteDoc.data() == null) {
      throw Exception('Invalid invite code.');
    }

    final roomId = inviteDoc.data()!['roomId'] as String;

    final roomRef = _firestore.collection('rooms').doc(roomId);

    final memberRef =
        roomRef.collection('members').doc(userId);

    final membershipRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('roomMemberships')
        .doc(roomId);

    final existingMember = await memberRef.get();

    if (existingMember.exists) {
      throw Exception('You are already a member of this room.');
    }

    final batch = _firestore.batch();

    batch.set(memberRef, {
      'role': 'member',
      'joinedAt': FieldValue.serverTimestamp(),
      'status': 'active',
      'inviteCode': code,
    });

    batch.set(membershipRef, {
      'roomId': roomId,
      'role': 'member',
      'joinedAt': FieldValue.serverTimestamp(),
    });

    batch.update(roomRef, {
      'memberCount': FieldValue.increment(1),
    });

    await batch.commit();

    final roomDoc = await roomRef.get();

    if (!roomDoc.exists || roomDoc.data() == null) {
      throw Exception('Room not found.');
    }

    return RoomModel.fromMap(
      roomDoc.id,
      roomDoc.data()!,
    );
  }

  /// Removes a non-admin member from a squad room and decrements memberCount.
  Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    final roomRef = _firestore.collection('rooms').doc(roomId);
    final memberRef = roomRef.collection('members').doc(userId);
    final membershipRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('roomMemberships')
        .doc(roomId);

    final batch = _firestore.batch();
    batch.delete(memberRef);
    batch.delete(membershipRef);
    batch.update(roomRef, {
      'memberCount': FieldValue.increment(-1),
    });
    await batch.commit();
  }
}
