import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/data/services/firebase/models/pairing_code_firebase_model.dart';
import 'package:windenergy/features/data/services/firebase/models/profile_firebase_model.dart';
import 'package:windenergy/features/data/services/firebase/models/turbine_firebase_model.dart';
import 'package:windenergy/features/domain/entities/pairing_code.dart';
import 'package:windenergy/features/domain/entities/position.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/utils/exceptions.dart';
import 'package:windenergy/utils/result.dart';

class FirebaseService extends DbService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  FirebaseService({required this.auth, required this.firestore});

  CollectionReference<Map<String, dynamic>> get _turbines =>
      firestore.collection("turbines");
  CollectionReference<Map<String, dynamic>> get _profiles =>
      firestore.collection("profiles");
  CollectionReference<Map<String, dynamic>> get _pairingCodes =>
      firestore.collection("pairing_codes");

  /// Firestore n'a pas d'auto-incrément : on utilise un compteur
  /// (counters/turbines) dans une transaction pour garder des id de type int.
  Future<int> _nextTurbineId() async {
    final counterRef = firestore.collection("counters").doc("turbines");
    return firestore.runTransaction<int>((tx) async {
      final snap = await tx.get(counterRef);
      final next = ((snap.data()?["value"] as int?) ?? 0) + 1;
      tx.set(counterRef, {"value": next});
      return next;
    });
  }

  @override
  FutureResult<int> createTurbine({
    String userId = "",
    String serialNumber = "",
    String customName = "",
    Position position = const Position(),
  }) async {
    try {
      final newId = await _nextTurbineId();
      await _turbines.doc(newId.toString()).set({
        "id": newId,
        "serial_number": serialNumber,
        "profile_id": userId,
        "custom_name": customName,
        "latitude": position.latitude,
        "longitude": position.longitude,
        "status": "inactive",
        "created_at": FieldValue.serverTimestamp(),
      });
      return Success<int>(value: newId);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<dynamic> deleteTurbine({int turbineId = 0}) async {
    try {
      await _turbines.doc(turbineId.toString()).delete();
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<int> readCount({String userId = ""}) async {
    try {
      final snapshot =
          await _turbines.where("profile_id", isEqualTo: userId).count().get();
      return Success<int>(value: snapshot.count ?? 0);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<PairingCode> readPairingCode({int turbineId = 0}) async {
    try {
      final snapshot = await _pairingCodes
          .where("turbine_id", isEqualTo: turbineId)
          .limit(1)
          .get();
      if (snapshot.docs.isEmpty) {
        throw ServerException(reason: "pairing code not found");
      }
      final pairingCode =
          PairingCodeFirebaseModel.fromMap(map: snapshot.docs.first.data());
      return Success(value: pairingCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<Profile> readProfile({String userId = ""}) async {
    try {
      final doc = await _profiles.doc(userId).get();
      if (!doc.exists) {
        throw ServerException(reason: "profile not found");
      }
      final data = {"id": doc.id, ...doc.data()!};
      final profile = ProfileFirebaseModel.fromMap(map: data);
      return Success(value: profile);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<double> readTotalPowerW({String userId = ""}) async {
    try {
      // Remplace la vue total_power_view : on additionne la puissance
      // (champ power_w) des éoliennes de l'utilisateur.
      final snapshot =
          await _turbines.where("profile_id", isEqualTo: userId).get();
      double total = 0;
      for (final doc in snapshot.docs) {
        total += (doc.data()["power_w"] as num?)?.toDouble() ?? 0;
      }
      return Success(value: total);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<dynamic> readTurbineActivation() async {
    try {
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<List<Turbine>> readTurbines({String userId = ""}) async {
    try {
      final snapshot =
          await _turbines.where("profile_id", isEqualTo: userId).get();
      final ret = <Turbine>[];
      for (final doc in snapshot.docs) {
        ret.add(TurbineFirebaseModel.fromMap(map: doc.data()));
      }
      return Success(value: ret);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }

  @override
  FutureResult<String> signIn({String email = "", String password = ""}) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Success<String>(value: credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      String reason = "";
      switch (e.code) {
        case "invalid-credential":
        case "wrong-password":
        case "user-not-found":
          reason = "invalid credentials";
          break;
      }
      throw ServerException(reason: reason);
    }
  }

  @override
  FutureResult<dynamic> signOut() async {
    try {
      await auth.signOut();
      return Success();
    } catch (e) {
      throw ServerException(reason: "");
    }
  }

  @override
  FutureResult<String> signUp({
    String fullName = "",
    String email = "",
    String password = "",
  }) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(fullName);
      // Remplace le trigger Supabase qui créait le profil automatiquement.
      await _profiles.doc(uid).set({
        "full_name": fullName,
        "email": email,
        "created_at": FieldValue.serverTimestamp(),
      });
      return Success<String>(value: uid);
    } on FirebaseAuthException catch (e) {
      String reason = "";
      switch (e.code) {
        case "email-already-in-use":
          reason = "email address already exists in the system";
          break;
      }
      throw ServerException(reason: reason);
    }
  }

  @override
  FutureResult<dynamic> updateTurbine({
    int turbineId = 0,
    String customName = "",
    Position position = const Position(),
  }) async {
    try {
      await _turbines.doc(turbineId.toString()).update({
        "custom_name": customName,
        "latitude": position.latitude,
        "longitude": position.longitude,
      });
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
}