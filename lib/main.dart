import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCr1xjTre4oQcneyfuuHD1gKjNKVcwtGVM",
      authDomain: "uasmobile-7e011.firebaseapp.com",
      projectId: "uasmobile-7e011",
      storageBucket: "uasmobile-7e011.firebasestorage.app",
      messagingSenderId: "395048918723",
      appId: "1:395048918723:web:c69fd39ccfd7c5068bcc76",
    ),
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UAS Mobile Programming',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(), // Set halaman utama ke Halaman Login
      debugShowCheckedModeBanner: false,
    );
  }
}