import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_authh/services/auth_service.dart';
import 'package:flutter/material.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final TextEditingController _resetController = TextEditingController();
  String errorMessage = ' ';
  bool isLoading = false;

  void resetPassword() async {
    setState(() {
      errorMessage = ' ';
      isLoading = true;
    });

    try {
      await authService.value.resetPassword(email: _resetController.text);
      if (!mounted) return;
      showSnackBar();
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'Please re-check your email';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showSnackBar() {
    ScaffoldMessenger.of(context).clearMaterialBanners();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.lightGreenAccent,
        content: Text(
          'You have successfully reset your password',
          style: TextStyle(color: Colors.black),
        ),
        showCloseIcon: true,
      ),
    );
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(13.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                ),
              ],
            ),
            SizedBox(height: 50),

            Text(
              'Reset Password',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
                color: Colors.green,
              ),
            ),

            SizedBox(height: 40),

            TextFormField(
              controller: _resetController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Email',
              ),
              style: TextStyle(color: Colors.white),
              cursorColor: Colors.white,
            ),

            SizedBox(height: 10),
            Text(errorMessage, style: TextStyle(color: Colors.red)),

            SizedBox(height: 30),

            GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      return resetPassword();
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
                      : Text('Reset Password'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
