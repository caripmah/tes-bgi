import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'absensi_page.dart';
import 'services/database_helper.dart';
import 'theme/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _personalNumberController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  
  // Controller tambahan untuk Register
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _jabatanController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isRegisterMode = false;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _handleSubmit() async {
    String idPersonal = _personalNumberController.text.trim();
    String dob = _dobController.text.trim();

    if (idPersonal.isEmpty || dob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap isi ID dan Tanggal Lahir')),
      );
      return;
    }

    if (_isRegisterMode) {
      // Validasi tambahan untuk Register
      if (_namaController.text.isEmpty || _jabatanController.text.isEmpty || _unitController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Harap lengkapi semua data profil')),
        );
        return;
      }

      var existingPegawai = await _dbHelper.getPegawai(idPersonal);
      if (existingPegawai != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Personal Number sudah terdaftar.')),
        );
        return;
      }

      int result = await _dbHelper.insertPegawai({
        'id_personal': idPersonal,
        'nama': _namaController.text.trim(),
        'jabatan': _jabatanController.text.trim(),
        'unit_kerja': _unitController.text.trim(),
        'password': 'password123',
        'tanggal_lahir': dob,
      });

      if (result > 0) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi Berhasil! Silahkan Login.')),
        );
        setState(() => _isRegisterMode = false);
      }
    } else {
      // PROSES LOGIN
      var pegawai = await _dbHelper.getPegawai(idPersonal);
      if (pegawai != null && pegawai['tanggal_lahir'] == dob) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AbsensiPage(idPersonal: idPersonal)),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data tidak ditemukan atau data salah')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              Image.asset('lib/assets/bgi.png', height: 100),
              const SizedBox(height: 40),
              Text(
                _isRegisterMode ? 'Form Registrasi Pegawai' : 'Selamat Datang, Silahkan Login',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              
              // Field Utama (Muncul di Login & Register)
              _buildTextField(_personalNumberController, 'Personal Number', Icons.person, TextInputType.number),
              const SizedBox(height: 16),
              
              // Field Khusus Register
              if (_isRegisterMode) ...[
                _buildTextField(_namaController, 'Nama Lengkap', Icons.badge, TextInputType.text),
                const SizedBox(height: 16),
                _buildTextField(_jabatanController, 'Jabatan', Icons.work, TextInputType.text),
                const SizedBox(height: 16),
                _buildTextField(_unitController, 'Unit Kerja', Icons.business, TextInputType.text),
                const SizedBox(height: 16),
              ],

              // Field Tanggal Lahir (Muncul di Login & Register)
              TextField(
                controller: _dobController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: InputDecoration(
                  labelText: 'Tanggal Lahir',
                  prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(_isRegisterMode ? 'DAFTAR SEKARANG' : 'LOGIN'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => setState(() => _isRegisterMode = !_isRegisterMode),
                child: Text(_isRegisterMode ? 'Sudah punya akun? Login' : 'Belum punya akun? Registrasi'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, TextInputType type) {
    return TextField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
