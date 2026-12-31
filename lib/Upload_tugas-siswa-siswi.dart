import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class UploadTugas extends StatefulWidget {
  final String token;
  final int tugasId;
  final String? kelasDariProfil;
  final int? absenDariProfil;

  const UploadTugas({
    super.key,
    required this.token,
    required this.tugasId,
    this.kelasDariProfil,
    this.absenDariProfil,
  });

  @override
  State<UploadTugas> createState() => UploadTugasState();
}

class UploadTugasState extends State<UploadTugas> {
  String? selectedKelas;
  int? selectedAbsen;
  File? _imageFile;
  bool _sedangMengirim = false;

  final ImagePicker _picker = ImagePicker();
  final List<String> daftarKelas = const [
    '8A', '8B', '8C', '8D', '8E', '8F', '8G', '8H',
  ];
  final List<int> daftarAbsen = List.generate(32, (index) => index + 1);

  @override
  void initState() {
    super.initState();
    selectedKelas = widget.kelasDariProfil;
    selectedAbsen = widget.absenDariProfil;
  }

  Future<void> ambilFotoTugas(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  void tampilkanPilihanSumber() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Pilih Sumber Foto Tugas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.blue),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.of(context).pop();
                  ambilFotoTugas(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.of(context).pop();
                  ambilFotoTugas(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> kirimTugas() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih foto tugas terlebih dahulu')),
      );
      return;
    }

    if (selectedKelas == null || selectedAbsen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kelas dan nomor absen terlebih dahulu')),
      );
      return;
    }

    setState(() => _sedangMengirim = true);

    try {
      final uri = Uri.parse('http://10.0.2.2:8000/api/Pengumpulan');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Bearer ${widget.token}';
      request.headers['Accept'] = 'application/json';
      request.fields['tugas_id'] = widget.tugasId.toString();
      request.fields['kelas'] = selectedKelas!;
      request.fields['absen'] = selectedAbsen.toString();
      request.files.add(
        await http.MultipartFile.fromPath('file_tugas', _imageFile!.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic>? data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>?;
      } catch (_) {
        data = null;
      }

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data?['message']?.toString() ?? 'Tugas berhasil dikumpulkan'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data?['message']?.toString() ??
                  'Gagal mengirim tugas (${response.statusCode})',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim tugas: $e')),
      );
    } finally {
      if (mounted) setState(() => _sedangMengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isProfileLengkap = selectedKelas != null && selectedAbsen != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Upload Tugas')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isProfileLengkap
                  ? 'Data otomatis terisi dari profil (ubah jika tidak sesuai):'
                  : 'Lengkapi kelas dan nomor absen:',
              style: TextStyle(
                color: isProfileLengkap ? Colors.grey[700] : Colors.orange[800],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: daftarKelas.contains(selectedKelas)
                        ? selectedKelas
                        : null,
                    hint: const Text('Pilih Kelas'),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: daftarKelas
                        .map((kelas) => DropdownMenuItem(
                              value: kelas,
                              child: Text(kelas),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => selectedKelas = value),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: daftarAbsen.contains(selectedAbsen)
                        ? selectedAbsen
                        : null,
                    hint: const Text('Pilih Absen'),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: daftarAbsen
                        .map((absen) => DropdownMenuItem(
                              value: absen,
                              child: Text('Absen $absen'),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => selectedAbsen = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: _imageFile == null
                  ? Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.image, size: 80),
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _imageFile!,
                  height: 250,
                  width: 250,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _sedangMengirim ? null : tampilkanPilihanSumber,
              icon: const Icon(Icons.add_a_photo),
              label: const Text('Pilih Foto Tugas'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _sedangMengirim ? null : kirimTugas,
              icon: _sedangMengirim
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.upload),
              label: Text(_sedangMengirim ? 'Mengirim...' : 'Kirim Tugas'),
            ),
          ],
        ),
      ),
    );
  }
}
