import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// =====================================================================
// MODEL DATA
// =====================================================================
class Catatan {
  final String id; // Tambahan ID untuk membedakan catatan saat di-edit
  final String judul;
  final String isi;
  final String kategori;
  final DateTime dibuatPada;

  Catatan({
    required this.id,
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.dibuatPada,
  });

  // Helper untuk memformat tanggal sederhana
  String get tanggalFormat {
    return '${dibuatPada.day}/${dibuatPada.month}/${dibuatPada.year}';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catatan Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/tambah':
          // Tugas Mandiri: Halaman Tambah & Edit digabung
          // Jika ada arguments (Catatan), berarti mode EDIT. Jika null, mode TAMBAH.
            final catatanLama = settings.arguments as Catatan?;
            return MaterialPageRoute(
              builder: (_) => TambahCatatanPage(catatanEdit: catatanLama),
            );
          case '/detail':
            final catatan = settings.arguments as Catatan;
            return MaterialPageRoute(
              builder: (_) => DetailCatatanPage(catatan: catatan),
            );
        }
        return null;
      },
    );
  }
}

// =====================================================================
// HOME PAGE (STATEFUL)
// =====================================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // === STATE ===
  final List<Catatan> _catatan = [
    Catatan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: 'Belajar Flutter',
      isi: 'Mempelajari Stateful Widget, Form, dan Navigation.',
      kategori: 'Kuliah',
      dibuatPada: DateTime.now(),
    ),
  ];

  Future<void> _bukaTambahCatatan() async {
    final hasil = await Navigator.pushNamed(context, '/tambah');

    if (hasil is Catatan) {
      setState(() => _catatan.add(hasil));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Catatan "${hasil.judul}" ditambahkan')),
      );
    }
  }

  // TUGAS MANDIRI: Fungsi untuk mengupdate catatan yang diedit
  void _updateCatatan(Catatan catatanBaru) {
    setState(() {
      final index = _catatan.indexWhere((c) => c.id == catatanBaru.id);
      if (index != -1) {
        _catatan[index] = catatanBaru;
      }
    });
  }

  void _hapusCatatan(int index) {
    final judulCatatan = _catatan[index].judul;
    setState(() {
      _catatan.removeAt(index);
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Catatan "$judulCatatan" dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Mahasiswa')),
      // Polish: Menampilkan Empty State jika daftar catatan kosong
      body: _catatan.isEmpty
          ? const Center(child: Text('Belum ada catatan. Tambahkan sekarang!', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
        itemCount: _catatan.length,
        itemBuilder: (context, i) {
          final c = _catatan[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(c.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${c.kategori} • ${c.tanggalFormat}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _hapusCatatan(i), // Tombol hapus (Polish)
              ),
              onTap: () async {
                // Buka halaman detail
                final hasilDetail = await Navigator.pushNamed(context, '/detail', arguments: c);

                // TUGAS MANDIRI: Tangkap hasil edit dari halaman detail
                if (hasilDetail is Catatan) {
                  _updateCatatan(hasilDetail);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Catatan "${hasilDetail.judul}" diperbarui')),
                  );
                }
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaTambahCatatan,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =====================================================================
// FORM PAGE (STATEFUL) - MENDUKUNG TAMBAH DAN EDIT
// =====================================================================
class TambahCatatanPage extends StatefulWidget {
  // TUGAS MANDIRI: Parameter opsional, jika terisi berarti Mode Edit
  final Catatan? catatanEdit;

  const TambahCatatanPage({super.key, this.catatanEdit});

  @override
  State<TambahCatatanPage> createState() => _TambahCatatanPageState();
}

class _TambahCatatanPageState extends State<TambahCatatanPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _isiCtrl = TextEditingController();

  String _kategori = 'Kuliah';
  final _kategoriOpsi = const ['Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

  bool get _isEditMode => widget.catatanEdit != null;

  @override
  void initState() {
    super.initState();
    // TUGAS MANDIRI: Jika mode edit, isi form dengan data catatan lama
    if (_isEditMode) {
      _judulCtrl.text = widget.catatanEdit!.judul;
      _isiCtrl.text = widget.catatanEdit!.isi;
      _kategori = widget.catatanEdit!.kategori;
    }
  }

  @override
  void dispose() {
    // PENTING: bebaskan resource controller agar tidak memory leak.
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final catatanBaru = Catatan(
      // TUGAS MANDIRI: Jika edit, pertahankan ID lama, jika baru buat ID baru
      id: _isEditMode ? widget.catatanEdit!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      judul: _judulCtrl.text.trim(),
      isi: _isiCtrl.text.trim(),
      kategori: _kategori,
      // Jika edit, pertahankan tanggal lama
      dibuatPada: _isEditMode ? widget.catatanEdit!.dibuatPada : DateTime.now(),
    );

    Navigator.pop(context, catatanBaru); // kirim data balik
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Catatan' : 'Tambah Catatan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Judul wajib diisi';
                if (v.trim().length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: _kategoriOpsi
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _kategori = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _isiCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Isi',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Isi wajib diisi' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: Text(_isEditMode ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// DETAIL PAGE (STATELESS Awalnya, diubah ke STATEFUL untuk fitur Edit)
// =====================================================================
class DetailCatatanPage extends StatefulWidget {
  final Catatan catatan;
  const DetailCatatanPage({super.key, required this.catatan});

  @override
  State<DetailCatatanPage> createState() => _DetailCatatanPageState();
}

class _DetailCatatanPageState extends State<DetailCatatanPage> {
  // Variabel state untuk menyimpan catatan terbaru setelah diedit
  late Catatan _catatanAktif;

  // Flag untuk menandakan apakah catatan ini pernah diubah saat user buka layar detail
  bool _diperbarui = false;

  @override
  void initState() {
    super.initState();
    _catatanAktif = widget.catatan;
  }

  // TUGAS MANDIRI: Buka halaman form di mode edit
  Future<void> _bukaEditCatatan() async {
    final hasilEdit = await Navigator.pushNamed(
      context,
      '/tambah',
      arguments: _catatanAktif,
    );

    if (hasilEdit is Catatan) {
      setState(() {
        _catatanAktif = hasilEdit;
        _diperbarui = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Override tombol back agar mengirim data kembali jika pernah ada editan
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, _diperbarui ? _catatanAktif : null);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Catatan'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context, _diperbarui ? _catatanAktif : null);
            },
          ),
          actions: [
            // Tombol edit di halaman detail
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _bukaEditCatatan,
            )
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_catatanAktif.judul,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Chip(label: Text(_catatanAktif.kategori)),
                  const SizedBox(width: 8),
                  Text(_catatanAktif.tanggalFormat, style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const Divider(height: 32),
              Text(_catatanAktif.isi,
                  style: const TextStyle(fontSize: 16, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}