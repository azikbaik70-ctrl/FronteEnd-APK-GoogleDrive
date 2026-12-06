import 'package:flutter/material.dart';

import 'package:apk_pertama/RegisterGoogle.dart';

bool _isLoading = false;



class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;





  const PasswordField({
    Key? key,
    required this.controller,
    this.labelText = 'Password',
    this.validator, required InputDecoration decoration,
})  : super(key: key);

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isObscure = true;



  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      // Mengatur apakah teks disembunyikan atau ditampilkan
      obscureText: _isObscure,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.labelText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        // Ikon mata di dalam kotak input sebelah kanan
        suffixIcon: IconButton(
          icon: Icon(
            // Jika tersembunyi tampilkan mata terbuka, jika terlihat tampilkan mata dicoret
            _isObscure ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            // Ubah status saat ikon diklik
            setState(() {
              _isObscure = !_isObscure;
            });
          },
        ),
      ),
    );
  }
}

class registerPage extends StatefulWidget{
  const registerPage({super.key});

  @override
 State<registerPage> createState() => _registerPageState();
}

bool _ifsLoading = false;
 class _registerPageState extends State<registerPage> {
    final TextEditingController  _usernameController = TextEditingController();
    final TextEditingController  _passwordController = TextEditingController();
    final TextEditingController  _emailController= TextEditingController();

    void handleGoogleRegister() async {
      setState(() => _ifsLoading = true);
      final result = await GoogleAuthService.signInWithGoogle();
      setState(() => _ifsLoading = false);

      if (!mounted) return;

      if (result.isSuccess) {
        final namaUser = result.userData?['user']?['nama'] ?? 'User';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Akun Anda telah di buat, $namaUser!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }



    @override

    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Register'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child:Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  hintText: 'Masukan username',
                  border: OutlineInputBorder()
                ),
              ),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                   border: OutlineInputBorder()
                ),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _passwordController,
                  decoration:  const InputDecoration(
                  labelText: 'Password',
                  hintText: 'Masukan Password',
                  border: OutlineInputBorder(

                  )
                  )

              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null :  handleGoogleRegister,
                  icon: _isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                  label: Text(
                    _isLoading ? "Memproses..." : "Masuk dengan Google",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    String username = _usernameController.text;
                    String password = _passwordController.text;
                    String email = _emailController.text;
                    print('Username: $username, Passwrod: $password, email:$email');
                    Navigator.pop(context);
                  },
                  child: const Text('register')
                ),
              )
            ],
          ),
        ),
      );
    
    }
  
  }

