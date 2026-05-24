import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

ValueNotifier<AuthService> authService = ValueNotifier(AuthService());

class AuthService {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseStorage firebaseStorage = FirebaseStorage.instance;

  User? get currentUser => firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges();

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    return await firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    await firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> updateUsername({required String username}) async {
    final user = _requireUser();
    await user.updateDisplayName(username.trim());
    await user.reload();
  }

  Future<String> uploadProfileImage(XFile image) async {
    final user = _requireUser();
    final bytes = await image.readAsBytes();
    final contentType = image.mimeType ?? _contentTypeFor(image.name);
    final ref = firebaseStorage.ref('users/${user.uid}/profile-image');

    await ref.putData(bytes, SettableMetadata(contentType: contentType));

    final url = await ref.getDownloadURL();
    await user.updatePhotoURL(url);
    await user.reload();
    return url;
  }

  Future<void> deleteAccount({
    required String email,
    required String password,
  }) async {
    final user = _requireUser();
    AuthCredential credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
    await _deleteProfileImageIfItExists(user.uid);
    await user.delete();
    await firebaseAuth.signOut();
  }

  Future<void> resetPasswordFromCurrentPassword({
    required String currentPassword,
    required String newPassword,
    required String email,
  }) async {
    final user = _requireUser();
    AuthCredential credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  User _requireUser() {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Please sign in again before continuing.',
      );
    }
    return user;
  }

  String _contentTypeFor(String fileName) {
    final lowerName = fileName.toLowerCase();
    if (lowerName.endsWith('.png')) return 'image/png';
    if (lowerName.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _deleteProfileImageIfItExists(String uid) async {
    try {
      await firebaseStorage.ref('users/$uid/profile-image').delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        rethrow;
      }
    }
  }
}
