import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<UserModel?> get authStateChanges;
  Future<UserModel?> getCurrentUser();
  Future<UserModel> signInWithEmailAndPassword(String email, String password);
  Future<UserModel> signUpWithEmailAndPassword(String name, String email, String password);
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth? firebaseAuth;
  final FirebaseFirestore? firestore;

  // In-memory fallback state if Firebase credentials are pending
  UserModel? _mockCurrentUser;
  final _mockAuthStateController = StreamController<UserModel?>.broadcast();
  final Map<String, UserModel> _mockUsers = {
    'alex.hunter@gigworker.com': UserModel(
      id: 'gig-worker-demo-id',
      name: 'Alex Hunter',
      email: 'alex.hunter@gigworker.com',
      createdAt: DateTime(2026, 1, 1),
    ),
  };

  AuthRemoteDataSourceImpl({
    this.firebaseAuth,
    this.firestore,
  });

  bool get _isFirebaseAvailable {
    try {
      if (firebaseAuth == null || firebaseAuth!.app.name.isEmpty) {
        return false;
      }
      final apiKey = firebaseAuth!.app.options.apiKey;
      final projectId = firebaseAuth!.app.options.projectId;
      if (apiKey.isEmpty ||
          apiKey.contains('Demo') ||
          apiKey.contains('abcdef') ||
          projectId.contains('whatbytes') ||
          projectId.isEmpty) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<UserModel?> get authStateChanges async* {
    if (_isFirebaseAvailable) {
      yield* firebaseAuth!.authStateChanges().asyncMap((firebaseUser) async {
        if (firebaseUser == null) return null;
        return _fetchUserData(firebaseUser);
      });
    } else {
      yield _mockCurrentUser;
      yield* _mockAuthStateController.stream;
    }
  }

  Future<UserModel> _fetchUserData(User firebaseUser) async {
    try {
      final doc = await firestore!
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, firebaseUser.uid);
      }
    } catch (_) {
      // Fallback to Firebase user profile info
    }

    return UserModel(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? (firebaseUser.email?.split('@').first ?? 'Gig Worker'),
      email: firebaseUser.email ?? '',
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    if (_isFirebaseAvailable) {
      final user = firebaseAuth!.currentUser;
      if (user == null) return null;
      return _fetchUserData(user);
    } else {
      return _mockCurrentUser;
    }
  }

  @override
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    if (_isFirebaseAvailable) {
      try {
        final credential = await firebaseAuth!.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

        if (credential.user == null) {
          throw AuthException('Failed to sign in. Please try again.');
        }

        return await _fetchUserData(credential.user!);
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseAuthError(e));
      } catch (e) {
        throw AuthException(e.toString());
      }
    } else {
      // Mock Fallback
      await Future.delayed(const Duration(milliseconds: 300));
      if (password.length < 6) {
        throw AuthException('Password must be at least 6 characters.');
      }
      final cleanEmail = email.trim().toLowerCase();
      if (_mockUsers.containsKey(cleanEmail)) {
        _mockCurrentUser = _mockUsers[cleanEmail]!;
      } else {
        final namePart = cleanEmail.split('@').first;
        final formattedName = namePart.isNotEmpty
            ? namePart[0].toUpperCase() + namePart.substring(1)
            : 'Alex Hunter';
        _mockCurrentUser = UserModel(
          id: 'gig-worker-demo-id',
          name: formattedName,
          email: cleanEmail,
          createdAt: DateTime.now(),
        );
        _mockUsers[cleanEmail] = _mockCurrentUser!;
      }
      _mockAuthStateController.add(_mockCurrentUser);
      return _mockCurrentUser!;
    }
  }

  @override
  Future<UserModel> signUpWithEmailAndPassword(
    String name,
    String email,
    String password,
  ) async {
    if (_isFirebaseAvailable) {
      try {
        final credential = await firebaseAuth!.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );

        final user = credential.user;
        if (user == null) {
          throw AuthException('Failed to create account.');
        }

        await user.updateDisplayName(name.trim());

        final newUser = UserModel(
          id: user.uid,
          name: name.trim(),
          email: email.trim(),
          createdAt: DateTime.now(),
        );

        // Save to Firestore users collection
        await firestore!
            .collection('users')
            .doc(user.uid)
            .set(newUser.toMap());

        return newUser;
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseAuthError(e));
      } catch (e) {
        throw AuthException(e.toString());
      }
    } else {
      // Mock Fallback
      await Future.delayed(const Duration(milliseconds: 300));
      if (password.length < 6) {
        throw AuthException('Password must be at least 6 characters.');
      }
      final cleanEmail = email.trim().toLowerCase();
      final cleanName = name.trim().isNotEmpty
          ? name.trim()
          : (cleanEmail.split('@').first.isNotEmpty
              ? cleanEmail.split('@').first[0].toUpperCase() +
                  cleanEmail.split('@').first.substring(1)
              : 'Alex Hunter');

      _mockCurrentUser = UserModel(
        id: 'gig-worker-demo-id',
        name: cleanName,
        email: cleanEmail,
        createdAt: DateTime.now(),
      );
      _mockUsers[cleanEmail] = _mockCurrentUser!;
      _mockAuthStateController.add(_mockCurrentUser);
      return _mockCurrentUser!;
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (_isFirebaseAvailable) {
      try {
        await firebaseAuth!.sendPasswordResetEmail(email: email.trim());
      } on FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseAuthError(e));
      } catch (e) {
        throw AuthException(e.toString());
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  Future<void> signOut() async {
    if (_isFirebaseAvailable) {
      try {
        await firebaseAuth!.signOut();
      } catch (e) {
        throw AuthException('Failed to sign out: ${e.toString()}');
      }
    } else {
      _mockCurrentUser = null;
      _mockAuthStateController.add(null);
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please verify and try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'weak-password':
        return 'The password is too weak. Must be at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again after a few minutes.';
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet connection.';
      default:
        return e.message ?? 'An unexpected authentication error occurred.';
    }
  }
}
