import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as model;
import '../features/user/domain/usecases/create_admin_usecase.dart';
import '../core/di/injection_container.dart';
import '../features/appointment/presentation/user_appointment_view_model.dart';

class AuthProvider with ChangeNotifier {
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final CreateAdminUseCase _createAdminUseCase;

  model.User? _currentUser;
  bool _isLoggedIn = false;

  model.User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  AuthProvider(this._createAdminUseCase) {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(firebase_auth.User? firebaseUser) {
    if (firebaseUser != null) {
      _loadUserData(firebaseUser.uid);
    } else {
      _currentUser = null;
      _isLoggedIn = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserData(String uid) async {
    try {
      print('AuthProvider: Loading user data for UID: $uid');

      // First check admins collection
      DocumentSnapshot adminDoc = await _firestore.collection('admins').doc(uid).get();
      if (adminDoc.exists) {
        print('AuthProvider: Admin document exists: ${adminDoc.data()}');
        _currentUser = model.User.fromJson(adminDoc.data() as Map<String, dynamic>);
        _isLoggedIn = true;
      } else {
        // Then check users collection
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
        if (userDoc.exists) {
          print('AuthProvider: User document exists: ${userDoc.data()}');
          _currentUser = model.User.fromJson(userDoc.data() as Map<String, dynamic>);
          _isLoggedIn = true;

          // Start real-time appointment listeners for customers
          if (!_currentUser!.isAdmin) {
            print('AuthProvider: Starting real-time appointment listeners for customer: $uid');
            final userAppointmentViewModel = getIt<UserAppointmentViewModel>();
            userAppointmentViewModel.startListeningToAppointments(uid);
          }
        } else {
          print('AuthProvider: User document does not exist in either collection');
          // For demo admin account, create document if not exists
          final firebaseUser = _firebaseAuth.currentUser;
          if (firebaseUser?.email == 'admin@salon.com') {
            print('AuthProvider: Creating demo admin user');
            _currentUser = model.User(
              id: uid,
              name: 'Admin User',
              email: firebaseUser!.email!,
              phone: '',
              isAdmin: true,
            );
            await _createAdminUseCase.execute(_currentUser!);
            print('AuthProvider: Demo admin user created');
            _isLoggedIn = true;
          } else {
            // For regular customers, create a minimal user object from Firebase Auth
            print('AuthProvider: Creating customer user from Firebase Auth');
            _currentUser = model.User(
              id: uid,
              name: firebaseUser?.displayName ?? 'Customer',
              email: firebaseUser?.email ?? '',
              phone: '',
              isAdmin: false,
            );
            // Store customer in Firestore
            await _firestore.collection('users').doc(uid).set(_currentUser!.toJson());
            _isLoggedIn = true;

            // Start real-time appointment listeners for new customers
            print('AuthProvider: Starting real-time appointment listeners for new customer: $uid');
            final userAppointmentViewModel = getIt<UserAppointmentViewModel>();
            userAppointmentViewModel.startListeningToAppointments(uid);
          }
        }
      }
    } catch (e) {
      print('AuthProvider: Error loading user data: $e');
      // Handle error
    }
    notifyListeners();
  }

  Future<void> login(String email, String password, {bool isAdmin = false}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // User data will be loaded via auth state listener
    } catch (e) {
      throw e;
    }
  }

  Future<void> signUp(String name, String email, String phone, String password, {bool isAdmin = false}) async {
    try {
      print('AuthProvider: Starting signUp for email: $email, isAdmin: $isAdmin');
      firebase_auth.UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('AuthProvider: Firebase Auth user created with UID: ${userCredential.user!.uid}');

      // Create user document in Firestore
      model.User newUser = model.User(
        id: userCredential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        isAdmin: isAdmin,
      );

      if (isAdmin) {
        print('AuthProvider: Creating admin user document in Firestore: ${newUser.toJson()}');
        await _createAdminUseCase.execute(newUser);
        print('AuthProvider: Admin user document created successfully');
      } else {
        print('AuthProvider: Creating customer user document in Firestore: ${newUser.toJson()}');
        await _firestore.collection('users').doc(newUser.id).set(newUser.toJson());
        print('AuthProvider: Customer user document created successfully');
      }
      // User data will be loaded via auth state listener
    } catch (e) {
      print('AuthProvider: Error in signUp: $e');
      throw e;
    }
  }

  Future<void> logout() async {
    // Stop real-time listeners before logging out
    if (_currentUser != null && !_currentUser!.isAdmin) {
      print('AuthProvider: Stopping real-time appointment listeners for customer: ${_currentUser!.id}');
      final userAppointmentViewModel = getIt<UserAppointmentViewModel>();
      userAppointmentViewModel.stopListening();
    }

    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    // Immediately update the state
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// Update the in-memory current user and notify listeners.
  /// This does not modify Firestore — callers should persist first.
  void setCurrentUser(model.User user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      firebase_auth.UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

      // Check if user exists in Firestore, if not create
      DocumentSnapshot adminDoc = await _firestore.collection('admins').doc(userCredential.user!.uid).get();
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      if (!adminDoc.exists && !userDoc.exists) {
        model.User newUser = model.User(
          id: userCredential.user!.uid,
          name: userCredential.user!.displayName ?? 'User',
          email: userCredential.user!.email ?? '',
          phone: '',
          isAdmin: false,
        );
        await _firestore.collection('users').doc(newUser.id).set(newUser.toJson());
      }
      // User data will be loaded via auth state listener
    } catch (e) {
      throw e;
    }
  }
}