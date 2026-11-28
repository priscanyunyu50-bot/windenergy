import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/domain/entities/profile.dart';

class ProfileFirebaseModel extends Profile {
  const ProfileFirebaseModel({
    super.id,
    super.email,
    super.fullName,
    super.createdAt,
  });

  factory ProfileFirebaseModel.fromMap({required Map<String, dynamic> map}) {
    return ProfileFirebaseModel(
      id: map["id"],
      email: map["email"],
      fullName: map["full_name"],
      createdAt: _toDateTime(map["created_at"]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "email": email,
      "full_name": fullName,
      "created_at": createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is DateTime) return value;
    return null;
  }
}