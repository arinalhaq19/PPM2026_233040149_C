import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: LatihanGabungan(),
  ));
}

class LatihanGabungan extends StatelessWidget {
  const LatihanGabungan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gabungan Eksperimen Latihan'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // SingleChildScrollView digunakan agar layar bisa di-scroll ke bawah
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // --- LATIHAN 1: TEXT & STYLING ---
            const Text('LATIHAN 1: TEXT & STYLING', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 16),
            const Text(
              'Hello Flutter!',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: Colors.deepPurple,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ini teks biasa dengan ukuran kecil',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Divider(thickness: 2),
            ),

            // --- LATIHAN 2: CONTAINER & DECORATION ---
            const Text('LATIHAN 2: CONTAINER & DECORATION', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 16),
            Container(
              width: 300,
              height: 100,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.black, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3),
                    blurRadius: 50,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Box Kapsul',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Divider(thickness: 2),
            ),

            // --- LATIHAN 3: ROW & COLUMN ---
            const Text('LATIHAN 3: ROW & COLUMN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 16),
            const Text('Baris di bawah ini menggunakan Row:'),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Kotak(color: Colors.red),
                _Kotak(color: Colors.green),
                _Kotak(color: Colors.blue),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Column = vertikal ↕'),
            const Text('Row = horizontal ↔'),
            const SizedBox(height: 24), // Spasi tambahan di bawah agar tidak menabrak bottom bar
          ],
        ),
      ),

      // --- LATIHAN 4: BOTTOM BAR & ICON ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        color: Colors.grey.shade200,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Icon(Icons.dashboard, size: 48, color: Colors.red),
            Icon(Icons.shopping_cart, size: 32, color: Colors.green),
            Icon(Icons.favorite, size: 64, color: Colors.purple),
            Icon(Icons.person, size: 32, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// Widget bantuan untuk Latihan 3
class _Kotak extends StatelessWidget {
  final Color color;
  const _Kotak({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(width: 60, height: 60, color: color);
  }
}