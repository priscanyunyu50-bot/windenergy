import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/domain/entities/pairing_code.dart';

class PairingCodeFirebaseModel extends PairingCode {
  const PairingCodeFirebaseModel({
    super.turbineId,
    super.codeHash,
    super.createdAt,
    super.expiresAt,
    super.status,
    super.validatedAt,
  });

  factory PairingCodeFirebaseModel.fromMap({required Map<String, dynamic> map}) {
    return PairingCodeFirebaseModel(
      turbineId: (map["turbine_id"] as num).toInt(),
      codeHash: map["code_hash"],
      createdAt: _toDateTime(map["created_at"]),
      expiresAt: _toDateTime(map["expires_at"]),
      status: map["status"] == "valid"
          ? PairingStatus.valid
          : PairingStatus.invalid,
      validatedAt: _toDateTime(map["validated_at"]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "turbine_id": turbineId,
      "code_hash": codeHash,
      "created_at": createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      "expires_at": expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
      "status": status == PairingStatus.valid ? "valid" : "invalid",
      "validated_at":
          validatedAt != null ? Timestamp.fromDate(validatedAt!) : null,
    };
  }

  /// Firestore stocke les dates en Timestamp ; on accepte aussi une String
  /// ISO 8601 au cas où certaines données auraient été importées en texte.
  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.parse(value);
    if (value is DateTime) return value;
    return null;
  }
}