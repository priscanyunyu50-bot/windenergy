import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/data/services/firebase/models/position_firebase_model.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';

class TurbineFirebaseModel extends Turbine {
  const TurbineFirebaseModel({
    super.id,
    super.customName,
    super.position,
    super.serialNumber,
    super.createdAt,
    super.status,
  });

  factory TurbineFirebaseModel.fromMap({required Map<String, dynamic> map}) {
    return TurbineFirebaseModel(
      id: ((map["id"] ?? map["turbine_id"]) as num).toInt(),
      customName: map["custom_name"] as String? ?? "",
      position: PositionFirebaseModel.fromMap(map: map),
      serialNumber: map["serial_number"] as String? ?? "",
      createdAt: _toDateTime(map["created_at"]),
      status: map["status"] == "active"
          ? TurbineStatus.active
          : TurbineStatus.inactive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "custom_name": customName,
      "serial_number": serialNumber,
      "latitude": position?.latitude,
      "longitude": position?.longitude,
      "created_at": createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      "status": status == TurbineStatus.active ? "active" : "inactive",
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