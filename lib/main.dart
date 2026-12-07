import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '2411500011 - Sandi Kurniawan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PlatformChannelPage(),
    );
  }
}

class PlatformChannelPage extends StatefulWidget {
  const PlatformChannelPage({super.key});

  @override
  State<PlatformChannelPage> createState() => _PlatformChannelPageState();
}

class _PlatformChannelPageState extends State<PlatformChannelPage> {
  // Nama MethodChannel disinkronkan dengan MainActivity.kt (case-sensitive)
  static const platform = MethodChannel('com.a2411500011.battery/battery');

  // Identitas mahasiswa untuk pembuktian Latihan Pertemuan 11
  static const String _nim = '2411500011';
  static const String _nama = 'Sandi Kurniawan';
  static const String _appVersion = '1.0.1+2';
  static const String _applicationId = 'com.a2411500011.battery';
  static const String _defaultToast = '$_nim - $_nama';

  String _batteryLevel = 'Belum diketahui';
  bool _isLong = false; // false = LENGTH_SHORT, true = LENGTH_LONG
  final TextEditingController _toastController = TextEditingController(
    text: _defaultToast,
  );

  // Mengambil data baterai dari native Android
  Future<void> _getBatteryLevel() async {
    String batteryStatus;
    try {
      final int result = await platform.invokeMethod('getBatteryLevel');
      batteryStatus = 'Level baterai saat ini: $result%';
    } on PlatformException catch (e) {
      batteryStatus = "Gagal mengambil level baterai: '${e.message}'.";
    }

    if (!mounted) return;
    setState(() {
      _batteryLevel = batteryStatus;
    });
  }

  // Mengirim data teks + durasi ke native Android untuk ditampilkan sebagai Toast
  Future<void> _showNativeToast({String? customMessage}) async {
    final String textToSend = customMessage ??
        (_toastController.text.trim().isEmpty
            ? _defaultToast
            : _toastController.text.trim());

    try {
      await platform.invokeMethod('showToast', {
        'message': textToSend,
        'isLong': _isLong,
      });
    } on PlatformException catch (e) {
      debugPrint("Gagal menampilkan Toast: ${e.message}");
    }
  }

  // Membuka layar About berisi identitas NIM + Nama dan metadata build release
  void _openAboutPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AboutAppPage(
          nim: _nim,
          nama: _nama,
          version: _appVersion,
          applicationId: _applicationId,
          onShowProofToast: () => _showNativeToast(
            customMessage: '$_nim - $_nama (v$_appVersion)',
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _toastController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 11: Build & Deploy'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Tentang Aplikasi (About)',
            icon: const Icon(Icons.info_outline),
            onPressed: _openAboutPage,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bagian 1: Native -> Flutter (Battery Level)
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.battery_charging_full,
                      size: 48,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _batteryLevel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _getBatteryLevel,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Cek Level Baterai (Native)'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Bagian 2: Flutter -> Native (Toast dengan Parameter)
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Kirim Pesan ke Native Toast',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _toastController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Tulis pesan Toast',
                        hintText: 'Contoh: 2411500011 - Sandi Kurniawan',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Durasi Toast Panjang (isLong)'),
                      subtitle: Text(
                        _isLong ? 'Toast.LENGTH_LONG' : 'Toast.LENGTH_SHORT',
                      ),
                      value: _isLong,
                      onChanged: (value) => setState(() => _isLong = value),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _showNativeToast,
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Tampilkan Native Toast'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Bagian 3: Pembuktian Latihan (Layar About berisi NIM + Nama & Versi)
            OutlinedButton.icon(
              onPressed: _openAboutPage,
              icon: const Icon(Icons.badge_outlined),
              label: const Text('Buka Layar About (NIM & Nama)'),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({
    super.key,
    required this.nim,
    required this.nama,
    required this.version,
    required this.applicationId,
    required this.onShowProofToast,
  });

  final String nim;
  final String nama;
  final String version;
  final String applicationId;
  final VoidCallback onShowProofToast;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About Aplikasi'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.verified_user_outlined,
                        size: 36,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$nim - $nama',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mahasiswa ISB Atma Luhur',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Divider(height: 28),
                    _InfoRow(label: 'NIM', value: nim),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Nama', value: nama),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Versi Build', value: version),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Application ID', value: applicationId),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onShowProofToast,
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Tampilkan Toast Pembuktian'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
