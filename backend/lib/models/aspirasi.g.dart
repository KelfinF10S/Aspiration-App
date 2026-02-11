part of 'aspirasi.dart';

Aspirasi _$AspirasiFromJson(Map<String, dynamic> json) => Aspirasi(
      nomorUnik: json['nomorUnik'] as String,
      namaSiswa: json['namaSiswa'] as String,
      nis: json['nis'] as String,
      keluhan: json['keluhan'] as String,
      isiAspirasi: json['isi_aspirasi'] as String,
      kategori: json['kategori'] as String,
      tanggal: DateTime.parse(json['tanggal'] as String),
      waktu: json['waktu'] as String,
      status: json['status'] as String? ?? 'pending',
    );

Map<String, dynamic> _$AspirasiToJson(Aspirasi instance) => <String, dynamic>{
      'nomorUnik': instance.nomorUnik,
      'namaSiswa': instance.namaSiswa,
      'nis': instance.nis,
      'keluhan': instance.keluhan,
      'isi_aspirasi': instance.isiAspirasi,
      'kategori': instance.kategori,
      'tanggal': instance.tanggal.toIso8601String(),
      'waktu': instance.waktu,
      'status': instance.status,
    };
