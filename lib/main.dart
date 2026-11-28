import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Fichier généré automatiquement par flutterfire configure
 
void main() async {
  // Obligatoire en Flutter avant d'exécuter du code asynchrone dans le main()
  WidgetsFlutterBinding.ensureInitialized();
 
  // ==========================================
  // INITIALISATION AVEC FIREBASE :
  // ==========================================
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
 
  // ==========================================
  // ANALOGIE : COMMENT C'ÉTAIT AVEC SUPABASE :
  // ==========================================
  // await Supabase.initialize(
  //   url: 'https://votre-projet.supabase.co',
  //   anonKey: 'votre-cle-anon',
  // );
 
  runApp(const MaterialApp(
    title: "WindEnergy",
    home: Scaffold(
      body: Center(
        child: Text("WindEnergy connecté à Firebase avec succès !"),
      ),
    ),
  ));
}