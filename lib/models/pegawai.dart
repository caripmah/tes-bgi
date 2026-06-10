class Pegawai {
  final String idPersonal;
  final String nama;
  final String jabatan;
  final String unitKerja;
  final String password;
  final String? tanggalLahir;

  Pegawai({
    required this.idPersonal,
    required this.nama,
    required this.jabatan,
    required this.unitKerja,
    required this.password,
    this.tanggalLahir,
  });

  Map<String, dynamic> toMap() {
    return {
      'id_personal': idPersonal,
      'nama': nama,
      'jabatan': jabatan,
      'unit_kerja': unitKerja,
      'password': password,
      'tanggal_lahir': tanggalLahir,
    };
  }

  factory Pegawai.fromMap(Map<String, dynamic> map) {
    return Pegawai(
      idPersonal: map['id_personal'],
      nama: map['nama'],
      jabatan: map['jabatan'],
      unitKerja: map['unit_kerja'],
      password: map['password'],
      tanggalLahir: map['tanggal_lahir'],
    );
  }
}
