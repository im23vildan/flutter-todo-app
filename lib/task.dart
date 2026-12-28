import 'package:flutter/material.dart';

enum Kategori {
  ders("Ders", Icons.book_outlined),
  spor("Spor", Icons.directions_run),
  diger("Diğer", Icons.event_note_outlined);

  const Kategori(this.ad, this.ikon);
  final String ad;
  final IconData ikon;
}

class Gorev {
  Gorev({
    required this.baslik,
    this.kategori = Kategori.diger,
    this.tarih,
    this.saat,
    this.not = "",
  });

  final String baslik;
  final Kategori kategori;
  final DateTime? tarih;
  final TimeOfDay? saat;
  final String not;

  // Cihaza yazmak için metne çevrilebilir hale getirir.
  Map<String, dynamic> toJson() => {
        "baslik": baslik,
        "kategori": kategori.name,
        "tarih": tarih?.toIso8601String(),
        "saat": saat == null ? null : saat!.hour * 60 + saat!.minute,
        "not": not,
      };

  factory Gorev.fromJson(Map<String, dynamic> json) {
    final int? dakika = json["saat"];
    return Gorev(
      baslik: json["baslik"],
      kategori: Kategori.values.byName(json["kategori"]),
      tarih: json["tarih"] == null ? null : DateTime.parse(json["tarih"]),
      saat: dakika == null
          ? null
          : TimeOfDay(hour: dakika ~/ 60, minute: dakika % 60),
      not: json["not"],
    );
  }
}

String tarihYaz(DateTime t) =>
    "${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year}";

class AddNewTaskScreen extends StatefulWidget {
  const AddNewTaskScreen({super.key});

  @override
  State<AddNewTaskScreen> createState() => _AddNewTaskScreenState();
}

class _AddNewTaskScreenState extends State<AddNewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _baslikController = TextEditingController();
  final _notController = TextEditingController();

  Kategori _kategori = Kategori.diger;
  DateTime? _tarih;
  TimeOfDay? _saat;

  @override
  void dispose() {
    _baslikController.dispose();
    _notController.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final DateTime bugun = DateUtils.dateOnly(DateTime.now());
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: _tarih ?? bugun,
      firstDate: bugun,
      lastDate: DateTime(bugun.year + 5),
    );
    if (secilen != null && mounted) setState(() => _tarih = secilen);
  }

  Future<void> _saatSec() async {
    final TimeOfDay? secilen = await showTimePicker(
      context: context,
      initialTime: _saat ?? TimeOfDay.now(),
    );
    if (secilen != null && mounted) setState(() => _saat = secilen);
  }

  void _kaydet() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      Gorev(
        baslik: _baslikController.text.trim(),
        kategori: _kategori,
        tarih: _tarih,
        saat: _saat,
        not: _notController.text.trim(),
      ),
    );
  }

  InputDecoration _kutu(String ipucu) {
    return InputDecoration(
      hintText: ipucu,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _etiket(String metin) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        metin,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
    );
  }

  Widget _secici(String etiket, String deger, IconData ikon, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _etiket(etiket),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(ikon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(deger, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _ustAlan() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Color(0xFF4A3780),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        image: DecorationImage(
          image: AssetImage(
            "lib/assets/images/pawel-czerwinski-FAlYVtV1kRg-unsplash(1).jpg",
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: ColoredBox(
        color: const Color(0x40000000),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
            child: Row(
              children: [
                // Başlığın tam ortada durması için kapat butonu kadar boşluk.
                const SizedBox(width: 48),
                const Expanded(
                  child: Text(
                    "Yeni Görev Ekle",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: "Kapat",
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white, size: 32),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _ustAlan(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _etiket("Görev İsmi"),
                    TextFormField(
                      controller: _baslikController,
                      decoration: _kutu("Örn. ders çalış"),
                      textInputAction: TextInputAction.next,
                      validator: (value) => (value == null || value.trim().isEmpty)
                          ? "Görev ismi boş olamaz"
                          : null,
                    ),
                    _etiket("Kategori"),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in Kategori.values)
                          ChoiceChip(
                            avatar: Icon(k.ikon, size: 18),
                            label: Text(k.ad),
                            showCheckmark: false,
                            selected: _kategori == k,
                            onSelected: (_) => setState(() => _kategori = k),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _secici(
                            "Tarih",
                            _tarih == null ? "Tarih seç" : tarihYaz(_tarih!),
                            Icons.calendar_month,
                            _tarihSec,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _secici(
                            "Zaman",
                            _saat == null ? "Saat seç" : _saat!.format(context),
                            Icons.access_time,
                            _saatSec,
                          ),
                        ),
                      ],
                    ),
                    _etiket("Notlar"),
                    TextFormField(
                      controller: _notController,
                      maxLines: 5,
                      decoration: _kutu("Not ekle (isteğe bağlı)"),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _kaydet,
                  child: const Text("Kaydet"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}