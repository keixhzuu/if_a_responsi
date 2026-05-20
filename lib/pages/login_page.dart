import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});
  final AppController controller = Get.put(AppController());
  final TextEditingController userCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("LOGIN", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), // [cite: 3]
            TextField(controller: userCtrl, decoration: InputDecoration(labelText: "Username")),
            TextField(controller: passCtrl, decoration: InputDecoration(labelText: "Password"), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => controller.login(userCtrl.text, passCtrl.text),
              child: Text("Login"),
            )
          ],
        ),
      ),
    );
  }
}