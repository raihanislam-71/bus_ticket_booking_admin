import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an admin notice stored in Firestore `notifications`
/// and delivered as an in-app + FCM push notification.
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.title,
    required this.message,
    this.type = 'General',
    this.audience = 'all_users',
    this.isActive = true,
    this.pushSent = false,
    this.createdBy = 'Admin',
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final String audience;
  final bool isActive;
  final bool pushSent;
  final String createdBy;
  final DateTime? createdAt;

  factory NoticeModel.fromFirestore(String id, Map<String, dynamic> data) {
    final ts = data['createdAt'];
    final dt = ts is Timestamp ? ts.toDate() : null;
    return NoticeModel(
      id: id,
      title: (data['title'] as String?) ?? '',
      message: (data['message'] as String?) ?? '',
      type: (data['type'] as String?) ?? 'General',
      audience: (data['audience'] as String?) ?? 'all_users',
      isActive: (data['isActive'] as bool?) ?? true,
      pushSent: (data['pushSent'] as bool?) ?? false,
      createdBy: (data['createdBy'] as String?) ?? 'Admin',
      createdAt: dt,
    );
  }

  NoticeModel copyWith({bool? isActive, bool? pushSent}) => NoticeModel(
    id: id,
    title: title,
    message: message,
    type: type,
    audience: audience,
    isActive: isActive ?? this.isActive,
    pushSent: pushSent ?? this.pushSent,
    createdBy: createdBy,
    createdAt: createdAt,
  );
}
