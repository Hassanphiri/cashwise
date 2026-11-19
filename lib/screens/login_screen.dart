import 'package:flutter/material.dart';

import '../services/auth_service.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});


  @override
  State<LoginScreen> createState() => _LoginScreenState();
}


class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool loading = false;
  String? errorMessage;


  void login() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });


    try {
      await AuthService().signInWithEmail(emailController.text.trim(), passwordController.text.trim());
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } on Exception catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome Back', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('Login to continue'),
                const SizedBox(height: 30),


                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 15),
                TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                const SizedBox(height: 20),


                if (errorMessage != null) Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 10),


                ElevatedButton(onPressed: loading ? null : login, child: loading ? const CircularProgressIndicator() : const Text('Login')),
                const SizedBox(height: 15),


                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text("Don't have an account?"),
                  TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: const Text('Register'))
                ])
              ],
            ),
          ),
        ),
      ),
    );
  }
}