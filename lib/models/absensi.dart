class Absensi {
  final String idPersonal;
  final String tanggal;
  final String? cekin;
  final String? cekout;

  Absensi({
    required this.idPersonal,
    required this.tanggal,
    this.cekin,
    this.cekout,
  });

  Map<String, dynamic> toMap() {
    return {
      'id_personal': idPersonal,
      'tanggal': tanggal,
      'cekin': cekin,
      'cekout': cekout,
    };
  }

  factory Absensi.fromMap(Map<String, dynamic> map) {
    return Absensi(
      idPersonal: map['id_personal'],
      tanggal: map['tanggal'],
      cekin: map['cekin'],
      cekout: map['cekout'],
    );
  }
}
