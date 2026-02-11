import '../database.dart';
import '../models/aspirasi.dart';

class AspirasiHandler {
  Future<bool> submitAspirasi(Aspirasi aspirasi) async {
    try {
      final validationErrors = _validateAspirasiData(aspirasi);
      if (validationErrors.isNotEmpty) {
        print('Validation errors: $validationErrors');
        return false;
      }

      final result = await DatabaseHelper().saveAspirasi(aspirasi);
      return result;
    } catch (e) {
      print('Error submitting aspirasi: $e');
      return false;
    }
  }

  List<String> _validateAspirasiData(Aspirasi aspirasi) {
    final errors = <String>[];

    if (aspirasi.nomorUnik.isEmpty) {
      errors.add('Nomor unik tidak boleh kosong');
    } else if (!RegExp(r'^ASP-\d{6}$').hasMatch(aspirasi.nomorUnik)) {
      errors.add('Format nomor unik tidak valid (harus ASP-XXXXXX)');
    }

    if (aspirasi.namaSiswa.isEmpty) {
      errors.add('Nama siswa tidak boleh kosong');
    } else if (aspirasi.namaSiswa.length < 2) {
      errors.add('Nama siswa minimal 2 karakter');
    }

    if (aspirasi.nis.isEmpty) {
      errors.add('NIS tidak boleh kosong');
    } else if (!RegExp(r'^\d{1,20}$').hasMatch(aspirasi.nis)) {
      errors.add('NIS harus berupa angka');
    }

    if (aspirasi.keluhan.isEmpty) {
      errors.add('Keluhan tidak boleh kosong');
    } else if (aspirasi.keluhan.length < 5) {
      errors.add('Keluhan minimal 5 karakter');
    }

    if (aspirasi.isiAspirasi.isEmpty) {
      errors.add('Isi aspirasi tidak boleh kosong');
    } else if (aspirasi.isiAspirasi.length < 10) {
      errors.add('Isi aspirasi minimal 10 karakter');
    }


    if (aspirasi.waktu.isEmpty) {
      errors.add('Waktu tidak boleh kosong');
    } else if (!RegExp(r'^\d{2}:\d{2}:\d{2}$').hasMatch(aspirasi.waktu)) {
      errors.add('Format waktu tidak valid (harus HH:MM:SS)');
    }

    return errors;
  }

  Future<List<Aspirasi>> getAllAspirasi() async {
    try {
      final aspirasiList = await DatabaseHelper().loadAllAspirasi();
      return aspirasiList;
    } catch (e) {
      print('Error getting aspirasi: $e');
      return [];
    }
  }
}
