import 'package:flutter/material.dart';
import 'package:todo_project/storage.dart';
import 'package:todo_project/task.dart';
import 'package:todo_project/todoitem.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

List<Gorev> Todo = [
  Gorev(baslik: "finallere çalış", kategori: Kategori.ders),
  Gorev(baslik: "koşu yap", kategori: Kategori.spor),
  Gorev(baslik: "kitap oku"),
];
List<Gorev> Complated = [
  Gorev(baslik: " ders çalış", kategori: Kategori.ders),
  Gorev(baslik: "koşu yap", kategori: Kategori.spor),
  Gorev(baslik: "görev tamamla"),
];

const List<String> _aylar = [
  "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
  "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık",
];

class _HomeScreenState extends State<HomeScreen> {
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  // Kayıtlı görevler varsa örnek listelerin yerine onları koyar.
  Future<void> _yukle() async {
    try {
      final kayit = await gorevleriYukle();
      if (kayit != null) {
        Todo = kayit.yapilacak;
        Complated = kayit.biten;
      }
    } catch (e) {
      debugPrint("Görevler yüklenemedi: $e");
    }
    if (mounted) setState(() => _yukleniyor = false);
  }

  // Ekranı günceller ve son hali cihaza yazar.
  void _guncelle(VoidCallback degisiklik) {
    setState(degisiklik);
    gorevleriKaydet(Todo, Complated);
  }

  // İşaretlenen görevi iki liste arasında taşır.
  void _durumDegistir(Gorev gorev, bool tamamlandi) {
    _guncelle(() {
      if (tamamlandi) {
        Todo.remove(gorev);
        Complated.add(gorev);
      } else {
        Complated.remove(gorev);
        Todo.add(gorev);
      }
    });
  }

  void _sil(List<Gorev> liste, Gorev gorev) {
    final int sira = liste.indexOf(gorev);
    _guncelle(() => liste.removeAt(sira));

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text("\"${gorev.baslik}\" silindi"),
        duration: const Duration(seconds: 3),
        showCloseIcon: true,
        action: SnackBarAction(
          label: "Geri al",
          onPressed: () => _guncelle(
            () => liste.insert(sira > liste.length ? liste.length : sira, gorev),
          ),
        ),
      ),
    );
  }

  Future<void> _yeniGorevEkle() async {
    final Gorev? yeni = await Navigator.of(context).push<Gorev>(
      MaterialPageRoute(builder: (context) => const AddNewTaskScreen()),
    );
    if (yeni != null && mounted) {
      _guncelle(() => Todo.add(yeni));
    }
  }

  Widget _liste(List<Gorev> liste, bool tamamlandi) {
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: liste.length,
      itemBuilder: (context, index) {
        final Gorev gorev = liste[index];
        return Dismissible(
          key: ObjectKey(gorev),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _sil(liste, gorev),
          background: const Padding(
            padding: EdgeInsets.only(right: 24),
            child: Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.delete_outline, color: Colors.red),
            ),
          ),
          child: TodoItem(
            gorev: gorev,
            isChecked: tamamlandi,
            onChanged: (value) => _durumDegistir(gorev, value),
          ),
        );
      },
    );
  }

  Widget _baslik(String metin, int adet) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        "$metin ($adet)",
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _bosMesaj(String metin) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(metin, style: const TextStyle(color: Colors.black54)),
      ),
    );
  }

  Widget _ustAlan(double height) {
    final DateTime bugun = DateTime.now();
    return Container(
      width: double.infinity,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Color(0xFF4A3780),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        image: DecorationImage(
          image: AssetImage(
            "lib/assets/images/pawel-czerwinski-FAlYVtV1kRg-unsplash(1).jpg",
          ),
          fit: BoxFit.cover,
        ),
      ),
      // Hafif karartma: yazılar her görselde okunur.
      child: ColoredBox(
        color: const Color(0x40000000),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${bugun.day} ${_aylar[bugun.month - 1]} ${bugun.year}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Todo Listesi",
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final double deviceheight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Column(
        children: [
          _ustAlan(deviceheight / 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              children: [
                _baslik("Yapılacaklar", Todo.length),
                if (Todo.isEmpty) _bosMesaj("Yapılacak görev yok 🎉"),
                _liste(Todo, false),
                const SizedBox(height: 12),
                _baslik("Tamamlandı", Complated.length),
                if (Complated.isEmpty) _bosMesaj("Henüz tamamlanan görev yok"),
                _liste(Complated, true),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _yeniGorevEkle,
                  icon: const Icon(Icons.add),
                  label: const Text("Yeni Görev Ekle"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}