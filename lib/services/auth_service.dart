import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sangsolidaire/models/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<AppUser?> get user {
    return _auth.authStateChanges().asyncMap((User? firebaseUser) async {
      if (firebaseUser == null) return null;
      
      try {
        DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();
        
        if (doc.exists) {
          return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, firebaseUser.uid);
        }
        return null;
      } catch (e) {
        return null;
      }
    });
  }

  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    // Retourne un utilisateur minimal, le profil complet sera chargé depuis Firestore
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      fullName: user.displayName ?? '',
      role: 'donor',
      phoneNumber: user.phoneNumber ?? '',
      photoURL: user.photoURL,
      createdAt: DateTime.now(),
    );
  }

  Future<AppUser?> registerWithEmail(String email, String password, Map<String, dynamic> userData) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      
      if (user != null) {
        // Mettre à jour le profil Firebase Auth
        await user.updateDisplayName(userData['fullName']);
        
        // Créer le document utilisateur dans Firestore
        final appUser = AppUser(
          uid: user.uid,
          email: email,
          fullName: userData['fullName'] ?? '',
          role: userData['role'] ?? 'donor',
          phoneNumber: userData['phoneNumber'] ?? '',
          photoURL: null,
          createdAt: DateTime.now(),
        );
        
        await _firestore.collection('users').doc(user.uid).set(appUser.toFirestore());
        
        // Si le rôle est donor, créer aussi dans la collection donors
        if (appUser.role == 'donor') {
          await _firestore.collection('donors').doc(user.uid).set({
            'uid': user.uid,
            'fullName': appUser.fullName,
            'bloodGroup': userData['bloodGroup'] ?? '',
            'phoneNumber': appUser.phoneNumber,
            'latitude': 0.0,
            'longitude': 0.0,
            'isAvailable': true,
            'donationCount': 0,
            'points': 0,
            'badges': [],
            'lastDonationDate': DateTime.now(),
            'createdAt': DateTime.now(),
            'address': userData['address'] ?? '',
          });
        }
        
        return appUser;
      }
      return null;
    } catch (e) {
      print('❌ Erreur inscription: $e');
      return null;
    }
  }

  Future<AppUser?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      if (user == null) return null;
      
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();
      
      if (doc.exists) {
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, user.uid);
      }
      return null;
    } catch (e) {
      print('❌ Erreur connexion: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<AppUser?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, uid);
      }
      return null;
    } catch (e) {
      print('❌ Erreur récupération profil: $e');
      return null;
    }
  }
}