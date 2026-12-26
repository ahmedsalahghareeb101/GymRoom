
import 'package:cloud_firestore/cloud_firestore.dart';

class RoomModel {
  final String roomId;
  final String roomName;
  final String description;
  final String adminId;
  final String inviteCode;
  final DateTime createdAt;
  final int memberCount;

  const RoomModel({
    required this.roomId,
    required this.roomName,
    required this.description,
    required this.adminId,
    required this.createdAt,
    this.inviteCode = '',
    this.memberCount = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'roomName': roomName,
      'description': description,
      'adminId': adminId,
      'inviteCode': inviteCode,
      'createdAt': Timestamp.fromDate(createdAt),
      'memberCount': memberCount,
    };
  }

  factory RoomModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return RoomModel(
      roomId: id,
      roomName: map['roomName'] ?? '',
      description: map['description'] ?? '',
      adminId: map['adminId'] ?? '',
      inviteCode: map['inviteCode'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      memberCount: map['memberCount'] ?? 1,
    );
  }
}
