import 'package:flutter/material.dart';
import 'backend_service.dart';

class LacakAspirasiPage extends StatefulWidget {
  const LacakAspirasiPage({super.key});

  @override
  State<LacakAspirasiPage> createState() => _LacakAspirasiPageState();
}

class _LacakAspirasiPageState extends State<LacakAspirasiPage> {
  final TextEditingController _trackingCodeController = TextEditingController();
  Map<String, dynamic>? _aspirasiData;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _trackAspirasi() async {
    final trackingCode = _trackingCodeController.text.trim();

    if (trackingCode.isEmpty) {
      setState(() {
        _errorMessage = 'Silakan masukkan kode unik';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _aspirasiData = null;
    });

    try {
      final result = await BackendService().getAspirasiByNomorUnik(
        trackingCode,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (result != null) {
            _aspirasiData = result;
          } else {
            _errorMessage =
                'Aspirasi dengan kode unik tersebut tidak ditemukan';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Terjadi kesalahan saat mencari data';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lacak Aspirasi'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
            tooltip: 'Kembali ke Beranda',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lacak Aspirasi Anda',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Masukkan kode unik yang Anda terima untuk melacak aspirasi Anda',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _trackingCodeController,
              decoration: InputDecoration(
                labelText: 'Kode Unik',
                hintText: 'Contoh: ASP-123456',
                prefixIcon: const Icon(Icons.qr_code_scanner),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.blueGrey.shade700,
                    width: 2,
                  ),
                ),
              ),
              onSubmitted: (_) => _trackAspirasi(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _trackAspirasi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Lacak Aspirasi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            if (_aspirasiData != null) ...[
              const SizedBox(height: 24),
              const Text(
                'Detail Aspirasi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 16),
              _buildAspirasiCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAspirasiCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(
              Icons.confirmation_number,
              'Kode Unik',
              _aspirasiData!['nomor_unik'] ?? '',
            ),
            const Divider(height: 20),
            _buildInfoRow(
              Icons.person,
              'Nama Siswa',
              _aspirasiData!['nama_siswa'] ?? '',
            ),
            const Divider(height: 20),
            _buildInfoRow(Icons.badge, 'NIS', _aspirasiData!['nis'] ?? ''),
            const Divider(height: 20),
            _buildInfoRow(
              Icons.calendar_today,
              'Tanggal',
              _aspirasiData!['tanggal'] ?? '',
            ),
            const Divider(height: 20),
            _buildInfoRow(
              Icons.access_time,
              'Waktu',
              _aspirasiData!['waktu'] ?? '',
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.feedback_outlined,
                        color: Colors.blueGrey.shade700,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Keluhan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _aspirasiData!['keluhan'] ?? '',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: Colors.blueGrey.shade700,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Isi Aspirasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _aspirasiData!['isi_aspirasi'] ?? '',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.blueGrey, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _trackingCodeController.dispose();
    super.dispose();
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Kembali ke Beranda'),
          content: const Text('Apakah Anda ingin kembali ke halaman utama?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );
  }
}
