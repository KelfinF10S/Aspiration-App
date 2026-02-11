import 'package:json_annotation/json_annotation.dart';

part 'aspirasi.g.dart';

@JsonSerializable()
class Aspirasi {
  final String nomorUnik;
  final String namaSiswa;
  final String nis;
  final String keluhan;
  @JsonKey(name: 'isi_aspirasi')
  final String isiAspirasi;
  final String kategori;
  final DateTime tanggal;
  final String waktu;
  final String status;

  Aspirasi({
    required this.nomorUnik,
    required this.namaSiswa,
    required this.nis,
    required this.keluhan,
    required this.isiAspirasi,
    required this.kategori,
    required this.tanggal,
    required this.waktu,
    this.status = 'pending',
  });

  factory Aspirasi.fromJson(Map<String, dynamic> json) =>
      _$AspirasiFromJson(json);
  Map<String, dynamic> toJson() => _$AspirasiToJson(this);
}
