import 'dart:ui';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:apk_pertama/streak_provider.dart';
import 'package:apk_pertama/tugas_siswa.dart';
import 'package:apk_pertama/Catatan_semua_mapel.dart';
import 'package:apk_pertama/materi_yang_dipelajarin.dart';
import 'package:apk_pertama/memasukan_tugas.dart';
import 'package:apk_pertama/Siswa_Siswi.dart';
import 'package:apk_pertama/guru.dart';
import 'package:apk_pertama/routers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:apk_pertama/streak_badge.dart';
import 'package:apk_pertama/edit_profile-page.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Info DotEnv: $e");
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => StreakProvider(),
      child: const MyApp(),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int indexMenu = 0;
  int indexSubMenu = 0;
  String pesan = 'Memuat...';
  final String baseUrl = 'http://10.0.2.2:8000/api';
  // Fungsi untuk mengambil data dari PHP XAMPP
  Future<void> ambilData() async {
    final url = Uri.parse('http://192.168.1');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          pesan = data['pesan'];
        });
      } else {
        setState(() {
          pesan = "Gagal memuat data dari server";
        });
      }
    } catch (e) {
      setState(() {
        pesan = "Error: $e";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(pesan)),
    );
  }
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi SMPN 1 BOGOR',
      initialRoute: AppRouters.login,
      routes: AppRouters.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}

class HalamanUtama extends StatefulWidget {
  final String token;

  const HalamanUtama({super.key, required this.token});


  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int indexMenu = 0;
  int indexSubMenu = 0;
  String userName = 'Memuat...';
  String userBio = '';
  String userAbsen = '';
  String userKelas = '';
  String? userAvatarUrl;

  final String baseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }
  Future<void> _fetchUserProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        setState(() {
          userName = data['name'] ?? '';
          userBio = data['bio'] ?? '';
          userAbsen = data['absen']?.toString() ?? '';
          userKelas = data['kelas']?.toString() ?? '';
          userAvatarUrl = data['avatar_url'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil profil: $e');
    }
  }

  Widget _dapatkanHalaman(int index) {
    switch (index) {
      case 0:
        return const gurukelas8c();
      case 1:
        return const CatatanSemuaMapel();
      case 2:
        return const materiYangDipelajarin();
      case 3:
        return TugasSiswa(
          token: widget.token,
          kelasDariProfil: userKelas.isEmpty ? null : userKelas,
          absenDariProfil:
              userAbsen.isEmpty ? null : int.tryParse(userAbsen),
        );
      case 4:
        return const SiswaSiswi();
      case 5:
        return const MemasukanTugas();
      default:
        return const gurukelas8c();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(

      appBar: AppBar(
        leadingWidth: 95.0,
      leading: const Padding(
        padding: EdgeInsets.only(left: 12.0),
        child: Center(child: Streakbadge()),
      ),
        title: const Text(
          'SMP Negeri 1 Bogor',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Edit Profil',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final updateData = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfilePage(
                    token: widget.token,
                    currentName: userName,
                    currentBio: userBio,
                    currentAbsen: userAbsen,
                    currentKelas: userKelas,
                    currentAvatarUrl: userAvatarUrl,
                  )
                )
              );
              if (updateData != null ) {
                setState(() {
                  userName = updateData['name'] ?? userName;
                  userBio = updateData['bio'] ?? userBio;
                  userAvatarUrl = updateData['avatar_url'] ?? userAvatarUrl;
                });
              }
            }
          )
        ],
        backgroundColor: Colors.purple.shade900,
        foregroundColor: Colors.white,
        elevation: 2,
        ),




      body: isMobile
          ? _dapatkanHalaman(indexMenu)
          : Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.8),
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.co_present),
                          color: indexMenu == 0
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 0;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        IconButton(
                          icon: const Icon(Icons.edit_note),
                          color: indexMenu == 1
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 1;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        IconButton(
                          icon: const Icon(Icons.menu_book),
                          color: indexMenu == 2
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 2;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        IconButton(
                          icon: const Icon(Icons.assignment),
                          color: indexMenu == 3
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 3;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        IconButton(
                          icon: const Icon(Icons.person),
                          color: indexMenu == 4
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 4;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                        const SizedBox(height: 15),
                        IconButton(
                          icon: const Icon(Icons.playlist_add),
                          color: indexMenu == 5
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.8),
                          iconSize: 24,
                          onPressed: () {
                            setState(() {
                              indexMenu = 5;
                              indexSubMenu = 0;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Sisi kanan konten halaman aktif
                Expanded(
                  child: _dapatkanHalaman(indexMenu),
                ),
              ],
            ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
              currentIndex: indexMenu,
              onTap: (index) {
                setState(() {
                  indexMenu = index;
                  indexSubMenu = 0;
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.black.withValues(alpha: 0.9),
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white.withValues(alpha: 0.5),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.co_present), label: 'Guru'),
                BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'Catatan'),
                BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Materi'),
                BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tugas'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Siswa'),
                BottomNavigationBarItem(icon: Icon(Icons.playlist_add), label: 'Input'),
              ],
            )
          : null,
    );
  }
}
