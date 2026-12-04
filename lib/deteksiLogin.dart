import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PasswordApiPage extends StatefulWidget {
  const PasswordApiPage({super.key});
  @override
  State<PasswordApiPage> createState() => _PasswordApiPageState();
}
class _PasswordApiPageState extends State<PasswordApiPage> {
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _serverErrorText;
  bool _isLoading = false;

  Future<void> _submitPassword() async {
    setState(() {
      _isLoading = true;
      _serverErrorText = null;
    });
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8080/api/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'password': _passwordController.text,
        'username' : _usernameController.text,
        'email' : _emailController.text,
      }),
    );
    final data = jsonDecode(response.body);

    setState(() {
      _isLoading = false;
      if (response.statusCode == 422) {
        _serverErrorText = data['message'];
      } else if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'])),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                errorText: _serverErrorText,
                // Tampilkan error dari Laravel di sini
                errorMaxLines: 2,

              ),
              onChanged: (_) {
                if (_serverErrorText != null) {
                  setState(() => _serverErrorText = null);
                }
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _usernameController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                errorText: _serverErrorText,
                errorMaxLines: 2,
              ),
            ),
             const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitPassword,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Simpan Password"),
            )
          ],
        ),
      ),
    );
  }
}







