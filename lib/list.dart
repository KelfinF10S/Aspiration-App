import 'package:flutter/material.dart';
import 'backend_service.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class DataViewPage extends StatefulWidget {
  const DataViewPage({super.key});

  @override
  State<DataViewPage> createState() => _DataViewPageState();
}

class _DataViewPageState extends State<DataViewPage> {
  List<Map<String, dynamic>> aspirasiList = [];
  List<Map<String, dynamic>> filteredList = [];
  bool isLoading = true;
  String? errorMessage;

  String sortBy = 'waktu';
  bool sortAscending = false;

  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAspirasi();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = searchController.text.trim();
      _applyFilters();
    });
  }

  void _applyFilters() {
    // First apply search filter
    if (searchQuery.isEmpty) {
      filteredList = List.from(aspirasiList);
    } else {
      final query = searchQuery.toLowerCase();
      filteredList = aspirasiList.where((item) {
        return (item['nis'] ?? '').toString().toLowerCase().contains(query) ||
            (item['nama_siswa'] ?? '').toLowerCase().contains(query) ||
            (item['nomor_unik'] ?? '').toString().toLowerCase().contains(
              query,
            ) ||
            (item['kategori'] ?? '').toLowerCase().contains(query) ||
            (item['keluhan'] ?? '').toLowerCase().contains(query) ||
            (item['isi_aspirasi'] ?? '').toLowerCase().contains(query) ||
            (item['status'] ?? '').toLowerCase().contains(query) ||
            (item['tanggal'] ?? '').toLowerCase().contains(query) ||
            (item['waktu'] ?? '').toLowerCase().contains(query);
      }).toList();
    }
    // Then apply sorting
    _applySorting();
  }

  Future<void> fetchAspirasi() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final List<Map<String, dynamic>> localData = await BackendService()
          .getAllAspirasi();

      setState(() {
        aspirasiList = localData;
        _applyFilters();
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching aspirasi: $e');
      setState(() {
        errorMessage =
            'Gagal memuat data. Pastikan database sudah diinisialisasi.';
        isLoading = false;
      });
    }
  }

  void _applySorting() {
    filteredList.sort((a, b) {
      int compareResult;
      switch (sortBy) {
        case 'nama':
          compareResult = (a['nama_siswa'] ?? '').compareTo(
            (b['nama_siswa'] ?? ''),
          );
          break;
        case 'nis':
          compareResult = (a['nis'] ?? '').compareTo((b['nis'] ?? ''));
          break;
        case 'kode_unik':
          compareResult = (a['nomor_unik'] ?? '').compareTo(
            (b['nomor_unik'] ?? ''),
          );
          break;
        case 'waktu':
          // Parse waktu string for comparison
          final timeA = _parseTime(a['waktu'] ?? '');
          final timeB = _parseTime(b['waktu'] ?? '');
          compareResult = timeA.compareTo(timeB);
          break;
        case 'kategori':
          compareResult = (a['kategori'] ?? '').compareTo(
            (b['kategori'] ?? ''),
          );
          break;
        default:
          compareResult = 0;
      }
      return sortAscending ? compareResult : -compareResult;
    });
  }

  int _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        return int.parse(parts[0]) * 60 + int.parse(parts[1]);
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  void _changeSort(String field) {
    setState(() {
      if (sortBy == field) {
        sortAscending = !sortAscending;
      } else {
        sortBy = field;
        sortAscending = true;
      }
      _applySorting();
    });
  }

  String _getSortLabel() {
    switch (sortBy) {
      case 'nama':
        return 'Nama Pengirim';
      case 'nis':
        return 'NIS';
      case 'kode_unik':
        return 'Kode Unik';
      case 'waktu':
        return 'Waktu';
      case 'kategori':
        return 'Kategori';
      default:
        return 'Urutkan';
    }
  }

  Future<void> _updateStatus(int id, String status) async {
    await BackendService().updateStatus(id, status);
    fetchAspirasi();
  }

  Future<void> _deleteAspirasi(int id) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus aspirasi ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await BackendService().deleteAspirasi(id);
                fetchAspirasi();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari mode admin?',
          ),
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
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void _showFeedbackDialog(int id, String currentFeedback) {
    final TextEditingController feedbackController = TextEditingController(
      text: currentFeedback,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Umpan Balik Admin'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Berikan umpan balik untuk siswa mengenai aspirasi ini:',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: feedbackController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Tulis umpan balik...',
                  border: OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blueGrey),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final feedback = feedbackController.text.trim();
                Navigator.pop(context);
                await BackendService().updateFeedback(id, feedback);
                fetchAspirasi();
                // Show success message
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feedback.isNotEmpty
                                  ? 'Umpan balik berhasil dikirim!'
                                  : 'Umpan balik dihapus.',
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: feedback.isNotEmpty
                          ? Colors.green
                          : Colors.orange,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processed':
        return 'Diproses';
      case 'completed':
        return 'Selesai';
      case 'rejected':
        return 'Ditolak';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Aspirasi - Admin'),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _generatePdf(),
            tooltip: 'Export PDF',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
                errorMessage = null;
              });
              fetchAspirasi();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/school.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blueGrey),
                ),
              )
            : errorMessage != null
            ? Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 50),
                      const SizedBox(height: 16),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });
                          fetchAspirasi();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            : filteredList.isEmpty
            ? Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        searchQuery.isEmpty ? Icons.inbox : Icons.search_off,
                        color: Colors.blueGrey,
                        size: 50,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        searchQuery.isEmpty
                            ? 'Belum ada data aspirasi'
                            : 'Tidak ditemukan data yang cocok',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        searchQuery.isEmpty
                            ? 'Kirim aspirasi melalui form untuk melihat data'
                            : 'Coba kata kunci lain',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  _buildSearchField(),
                  _buildSortControls(),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final data = filteredList[index];
                        final status = data['status'] ?? 'pending';
                        final statusColor = _getStatusColor(status);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ExpansionTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getStatusIcon(status),
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              data['nomor_unik'] ?? 'Aspirasi #${data['id']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Oleh: ${data['nama_siswa'] ?? '-'}',
                                  style: const TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        _getStatusText(status),
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if ((data['feedback'] ?? '')
                                        .isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blueGrey.withOpacity(
                                            0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.feedback,
                                              color: Colors.blueGrey,
                                              size: 12,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Dibalas',
                                              style: TextStyle(
                                                color: Colors.blueGrey,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildInfoRow(
                                      'Nama',
                                      data['nama_siswa'] ?? '-',
                                    ),
                                    const SizedBox(height: 12),
                                    _buildInfoRow('NIS', data['nis'] ?? '-'),
                                    const SizedBox(height: 12),
                                    _buildInfoRow(
                                      'Tanggal',
                                      data['tanggal'] ?? '-',
                                    ),
                                    const SizedBox(height: 12),
                                    _buildInfoRow(
                                      'Waktu',
                                      data['waktu'] ?? '-',
                                    ),
                                    const SizedBox(height: 12),
                                    _buildInfoRow(
                                      'Kategori',
                                      data['kategori'] ?? '-',
                                    ),
                                    const SizedBox(height: 12),
                                    _buildInfoRow(
                                      'Keluhan',
                                      data['keluhan'] ?? '-',
                                    ),
                                    const SizedBox(height: 12),
                                    _buildInfoRow(
                                      'Aspirasi',
                                      data['isi_aspirasi'] ?? '-',
                                    ),
                                    if ((data['feedback'] ?? '')
                                        .isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.blueGrey.withOpacity(
                                            0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.blueGrey.withOpacity(
                                              0.3,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.feedback,
                                                  color: Colors.blueGrey,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                const Text(
                                                  'Umpan Balik Admin',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.blueGrey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              data['feedback'] ?? '',
                                              style: const TextStyle(
                                                color: Colors.black87,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Ubah Status:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          _buildStatusButton(
                                            'Menunggu',
                                            Icons.hourglass_empty,
                                            Colors.orange,
                                            data['id'],
                                          ),
                                          const SizedBox(width: 8),
                                          _buildStatusButton(
                                            'Diproses',
                                            Icons.autorenew,
                                            Colors.blue,
                                            data['id'],
                                          ),
                                          const SizedBox(width: 8),
                                          _buildStatusButton(
                                            'Selesai',
                                            Icons.check_circle,
                                            Colors.green,
                                            data['id'],
                                          ),
                                          const SizedBox(width: 8),
                                          _buildStatusButton(
                                            'Ditolak',
                                            Icons.cancel,
                                            Colors.red,
                                            data['id'],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () =>
                                                _showFeedbackDialog(
                                                  data['id'],
                                                  data['feedback'] ?? '',
                                                ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.blueGrey,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                            icon: const Icon(Icons.feedback),
                                            label: const Text('Umpan Balik'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () =>
                                                _deleteAspirasi(data['id']),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                            icon: const Icon(Icons.delete),
                                            label: const Text('Hapus'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.blueGrey),
                  onPressed: () {
                    searchController.clear();
                  },
                )
              : null,
          hintText: 'Cari NIS, Nama, Kategori, dll...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.blueGrey),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        onChanged: (value) {
          _onSearchChanged();
        },
      ),
    );
  }

  Widget _buildSortControls() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sort, color: Colors.blueGrey),
              const SizedBox(width: 8),
              const Text(
                'Urutkan berdasarkan:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSortButton('nama', 'Nama Pengirim'),
                const SizedBox(width: 8),
                _buildSortButton('nis', 'NIS'),
                const SizedBox(width: 8),
                _buildSortButton('kode_unik', 'Kode Unik'),
                const SizedBox(width: 8),
                _buildSortButton('waktu', 'Waktu'),
                const SizedBox(width: 8),
                _buildSortButton('kategori', 'Kategori'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortButton(String field, String label) {
    final isSelected = sortBy == field;
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (isSelected)
            Icon(
              sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
            ),
        ],
      ),
      onSelected: (selected) => _changeSort(field),
      selectedColor: Colors.blueGrey.withOpacity(0.3),
      checkmarkColor: Colors.blueGrey,
      backgroundColor: Colors.grey.shade200,
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'processed':
        return Icons.autorenew;
      case 'completed':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  Widget _buildStatusButton(String status, IconData icon, Color color, int id) {
    return ElevatedButton.icon(
      onPressed: () => _updateStatus(id, status.toLowerCase()),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: Icon(icon, size: 16),
      label: Text(status),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Future<void> _generatePdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'Laporan Data Aspirasi',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Center(
            child: pw.Text(
              'Tanggal: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
              style: const pw.TextStyle(fontSize: 12),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'No',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'Nomor Unik',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'Nama',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'NIS',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'Kategori',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(
                      'Status',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                ],
              ),
              ...filteredList.asMap().entries.map(
                (entry) => pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${entry.key + 1}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${entry.value['nomor_unik'] ?? ''}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${entry.value['nama_siswa'] ?? ''}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${entry.value['nis'] ?? ''}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text('${entry.value['kategori'] ?? ''}'),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        _getStatusText(entry.value['status'] ?? ''),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
