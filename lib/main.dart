import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

// Variabel global untuk menyimpan daftar kamera yang tersedia di HP
List<CameraDescription> cameras = [];

Future<void> main() async {
  // Wajib ditambahkan agar Flutter siap mengakses hardware sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Mengambil daftar kamera yang ada di perangkat
    cameras = await availableCameras();
  } on CameraException catch (e) {
    print('Error in fetching the cameras: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugas Kamera APB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
      ),
      home: const CameraScreen(),
    );
  }
}

// --- HALAMAN UTAMA (PREVIEW KAMERA) ---
class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan kamera pertama (biasanya kamera belakang)
    if (cameras.isNotEmpty) {
      _controller = CameraController(
        cameras.first,
        ResolutionPreset.high, // Resolusi gambar tinggi
      );
      _initializeControllerFuture = _controller.initialize();
    }
  }

  @override
  void dispose() {
    // Bersihkan resource memori kamera saat widget dihancurkan
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Jika tidak ada kamera terdeteksi
    if (cameras.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kamera')),
        body: const Center(child: Text("Tidak ada kamera yang terdeteksi.")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Akses Hardware Kamera', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      // FutureBuilder menunggu sampai kamera siap ditampilkan
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            // Kamera siap, tampilkan preview
            return Center(child: CameraPreview(_controller));
          } else {
            // Kamera sedang loading
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2563EB),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt, size: 32),
        onPressed: () async {
          try {
            // Pastikan kamera sudah inisialisasi sebelum mengambil gambar
            await _initializeControllerFuture;

            // Proses capture gambar
            final image = await _controller.takePicture();

            if (!mounted) return;

            // Pindah ke layar hasil foto dan bawa path gambarnya
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => DisplayPictureScreen(imagePath: image.path),
              ),
            );
          } catch (e) {
            print(e);
          }
        },
      ),
    );
  }
}

// --- HALAMAN KEDUA (MENAMPILKAN HASIL FOTO) ---
class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;

  const DisplayPictureScreen({Key? key, required this.imagePath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Hasil Jepretan', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20), // Membuat sudut gambar membulat
            child: Image.file(
              File(imagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}