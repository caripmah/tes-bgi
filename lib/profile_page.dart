import 'package:flutter/material.dart';
import 'services/database_helper.dart';
import 'theme/app_colors.dart';

class ProfilePage extends StatefulWidget {
  final String idPersonal;
  const ProfilePage({super.key, required this.idPersonal});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Map<String, dynamic>? _pegawai;

  @override
  void initState() {
    super.initState();
    _fetchPegawai();
  }

  Future<void> _fetchPegawai() async {
    var pegawai = await _dbHelper.getPegawai(widget.idPersonal);
    setState(() {
      _pegawai = pegawai;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Account',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _pegawai == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  // Profile Logo / Avatar
                  const Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(Icons.person, size: 80, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Divider Line
                  const Divider(
                    indent: 48,
                    endIndent: 48,
                    thickness: 1,
                    color: AppColors.grey,
                  ),
                  const SizedBox(height: 24),
                  // Individual Info Boxes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        _buildProfileCard(
                          Icons.badge,
                          'Personal Number',
                          _pegawai!['id_personal'],
                        ),
                        const SizedBox(height: 12),
                        _buildProfileCard(
                          Icons.person_outline,
                          'Nama',
                          _pegawai!['nama'],
                        ),
                        const SizedBox(height: 12),
                        _buildProfileCard(
                          Icons.work_outline,
                          'Jabatan',
                          _pegawai!['jabatan'],
                        ),
                        const SizedBox(height: 12),
                        _buildProfileCard(
                          Icons.business_outlined,
                          'Unit Kerja',
                          _pegawai!['unit_kerja'],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileCard(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
