import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  final String token;
  final String currentName;
  final String currentBio;
  final String currentAbsen;
  final String currentKelas;
  final String? currentAvatarUrl;

  const EditProfilePage({
    super.key,
    required this.token,
    required this.currentName,
    required this.currentBio,
    required this.currentAbsen,
    required this.currentKelas,
    this.currentAvatarUrl,
});
@override
  State<EditProfilePage> createState() => _EditProfilePageState();
}
class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _absenController;
  late TextEditingController _kelasController;
  File? _selectedImage;
  String? _selectedkelas;
  String? _selectedabsen;

  final List<String> _opsiKelas = [
    '7A', '7B', '7C', '7D',
    '8A', '8B', '8C', '8D',
    '9A', '9B', '9C', '9D'
  ];


  final List<String> _opsiAbsen = List.generate(32, (index) => '${index + 1}');
  bool _isLoading = false;
  final String baseUrl = 'http://10.0.2.2:8000/api/profile/update';


  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _bioController = TextEditingController(text: widget.currentBio);
    _absenController = TextEditingController(text: widget.currentAbsen);
    _kelasController = TextEditingController(text: widget.currentKelas);
    _selectedkelas = _opsiKelas.contains(widget.currentKelas)
        ? widget.currentKelas
        : null;
    _selectedabsen = _opsiAbsen.contains(widget.currentAbsen)
        ? widget.currentAbsen
        : null;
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
        Uri.parse(baseUrl),
      );


      request.headers['Authorization'] = 'Bearer ${widget.token}';
      request.headers['Accept'] = 'application/json';

      request.fields['name'] = _nameController.text;
      request.fields['bio'] = _bioController.text;
      if (_selectedkelas != null) {
        request.fields['kelas'] = _selectedkelas!;
      }

      if (_selectedabsen != null) {
        request.fields['absen'] = _selectedabsen!;
      }

      if (_selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath('avatar', _selectedImage!.path),
        );
      }
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message'] ?? 'Profil ditolak karena konten tidak pantas.',
            ),
          ),
        );
        return;
      }

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil di perbarui!')),
          );
          Navigator.pop(context, responseData['data']);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(
                'Gagal memperbarui profil (${response.statusCode})')),
          );
        }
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
                      backgroundImage: _selectedImage != null
                          ? FileImage(_selectedImage!) as ImageProvider
                          : (widget.currentAvatarUrl != null &&
                          widget.currentAvatarUrl!.isNotEmpty
                          ? NetworkImage(widget.currentAvatarUrl!)
                          : null),
                      child: (_selectedImage == null &&
                          (widget.currentAvatarUrl == null ||
                              widget.currentAvatarUrl!.isEmpty))
                          ? const Icon(
                          Icons.person, size: 60, color: Colors.grey)
                          : null,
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

            DropdownButtonFormField<String>(
              value: _opsiKelas.contains(_selectedkelas)
                  ? _selectedkelas
                  : null,
              hint: const Text('Pilih Kelas Anda'),
              decoration: const InputDecoration(
                labelText: 'Kelas',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.class_),
              ),
              items: _opsiKelas.map((String kelas) {
                return DropdownMenuItem<String>(
                  value: kelas,
                  child: Text(kelas),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedkelas = newValue;
                });
              },
            ),

            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _opsiAbsen.contains(_selectedabsen)
                  ? _selectedabsen
                  : null,
              hint: const Text('Pilih Absen Anda'),
              decoration: const InputDecoration(
                labelText: 'Absen',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.touch_app_rounded),
              ),
              items: _opsiAbsen.map((String absen) {
                return DropdownMenuItem<String>(
                  value: absen,
                  child: Text(absen),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedabsen = newValue;
                });
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _updateProfile,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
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
Widget buildRiwayatProfil(List<dynamic> logs) {
  if (logs.isEmpty) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Text('Belum ada riwayat perubahan profil.', style: TextStyle(color: Colors.grey)),
    );
  }

  return ListView.separated(
    shrinkWrap: true, // Agar aman ditaruh di dalam SingleChildScrollView
    physics: const NeverScrollableScrollPhysics(),
    itemCount: logs.length,
    separatorBuilder: (context, index) => const Divider(height: 1),
    itemBuilder: (context, index) {
      final log = logs[index];
      return ListTile(
        leading: const Icon(Icons.history, color: Colors.blue),
        title: Text(
          log['keterangan'], // Contoh: "Memilih kelas 8C"
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          log['created_at'].toString().substring(0, 16).replaceAll('T', ' '), // Tanggal & jam
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    },
  );
}