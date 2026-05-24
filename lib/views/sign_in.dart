import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_authh/services/auth_service.dart';
import 'package:firebase_authh/views/profile.dart';
import 'package:firebase_authh/views/register.dart';
import 'package:firebase_authh/views/reset_password.dart';
import 'package:flutter/material.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController _emailcontroller = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String errorMessage = ' ';
  bool isLoading = false;

  void signIn() async {
    setState(() {
      errorMessage = ' ';
      isLoading = true;
    });

    try {
      await authService.value.signIn(
        email: _emailcontroller.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Profile()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message ?? 'There is an error';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordController.dispose();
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
              'SIGN IN',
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
              style: TextStyle(color: Colors.white),
              cursorColor: Colors.white,
            ),

            SizedBox(height: 15),

            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Password',
              ),
              obscureText: true,
              style: TextStyle(color: Colors.white),
              cursorColor: Colors.white,
            ),

            SizedBox(height: 10),

            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ResetPassword()),
              ),
              child: Text(
                'Forgot Password',
                style: TextStyle(color: Colors.green),
              ),
            ),

            SizedBox(height: 28),
            Text(errorMessage, style: TextStyle(color: Colors.red)),
            SizedBox(height: 12),

            GestureDetector(
              onTap: isLoading
                  ? null
                  : () {
                      return signIn();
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
                      : Text('SIGN IN'),
                ),
              ),
            ),

            SizedBox(height: 18),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Register()),
              ),
              child: Text(
                'Create an account',
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
