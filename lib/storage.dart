import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_project/task.dart';

const String _anahtar = "gorevler";

// İki listeyi tek bir JSON metni olarak cihaza yazar.
Future<void> gorevleriKaydet(List<Gorev> yapilacak, List<Gorev> biten) {
  final String veri = jsonEncode({
    "yapilacak": [for (final g in yapilacak) g.toJson()],
    "biten": [for (final g in biten) g.toJson()],
  });
  return SharedPreferencesAsync().setString(_anahtar, veri);
}

// Daha önce kayıt yoksa null döner.
Future<({List<Gorev> yapilacak, List<Gorev> biten})?> gorevleriYukle() async {
  final String? veri = await SharedPreferencesAsync().getString(_anahtar);
  if (veri == null) return null;

  final Map<String, dynamic> json = jsonDecode(veri);
  List<Gorev> coz(String ad) =>
      [for (final g in json[ad] as List) Gorev.fromJson(g)];

  return (yapilacak: coz("yapilacak"), biten: coz("biten"));
}