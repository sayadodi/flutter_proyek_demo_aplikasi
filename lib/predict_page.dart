import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PredictPage extends StatefulWidget {
  const PredictPage({super.key});

  @override
  State<PredictPage> createState() => _PredictPageState();
}

class _PredictPageState extends State<PredictPage> {
  // IP khusus emulator Android untuk akses localhost komputer
  final String apiUrl = "http://10.0.2.2:8000/predict";

  bool isLoading = false;
  String resultMessage = "";
  String riskLevel = "";

  // --- CONTROLLER UNTUK NILAI TEKS / ANGKA ---
  final TextEditingController _bmiController = TextEditingController(
    text: "25.5",
  );
  final TextEditingController _ageController = TextEditingController(text: "5");
  final TextEditingController _mentHlthController = TextEditingController(
    text: "0",
  );
  final TextEditingController _physHlthController = TextEditingController(
    text: "0",
  );

  // --- VARIABLE STATE UNTUK DROPDOWN (21 PARAMETER TOTAL) ---
  int _highBP = 0;
  int _highChol = 0;
  int _cholCheck = 1;
  int _smoker = 0;
  int _stroke = 0;
  int _heartDisease = 0;
  int _physActivity = 1;
  int _fruits = 1;
  int _veggies = 1;
  int _hvyAlcohol = 0;
  int _anyHealthcare = 1;
  int _noDocBcCost = 0;
  int _genHlth = 3;
  int _diffWalk = 0;
  int _sex = 1; // 1 = Laki-laki, 0 = Perempuan
  int _education = 4;
  int _income = 5;

  Future<void> sendPrediction() async {
    setState(() {
      isLoading = true;
      resultMessage = "";
      riskLevel = "";
    });

    // Request body yang dikirimkan, mencakup seluruh 21 fitur secara dinamis menuju FastAPI
    final Map<String, dynamic> requestBody = {
      "HighBP": _highBP,
      "HighChol": _highChol,
      "CholCheck": _cholCheck,
      "BMI": double.tryParse(_bmiController.text) ?? 0.0,
      "Smoker": _smoker,
      "Stroke": _stroke,
      "HeartDiseaseorAttack": _heartDisease,
      "PhysActivity": _physActivity,
      "Fruits": _fruits,
      "Veggies": _veggies,
      "HvyAlcoholConsump": _hvyAlcohol,
      "AnyHealthcare": _anyHealthcare,
      "NoDocbcCost": _noDocBcCost,
      "GenHlth": _genHlth,
      "MentHlth": double.tryParse(_mentHlthController.text) ?? 0.0,
      "PhysHlth": double.tryParse(_physHlthController.text) ?? 0.0,
      "DiffWalk": _diffWalk,
      "Sex": _sex,
      "Age": int.tryParse(_ageController.text) ?? 1,
      "Education": _education,
      "Income": _income,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          resultMessage =
              "${data['prediction_label']} (${data['probability_percent']}% )";
          riskLevel = data['risk_level'];
        });
      } else {
        setState(() {
          resultMessage =
              "Error ${response.statusCode}: Gagal menerima data dari server.";
        });
      }
    } catch (e) {
      setState(() {
        resultMessage =
            "Gagal terhubung ke API. Pastikan Python Uvicorn sedang berjalan.";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Helper widget untuk membuat dropdown biner (Ya/Tidak) agar kode lebih ringkas
  Widget _buildBinaryDropdown({
    required String label,
    required IconData icon,
    required int value,
    required ValueChanged<int?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: DropdownButtonFormField<int>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        items: const [
          DropdownMenuItem(value: 0, child: Text("Tidak")),
          DropdownMenuItem(value: 1, child: Text("Ya")),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Glucova Prediction"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- HEADER & LOGO GLUCOVA ---
            Image.asset(
              'assets/images/logo.png',
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.medical_services_rounded,
                  size: 80,
                  color: Colors.blue,
                );
              },
            ),
            const SizedBox(height: 5),
            const Text(
              "GLUCOVA",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const Text(
              "Form Prediksi Risiko Diabetes Komprehensif (21 Fitur)",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // --- KATEGORI 1: DATA FISIK & KLINIS ---
            _buildSectionHeader("Data Fisik & Klinis"),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _bmiController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Nilai BMI (Contoh: 25.5)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.accessibility_new),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Skala Umur Kategori (1 - 13)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_month),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildBinaryDropdown(
                      label: "Tekanan Darah Tinggi?",
                      icon: Icons.monitor_heart,
                      value: _highBP,
                      onChanged: (val) => setState(() => _highBP = val ?? 0),
                    ),
                    _buildBinaryDropdown(
                      label: "Kolesterol Tinggi?",
                      icon: Icons.bloodtype,
                      value: _highChol,
                      onChanged: (val) => setState(() => _highChol = val ?? 0),
                    ),
                    _buildBinaryDropdown(
                      label: "Cek Kolesterol dalam 5 Tahun Terakhir?",
                      icon: Icons.assignment_turned_in,
                      value: _cholCheck,
                      onChanged: (val) => setState(() => _cholCheck = val ?? 1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // --- KATEGORI 2: RIWAYAT KESEHATAN ---
            _buildSectionHeader("Riwayat Kesehatan"),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _buildBinaryDropdown(
                      label: "Pernah Mengalami Stroke?",
                      icon: Icons.flash_on,
                      value: _stroke,
                      onChanged: (val) => setState(() => _stroke = val ?? 0),
                    ),
                    _buildBinaryDropdown(
                      label: "Ada Riwayat Penyakit Jantung/Koroner?",
                      icon: Icons.favorite,
                      value: _heartDisease,
                      onChanged: (val) =>
                          setState(() => _heartDisease = val ?? 0),
                    ),
                    _buildBinaryDropdown(
                      label: "Sulit Berjalan / Naik Tangga?",
                      icon: Icons.directions_walk,
                      value: _diffWalk,
                      onChanged: (val) => setState(() => _diffWalk = val ?? 0),
                    ),
                    DropdownButtonFormField<int>(
                      value: _genHlth,
                      decoration: const InputDecoration(
                        labelText: "Kondisi Kesehatan Umum Secara Umum",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.health_and_safety),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text("1 - Sangat Baik"),
                        ),
                        DropdownMenuItem(value: 2, child: Text("2 - Baik")),
                        DropdownMenuItem(value: 3, child: Text("3 - Cukup")),
                        DropdownMenuItem(
                          value: 4,
                          child: Text("4 - Kurang Baik"),
                        ),
                        DropdownMenuItem(value: 5, child: Text("5 - Buruk")),
                      ],
                      onChanged: (val) => setState(() => _genHlth = val ?? 3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // --- KATEGORI 3: GAYA HIDUP & INDIKATOR UTAMA ---
            _buildSectionHeader("Gaya Hidup & Kondisi 30 Hari Terakhir"),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    _buildBinaryDropdown(
                      label: "Apakah Anda Perokok aktif? (Min. 100 batang)",
                      icon: Icons.smoking_rooms,
                      value: _smoker,
                      onChanged: (val) => setState(() => _smoker = val ?? 0),
                    ),
                    _buildBinaryDropdown(
                      label: "Aktif Melakukan Aktivitas Fisik / Olahraga?",
                      icon: Icons.fitness_center,
                      value: _physActivity,
                      onChanged: (val) =>
                          setState(() => _physActivity = val ?? 1),
                    ),
                    _buildBinaryDropdown(
                      label: "Mengonsumsi Buah Minimal 1x Sehari?",
                      icon: Icons.apple,
                      value: _fruits,
                      onChanged: (val) => setState(() => _fruits = val ?? 1),
                    ),
                    _buildBinaryDropdown(
                      label: "Mengonsumsi Sayur Minimal 1x Sehari?",
                      icon: Icons.restaurant,
                      value: _veggies,
                      onChanged: (val) => setState(() => _veggies = val ?? 1),
                    ),
                    _buildBinaryDropdown(
                      label:
                          "Konsumsi Alkohol Berat? (Pria >14gelas/mgg, Wanita >7gelas/mgg)",
                      icon: Icons.local_bar,
                      value: _hvyAlcohol,
                      onChanged: (val) =>
                          setState(() => _hvyAlcohol = val ?? 0),
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _mentHlthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Hari Buruk Kesehatan Mental (0 - 30 Hari)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.psychology),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _physHlthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Hari Sakit/Cedera Fisik (0 - 30 Hari)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.healing),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // --- KATEGORI 4: SOSIAL, EKONOMI & DEMOGRAFI ---
            _buildSectionHeader("Sosial, Ekonomi & Demografi"),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: _sex,
                      decoration: const InputDecoration(
                        labelText: "Jenis Kelamin",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text("Laki-laki")),
                        DropdownMenuItem(value: 0, child: Text("Perempuan")),
                      ],
                      onChanged: (val) => setState(() => _sex = val ?? 1),
                    ),
                    const SizedBox(height: 15),
                    _buildBinaryDropdown(
                      label: "Memiliki Jaminan Kesehatan / Asuransi?",
                      icon: Icons.admin_panel_settings,
                      value: _anyHealthcare,
                      onChanged: (val) =>
                          setState(() => _anyHealthcare = val ?? 1),
                    ),
                    _buildBinaryDropdown(
                      label: "Batal ke Dokter karena Kendala Biaya?",
                      icon: Icons.money_off,
                      value: _noDocBcCost,
                      onChanged: (val) =>
                          setState(() => _noDocBcCost = val ?? 0),
                    ),
                    const SizedBox(height: 5),
                    DropdownButtonFormField<int>(
                      value: _education,
                      decoration: const InputDecoration(
                        labelText: "Tingkat Pendidikan Terakhir",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.school),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text("1 - Tidak Sekolah / TK"),
                        ),
                        DropdownMenuItem(value: 2, child: Text("2 - SD")),
                        DropdownMenuItem(value: 3, child: Text("3 - SMP")),
                        DropdownMenuItem(
                          value: 4,
                          child: Text("4 - SMA / SMK"),
                        ),
                        DropdownMenuItem(
                          value: 5,
                          child: Text("5 - Diploma / Kuliah"),
                        ),
                        DropdownMenuItem(
                          value: 6,
                          child: Text("6 - Sarjana / Pascasarjana"),
                        ),
                      ],
                      onChanged: (val) => setState(() => _education = val ?? 4),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      value: _income,
                      decoration: const InputDecoration(
                        labelText: "Kategori Pendapatan Tahunan",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.payments),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 1,
                          child: Text("Skala 1 (Paling Rendah)"),
                        ),
                        DropdownMenuItem(value: 2, child: Text("Skala 2")),
                        DropdownMenuItem(value: 3, child: Text("Skala 3")),
                        DropdownMenuItem(value: 4, child: Text("Skala 4")),
                        DropdownMenuItem(value: 5, child: Text("Skala 5")),
                        DropdownMenuItem(value: 6, child: Text("Skala 6")),
                        DropdownMenuItem(value: 7, child: Text("Skala 7")),
                        DropdownMenuItem(
                          value: 8,
                          child: Text("Skala 8 (Paling Tinggi)"),
                        ),
                      ],
                      onChanged: (val) => setState(() => _income = val ?? 5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // --- TOMBOL SUBMIT ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : sendPrediction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Analisis Risiko Diabetes",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 30),

            // --- PANEL TAMPILAN HASIL ---
            if (resultMessage.isNotEmpty) ...[
              Card(
                elevation: 4,
                color: riskLevel == "Risiko Tinggi"
                    ? Colors.red.shade50
                    : (riskLevel == "Risiko Sedang"
                          ? Colors.orange.shade50
                          : Colors.green.shade50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        riskLevel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: riskLevel == "Risiko Tinggi"
                              ? Colors.red
                              : (riskLevel == "Risiko Sedang"
                                    ? Colors.orange
                                    : Colors.green),
                        ),
                      ),
                      const Divider(height: 20, thickness: 1),
                      Text(
                        resultMessage,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  // Widget helper untuk membuat teks judul bagian/kategori
  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4.0, bottom: 6.0, top: 10.0),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
      ),
    );
  }
}
