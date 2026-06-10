import 'package:bgi/login_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'profile_page.dart';
import 'services/database_helper.dart';
import 'theme/app_colors.dart';

class AbsensiPage extends StatefulWidget {
  final String idPersonal;
  const AbsensiPage({super.key, required this.idPersonal});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  DateTime _selectedDate = DateTime.now();
  String _currentTime = '';
  String _cekinTime = '--:--';
  String _cekoutTime = '--:--';
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _updateTime();
    _fetchAbsensi();
  }

  void _updateTime() {
    if (!mounted) return;
    setState(() {
      _currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    });
    Future.delayed(const Duration(seconds: 1), _updateTime);
  }

  Future<void> _fetchAbsensi() async {
    String dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    var absensi = await _dbHelper.getAbsensi(widget.idPersonal, dateStr);
    if (absensi != null) {
      setState(() {
        _cekinTime = absensi['cekin'] ?? '--:--';
        _cekoutTime = absensi['cekout'] ?? '--:--';
      });
    } else {
      setState(() {
        _cekinTime = '--:--';
        _cekoutTime = '--:--';
      });
    }
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
    _fetchAbsensi();
  }

  Future<void> _handleCekin() async {
    String dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String timeStr = DateFormat('HH:mm').format(DateTime.now());

    var existing = await _dbHelper.getAbsensi(widget.idPersonal, dateStr);
    if (existing != null && existing['cekin'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda sudah absen masuk hari ini')),
      );
      return;
    }

    await _dbHelper.insertAbsensi({
      'id_personal': widget.idPersonal,
      'tanggal': dateStr,
      'cekin': timeStr,
      'cekout': null,
    });

    _fetchAbsensi();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Berhasil Absen Masuk')));
    }
  }

  Future<void> _handleCekout() async {
    String dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    String timeStr = DateFormat('HH:mm').format(DateTime.now());

    var existing = await _dbHelper.getAbsensi(widget.idPersonal, dateStr);
    if (existing == null || existing['cekin'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda belum absen masuk hari ini')),
      );
      return;
    }

    if (existing['cekout'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda sudah absen pulang hari ini')),
      );
      return;
    }

    await _dbHelper.updateAbsensi({
      'id_personal': widget.idPersonal,
      'tanggal': dateStr,
      'cekout': timeStr,
    });

    _fetchAbsensi();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Berhasil Absen Pulang')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Absen', style: TextStyle(color: AppColors.primary)),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.logout, color: AppColors.primary),
          onPressed: () {
            // Logout: Kembali ke halaman Login dan hapus history navigasi
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false,
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: AppColors.primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProfilePage(idPersonal: widget.idPersonal),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Date Navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeDate(-1),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeDate(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Current Date and Time
          Text(
            DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Text(
            _currentTime,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          // Status Boxes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatusBox(
                    'Masuk',
                    _cekinTime,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatusBox(
                    'Pulang',
                    _cekoutTime,
                    AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Bottom Action Buttons
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Text(
                  'Pastikan Lokasi Anda Berada Di Kantor !',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
                _buildActionButton(
                  'Absen Masuk',
                  AppColors.primary,
                  Icons.login,
                  _handleCekin,
                ),
                const SizedBox(height: 12),
                _buildActionButton(
                  'Absen Pulang',
                  AppColors.orange,
                  Icons.logout,
                  _handleCekout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatusBox(String title, String time, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Icon(Icons.calendar_month, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 24),
          ],
        ),
      ),
    );
  }
}
