import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Board - Manajemen Tugas',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Arial'),
      home: const TaskDashboardPage(),
    );
  }
}

// Model Data untuk menampung data Tugas
class Tugas {
  final String judul;
  final String kategori; // 'hapalkan', 'buat ppt', 'tulis'
  final String pelajaran;
  final String status; // 'Belum', 'Proses', 'Selesai'
  final String keterangan;

  Tugas({
    required this.judul,
    required this.kategori,
    required this.pelajaran,
    required this.status,
    required this.keterangan,
  });
}

class TaskDashboardPage extends StatefulWidget {
  const TaskDashboardPage({super.key});

  @override
  State<TaskDashboardPage> createState() => _TaskDashboardPageState();
}

class _TaskDashboardPageState extends State<TaskDashboardPage> {
  // Controller untuk Form Input
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  String? _kategoriTerpilih = 'tulis';
  String? _pelajaranTerpilih;
  String? _statusTerpilih = 'Belum';

  final List<String> _daftarPelajaran = [
    'Pemrograman Web',
    'Basis Data',
    'Matematika',
    'Bahasa Inggris',
    'Desain Grafis',
    'Sejarah',
    'PKK',
    'PPKN',
    'Bahasa Indonesia',
    'Bahasa Sunda',
    'PPB',
    'Mapel Pilihan',
    'PENJAS',
    'PAI',
    'Pemograman Bergerak',
    'Kokulikuler',
  ];

  // --- PALETTE WARNA ASLI KAKAK (Kembali ke Slate Navy & Cerah) ---
  final Color navyPrimary = const Color.fromARGB(255, 30, 41, 59); // Slate 800 (AppBar)
  final Color navySecondary = const Color.fromARGB(255, 71, 85, 105); // Slate 600
  final Color blueAccent = const Color.fromARGB(255, 14, 165, 233); // Sky 500
  final Color greenSuccess = const Color.fromARGB(255, 34, 197, 94); // Green 500
  final Color orangeWarning = const Color.fromARGB(255, 249, 115, 22); // Orange 500
  final Color redDanger = const Color.fromARGB(255, 239, 68, 68); // Red 500

  // Data Dummy Awal untuk List Tugas
  final List<Tugas> _daftarTugas = [
   
  ];

  // Fungsi Hitung Statistik Otomatis
  int get totalBelum => _daftarTugas.where((t) => t.status == 'Belum').length;
  int get totalProses => _daftarTugas.where((t) => t.status == 'Proses').length;
  int get totalSelesai => _daftarTugas.where((t) => t.status == 'Selesai').length;

  // Fungsi Menambah Tugas Baru
  void _tambahTugas() {
    final String judul = _judulController.text;
    final String keterangan = _keteranganController.text;

    if (judul.isEmpty || _pelajaranTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi judul tugas dan pilih mata pelajaran!'),
        ),
      );
      return;
    }

    setState(() {
      _daftarTugas.insert(
        0,
        Tugas(
          judul: judul,
          kategori: _kategoriTerpilih!,
          pelajaran: _pelajaranTerpilih!,
          status: _statusTerpilih!,
          keterangan: keterangan,
        ),
      );
      _judulController.clear();
      _keteranganController.clear();
      _pelajaranTerpilih = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Tugas Baru Berhasil Ditambahkan!'),
        backgroundColor: greenSuccess,
      ),
    );
  }

  // FITUR BARU: Fungsi Menghapus Tugas
  void _hapusTugas(int index) {
    String judulTerhapus = _daftarTugas[index].judul;
    
    setState(() {
      _daftarTugas.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$judulTerhapus" berhasil dihapus!'),
        backgroundColor: redDanger,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Helper untuk mengambil warna berdasarkan kategori
  Color _getPriorityColor(String priority) {
    if (priority == 'hapalkan') return redDanger;
    if (priority == 'buat ppt') return orangeWarning;
    return blueAccent;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // WARNA BACKGROUND KEMBALI ABU-ABU TERANG ASLI
      backgroundColor: const Color.fromARGB(255, 241, 245, 249),
      appBar: AppBar(
        title: const Text(
          'TUGAS SISWA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: navyPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARIS 1: KOTAK STATISTIK PROGRESS
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = constraints.maxWidth > 800
                    ? (constraints.maxWidth - 48) / 3
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  children: [
                    _buildSummaryCard(
                      'BELUM DIKERJAKAN',
                      '$totalBelum Tugas',
                      Icons.assignment_late_rounded,
                      orangeWarning,
                      cardWidth,
                    ),
                    _buildSummaryCard(
                      'SEDANG DIPROSES',
                      '$totalProses Tugas',
                      Icons.cached_rounded,
                      blueAccent,
                      cardWidth,
                    ),
                    _buildSummaryCard(
                      'SUDAH SELESAI',
                      '$totalSelesai Tugas',
                      Icons.task_alt_rounded,
                      greenSuccess,
                      cardWidth,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            // BARIS 2: FORM INPUT & DAFTAR TUGAS
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _buildFormInputCard()),
                      const SizedBox(width: 24),
                      Expanded(flex: 3, child: _buildDaftarTugasCard()),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildFormInputCard(),
                      const SizedBox(height: 24),
                      _buildDaftarTugasCard(),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGET 1: KOTAK RINGKASAN PROGRESS ---
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 7)),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navyPrimary),
              ),
            ],
          ),
          Icon(icon, size: 36, color: color.withOpacity(0.8)),
        ],
      ),
    );
  }

  // --- HELPER WIDGET 2: FORM INPUT TUGAS BARU ---
  Widget _buildFormInputCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tambah Tugas Baru',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navyPrimary),
          ),
          const Divider(height: 24),

          const Text('Tugas', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextField(
            controller: _judulController,
            decoration: InputDecoration(
              hintText: 'masukan judul tugas',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 16),

          const Text('Mata Pelajaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _pelajaranTerpilih,
            hint: const Text('Pilih Pelajaran'),
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            items: _daftarPelajaran.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (v) => setState(() => _pelajaranTerpilih = v),
          ),
          const SizedBox(height: 16),

          const Text('Kategori', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _kategoriTerpilih,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            items: ['hapalkan', 'buat ppt', 'tulis'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (v) => setState(() => _kategoriTerpilih = v),
          ),
          const SizedBox(height: 16),

          const Text('Keterangan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextField(
            controller: _keteranganController,
            decoration: InputDecoration(
              hintText: 'Masukkan keterangan tambahan',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 16),

          const Text('Status Awal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _statusTerpilih,
            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            items: [
              {'value': 'Belum', 'label': 'Belum Dikerjakan'},
              {'value': 'Proses', 'label': 'Sedang Diproses'},
              {'value': 'Selesai', 'label': 'Sudah Selesai'},
            ].map((s) => DropdownMenuItem(value: s['value'], child: Text(s['label']!))).toList(),
            onChanged: (v) => setState(() => _statusTerpilih = v),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _tambahTugas,
              style: ElevatedButton.styleFrom(
                backgroundColor: navyPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('SIMPAN TUGAS', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER WIDGET 3: DAFTAR / JURNAL TUGAS ---
  Widget _buildDaftarTugasCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'List Antrean Tugas Anda',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navyPrimary),
          ),
          const Divider(height: 24),
          _daftarTugas.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('Hore! Tidak ada tugas tersisa.', style: TextStyle(color: Colors.grey)),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _daftarTugas.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = _daftarTugas[index];

                    IconData statusIcon = Icons.radio_button_unchecked_rounded;
                    Color statusColor = orangeWarning;
                    if (item.status == 'Proses') {
                      statusIcon = Icons.cached_rounded;
                      statusColor = blueAccent;
                    } else if (item.status == 'Selesai') {
                      statusIcon = Icons.task_alt_rounded;
                      statusColor = greenSuccess;
                    }

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: IconButton(
                        icon: Icon(statusIcon, color: statusColor, size: 28),
                        onPressed: () {
                          setState(() {
                            if (item.status == 'Belum') {
                              _daftarTugas[index] = Tugas(
                                judul: item.judul, kategori: item.kategori, pelajaran: item.pelajaran, status: 'Proses', keterangan: item.keterangan
                              );
                            } else if (item.status == 'Proses') {
                              _daftarTugas[index] = Tugas(
                                judul: item.judul, kategori: item.kategori, pelajaran: item.pelajaran, status: 'Selesai', keterangan: item.keterangan
                              );
                            } else {
                              _daftarTugas[index] = Tugas(
                                judul: item.judul, kategori: item.kategori, pelajaran: item.pelajaran, status: 'Belum', keterangan: item.keterangan
                              );
                            }
                          });
                        },
                      ),
                      title: Text(
                        item.judul,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          decoration: item.status == 'Selesai' ? TextDecoration.lineThrough : null,
                          color: item.status == 'Selesai' ? Colors.grey : Colors.black87,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          '${item.pelajaran} • ${item.keterangan}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(item.kategori).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _getPriorityColor(item.kategori).withOpacity(0.5)),
                            ),
                            child: Text(
                              item.kategori,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _getPriorityColor(item.kategori),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.delete_outline, color: redDanger.withOpacity(0.8)),
                            onPressed: () => _hapusTugas(index), 
                            tooltip: 'Hapus Tugas',
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}