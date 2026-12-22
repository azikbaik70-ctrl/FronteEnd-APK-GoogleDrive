
import 'dart:io';
import 'package:apk_pertama/gemini_api.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;


class UploadTugas extends StatefulWidget {
  final String? kelasDariProfil;
  final int? absenDariProfil;
  const UploadTugas({
    super.key,
    this.kelasDariProfil,
    this.absenDariProfil,
});

  @override
   State<UploadTugas> createState() => UploadTugasState();
}
class UploadTugasState extends State<UploadTugas> {

  String? selectedKelas;
  int? selectedAbsen;

  final List<String> daftarKelas = [
    '8A',
    '8B',
    '8C',
    '8D',
    '8E',
    '8F',
    '8G',
    '8H'
  ];
  final List<int> daftarAbsen = List.generate(32, (index) => index + 1);

  @override
  void initState() {
    super.initState();
    selectedKelas = widget.kelasDariProfil;
    selectedAbsen = widget.absenDariProfil;
  }

  @override
  Widget build(BuildContext context) {
    bool isProfileLengkap = widget.kelasDariProfil != null &&
        widget.absenDariProfil != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isProfileLengkap
              ? 'Data otomatis terisi dari profil(ubah jika tidak sesuai):'
              : 'Lengkapi Kelas & Absen sekali ini(akan tersimpan otomatis):',
          style: TextStyle(
            fontSize: 13,
            color: isProfileLengkap ? Colors.grey[700] : Colors.orange[800],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value:  daftarKelas.contains(selectedKelas) ? selectedKelas : null,
                hint: const Text('Pilih Kelas'),
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: daftarKelas.map((k) =>
                    DropdownMenuItem(value: k, child: Text(k))).toList(),
                onChanged: (val) => setState(() => selectedKelas = val),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: daftarAbsen.contains(selectedAbsen) ? selectedAbsen : null,
                hint: const Text('pilih Absen'),
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: daftarAbsen
                    .map((a) =>
                    DropdownMenuItem(value: a, child: Text('Absen $a')))
                    .toList(),
                onChanged: (val) => setState(() => selectedAbsen = val),
              ),
            )
          ],
        )
      ],
    );
  }


  Future<void> uploadTugas({
    required String token,
    required int tugasId,
    required File fileTugas,
  }) async {
    var uri = Uri.parse('http://10.0.2.2:8000/api'); // Sesuaikan URL API
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    request.fields['tugas_id'] = tugasId.toString();

    // Kirim file dengan nama aslinya, nanti Laravel yang otomatis rename
    request.files.add(
      await http.MultipartFile.fromPath('file_tugas', fileTugas.path),
    );

    var response = await request.send();
    if (response.statusCode == 200) {
      print('Berhasil upload dan rename otomatis!');
    } else {
      print('Gagal upload: ${response.statusCode}');
    }
  }

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> ambilFotoTugas(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  void tampilkanPilihanSumber() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext bc) {
        return SafeArea(
            child: Wrap(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Pilih Sumber Foto Tugas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.photo_camera, color: Colors.blue),
                  title: Text('Kamera'),
                  onTap: () {
                    Navigator.of(context).pop();
                    ambilFotoTugas(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: Colors.blue),
                  title: Text('Galeri'),
                  onTap: () {
                    Navigator.of(context).pop();
                    ambilFotoTugas(ImageSource.gallery);
                  },
                ),
              ],
            )
        );
      },
    );



    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: Text('Upload Tugas')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _imageFile != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                    _imageFile!, height: 250, width: 250, fit: BoxFit.cover),
              )
                  : Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.image, size: 80, color: Colors.grey),
              ),
              SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: tampilkanPilihanSumber,
                icon: Icon(Icons.add_a_photo),
                label: Text('Pilih Foto Tugas'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}

