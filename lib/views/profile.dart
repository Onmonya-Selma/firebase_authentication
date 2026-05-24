import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_authh/services/auth_service.dart';
import 'package:firebase_authh/views/change_password.dart';
import 'package:firebase_authh/views/change_userame.dart';
import 'package:firebase_authh/views/delete_account.dart';
import 'package:firebase_authh/views/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool isUploading = false;
  String? errorMessage;

  Future<void> logOut() async {
    try {
      await authService.value.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SignIn()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = e.message);
    }
  }

  Future<void> uploadProfileImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (image == null) return;

    setState(() {
      errorMessage = null;
      isUploading = true;
    });

    try {
      await authService.value.uploadProfileImage(image);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile photo updated')));
    } on FirebaseException catch (e) {
      setState(() => errorMessage = e.message ?? 'Could not upload image');
    } finally {
      if (mounted) {
        setState(() => isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = authService.value.currentUser;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            SizedBox(height: 40),
            Text(
              'MY PROFILE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),
            GestureDetector(
              onTap: isUploading ? null : uploadProfileImage,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: Colors.green,
                    backgroundImage: user?.photoURL == null
                        ? null
                        : NetworkImage(user!.photoURL!),
                    child: user?.photoURL == null
                        ? Icon(Icons.person, color: Colors.white, size: 58)
                        : null,
                  ),
                  if (isUploading)
                    CircularProgressIndicator(color: Colors.white),
                ],
              ),
            ),

            SizedBox(height: 12),
            Text(
              user?.displayName?.isNotEmpty == true
                  ? user!.displayName!
                  : 'No username yet',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(user?.email ?? '', style: TextStyle(color: Colors.white70)),
            if (errorMessage != null) ...[
              SizedBox(height: 8),
              Text(errorMessage!, style: TextStyle(color: Colors.red)),
            ],

            Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),

            ProfileSettings(
              title: 'Update Username',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChangeUsername()),
              ).then((_) => setState(() {})),
            ),
            ProfileSettings(
              title: 'Change password',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChangePassword()),
              ),
            ),
            ProfileSettings(
              title: 'Delete my account',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DeleteAccount()),
              ),
            ),
            ProfileSettings(title: 'LOG OUT', onTap: logOut),
          ],
        ),
      ),
    );
  }
}

class ProfileSettings extends StatelessWidget {
  const ProfileSettings({super.key, required this.title, this.onTap});

  final String title;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(title, style: TextStyle(color: Colors.white)),

      trailing: Icon(Icons.arrow_forward_ios),
    );
  }
}
