import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  final String token;
  final String currentName;
  final String currentBio;
  final String? currentAvatarUrl;

  const EditProfilePage({
    super.key,
    required this.token,
    required this.currentName,
    required this.currentBio,
    this.currentAvatarUrl,
});
@override
  State<EditProfilePage> createState() => _EditProfilePageState();
}
class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  File? _selectedImage;
  bool _isLoading = false;
  final String baseUrl = 'http://127.0.0.1:8000';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _bioController = TextEditingController(text: widget.currentBio);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('$baseUrl/profile/update'),
        );
        
        request.headers.addAll({
          'Authorization' : 'Bearer ${widget.token}',
          'Accept' : 'application/json',
        });
        request.fields['name'] = _nameController.text;
        request.fields['bio'] = _bioController.text;

        if (_selectedImage !=null) {
          request.files.add(
            await http.MultipartFile.fromPath('avatar', _selectedImage!.path),
          );
        }
        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200) {
          var responseData = json.decode(response.body);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profil berhasil di perbarui!')),
            );
            Navigator.pop(context, responseData['data']);
          }
        } else {
          throw Exception('Gagal memperbarui profil: ${response.body}');
        }
    } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Terjadi kesalahan: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text ('Mengubah profil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _selectedImage !=null
                      ? FileImage(_selectedImage!) as ImageProvider
                       : (widget.currentAvatarUrl != null
                        ? NetworkImage(widget.currentAvatarUrl!)
                        : const AssetImage('assets/default_avtar.png')),
                    ),
               Positioned(
                 bottom: 0,
                 right: 0,
                 child: IconButton(
                   onPressed: _pickImage,
                   icon: const Icon(Icons.camera_alt),
                   style: IconButton.styleFrom(
                     backgroundColor: Colors.blue,
                     foregroundColor: Colors.white
                   ),
                 ),
               ),
                  
                ],
              )
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                labelText: 'Keterangan / Jabatan (misal:ketua kelas)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: _isLoading ? null :  _updateProfile,
              style: ElevatedButton.styleFrom(
                padding:  const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
              ? const CircularProgressIndicator()
              : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}