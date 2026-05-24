import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_authh/services/auth_service.dart';
import 'package:flutter/material.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final TextEditingController _emailcontroller = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  String errorMessage = ' ';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailcontroller.text = authService.value.currentUser?.email ?? '';
  }

  void changePassword() async {
    setState(() {
      errorMessage = ' ';
      isLoading = true;
    });

    try {
      await authService.value.resetPasswordFromCurrentPassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
        email: _emailcontroller.text,
      );
      if (!mounted) return;
      showSnackbar(success: true);
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'Re-enter your details';
      });
      showSnackbar(success: false);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showSnackbar({bool success = true}) {
    final message = success ? 'Successfully changed password' : 'Try again';
    final backgroundColor = success ? Colors.lightGreenAccent : Colors.red;
    final textColor = success ? Colors.black : Colors.white;
    ScaffoldMessenger.of(context).clearMaterialBanners();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        content: Text(message, style: TextStyle(color: textColor)),
        showCloseIcon: true,
      ),
    );
  }

  @override
  void dispose() {
    _emailcontroller.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            SizedBox(height: 60),
            Text(
              'Change Password',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 100),

            TextFormField(
              controller: _emailcontroller,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Email',
              ),
              keyboardType: TextInputType.emailAddress,
              style: TextStyle(color: Colors.white),
            ),

            SizedBox(height: 15),

            TextFormField(
              controller: _currentPasswordController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Current Password',
              ),
              obscureText: true,
              style: TextStyle(color: Colors.white),
            ),

            SizedBox(height: 15),

            TextFormField(
              controller: _newPasswordController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'New Password',
              ),
              obscureText: true,
              style: TextStyle(color: Colors.white),
            ),

            SizedBox(height: 10),
            Text(errorMessage, style: TextStyle(color: Colors.red)),

            SizedBox(height: 40),

            GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      return changePassword();
                    },
              child: Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Colors.green,
                ),

                child: Center(
                  child: isLoading
                      ? SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text('CHANGE PASSWORD'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
