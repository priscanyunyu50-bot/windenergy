import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:windenergy/utils/exceptions.dart';
import 'package:windenergy/utils/result.dart';

@override
FutureResult<String> signIn({String email = "", String password = ""}) async {
  try {
    final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    // userCredential.user!.uid est l'identifiant unique équivalent à user.id de Supabase
    return Success<String>(value: userCredential.user!.uid);
  } on FirebaseAuthException catch (e) {
    String reason = "Échec de connexion";
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        reason = "invalid credentials";
        break;
      case 'user-disabled':
        reason = "Compte technicien désactivé";
        break;
    }
    throw ServerException(reason: reason);
  } catch (e) {
    throw ServerException(reason: "an error occurred on the server");
  }
}
@override
FutureResult<String> signUp({
  String fullName = "",
  String email = "",
  String password = "",
}) async {
  try {
    // 1. Création du compte d'authentification
    final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
 
    final userId = userCredential.user!.uid;
 
    // 2. Mise à jour du profil (displayName)
    await userCredential.user!.updateDisplayName(fullName);
 
    // 3. Création du document profil dans Firestore (analogue au trigger SQL de Supabase)
    await FirebaseFirestore.instance.collection("profiles").doc(userId).set({
      "id": userId,
      "email": email,
      "full_name": fullName,
      "created_at": FieldValue.serverTimestamp(),
    });
 
    return Success<String>(value: userId);
  } on FirebaseAuthException catch (e) {
    String reason = "";
    switch (e.code) {
      case 'email-already-in-use':
        reason = "email address already exists in the system";
        break;
      case 'weak-password':
        reason = "Le mot de passe est trop faible";
        break;
    }
    throw ServerException(reason: reason);
  } catch (e) {
    throw ServerException(reason: "an error occurred on the server");
  }
}

@override
FutureResult<dynamic> signOut() async {
  try {
    await FirebaseAuth.instance.signOut();
    return Success();
  } catch (e) {
    throw ServerException(reason: "");
  }
}