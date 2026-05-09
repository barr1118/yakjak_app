import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

late final AuthService authService;
late final FirestoreService firestoreService;

final ValueNotifier<String> appLanguage = ValueNotifier<String>('en');
