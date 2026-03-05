import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'splash_screen.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const TelkomPosterApp());
}

class TelkomPosterApp extends StatelessWidget {
  const TelkomPosterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TelkomAkses - Poster DOW',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFCC1010),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class PetugasItem {
  String jabatan;
  String nama;
  PetugasItem({required this.jabatan, required this.nama});
}

class AppState extends ChangeNotifier {
  String tanggal = "18 FEBRUARI 2026";
  String hariTanggal = "Rabu, 18 Februari 2026";
  String jam = "07.00 WIB s.d selesai";
  String tempat = "Halaman depan Warroom Witel BABEL";
  String pakaian = "Merah putih Telkom Akses";
  String unit = "PT. Telkom Akses Bangka Belitung";
  List<String> agenda = [
    "1. Persiapan barisan Pemimpin APEL memasuki lapangan APEL",
    "2. Laporan Komandan Regu kepada Pemimpin APEL",
    "3. Pembina APEL tiba di Tempat APEL, barisan disiapkan",
    "4. Penghormatan umum kepada Pembina APEL",
    "5. Laporan Pemimpin APEL kepada Pembina APEL, bahwa APEL siap dimulai",
    "6. Mengangkat lagu kebangsaan Indonesia dan Mars Telkom Akses oleh peserta APEL",
    "7. Pencapaian 5 Disiplin Operasi Warrior Dan Inventory & Asset Management Yang Diikuti Oleh Seluruh Peserta Apel Serta Peragaan Roleplay Alat Pelindung Diri Melekat",
    "8. Pengecekan Barisan & Alat Sarker Oleh Pembina Apel Didampingi Senior Leader",
    "9. Amanat Pembina Apel",
    "10. Pembacaan Do'a oleh Petugas",
    "11. Laporan Pemimpin APEL kepada Pembina APEL, bahwa APEL telah selesai",
    "12. Penghormatan umum kepada Pembina APEL",
    "13. Pembina Apel meninggalkan lapangan APEL",
    "14. Yel Yel Akses!",
    "15. APEL Pegawai DOW selesai barisan dibubarkan",
  ];
  List<PetugasItem> petugas = [
    PetugasItem(jabatan: "Pembawa Acara", nama: "Priska Fulianti"),
    PetugasItem(jabatan: "Pembina APEL", nama: "Bpk. Muhammad Fajri Off 1"),
    PetugasItem(jabatan: "Pemimpin APEL", nama: "M Syamsu Abdillah"),
    PetugasItem(jabatan: "Pembaca Do'a", nama: "Prasetyo"),
    PetugasItem(jabatan: "Koordinator DOW", nama: "Aur Duri S"),
    PetugasItem(jabatan: "Pengucapan DOW Inventory", nama: "Denng S"),
    PetugasItem(jabatan: "Peragaan Roleplay Alat Pelindung Diri", nama: "Wanda S"),
  ];
  String koordinator = "Koordinator APEL: HCM & Culture";
  String liputan = "Perlengkapan, Dokumentasi & Liputan: Fiber Expert & Marshall FA dan TAC";
  String pasal49 = "Pasal 49 kewajiban karyawan point D. Mengikuti APEL / upacara kedinasan";
  String catatan = "Untuk pembacara roleplay APD WAJIB MENGGUNAKAN APD LENGKAP (helm, body harnes, sarung tangan safety)\nTertib dan kelancaran APEL mohon kehadirannya 15 menit sebelum acara dimulai";
  File? bgImage;
  void notify() => notifyListeners();
}

// ══════════════════════════════════════════════════════════
//  HOME SCREEN
// ══════════════════════════════════════════════════════════
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  final AppState _appState = AppState();
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isExporting = false;

  late AnimationController _entryCtrl;
  late Animation<double> _appBarSlide, _appBarFade, _bodyFade, _bodySlide, _navSlide;

  late AnimationController _tabCtrl;
  late Animation<double> _tabFade, _tabSlideAnim;

  late AnimationController _exportBtnCtrl;
  late Animation<double> _exportBtnScale;

  late List<AnimationController> _navPressCtrlList;
  late List<Animation<double>> _navScaleList;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      PosterPreviewPage(boundaryKey: _boundaryKey, appState: _appState),
      EditInfoPage(appState: _appState),
      EditAgendaPage(appState: _appState),
      EditPetugasPage(appState: _appState),
      EditCatatanPage(appState: _appState),
    ];

    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _appBarSlide = Tween<double>(begin: -1.0, end: 0.0).animate(CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic)));
    _appBarFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.0, 0.45, curve: Curves.easeIn)));
    _bodyFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.3, 0.75, curve: Curves.easeIn)));
    _bodySlide = Tween<double>(begin: 30.0, end: 0.0).animate(CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic)));
    _navSlide = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _entryCtrl, curve: const Interval(0.45, 1.0, curve: Curves.easeOutBack)));

    _tabCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _tabFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _tabCtrl, curve: Curves.easeOut));
    _tabSlideAnim = Tween<double>(begin: 18.0, end: 0.0).animate(CurvedAnimation(parent: _tabCtrl, curve: Curves.easeOutCubic));

    _exportBtnCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _exportBtnScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.12), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 0.94), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _exportBtnCtrl, curve: Curves.easeOut));

    _navPressCtrlList = List.generate(5, (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 150)));
    _navScaleList = _navPressCtrlList.map((c) => TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.82), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.82, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut))).toList();

    _entryCtrl.forward();
    Future.delayed(const Duration(milliseconds: 700), () { if (mounted) _exportBtnCtrl.forward(); });
    _tabCtrl.value = 1.0;
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _tabCtrl.dispose();
    _exportBtnCtrl.dispose();
    for (final c in _navPressCtrlList) c.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.lightImpact();
    _navPressCtrlList[index].forward(from: 0);
    setState(() => _currentIndex = index);
    _tabCtrl.forward(from: 0);
    if (index == 0) _exportBtnCtrl.forward(from: 0);
  }

  Future<void> _exportPng() async {
    HapticFeedback.mediumImpact();
    String? selectedDirectory = await FilePicker.platform.getDirectoryPath(dialogTitle: 'Pilih Folder Penyimpanan Poster');
    if (selectedDirectory == null) return;
    setState(() { _currentIndex = 0; _isExporting = true; });
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      RenderRepaintBoundary boundary = _boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      final fileName = 'poster_DOW_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('$selectedDirectory/$fileName');
      await file.writeAsBytes(pngBytes);
      if (!mounted) return;
      _showSuccessSheet(file.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal ekspor: $e"), backgroundColor: Colors.red.shade700));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showSuccessSheet(String path) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _SuccessSheet(path: path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ["Preview Poster","Edit Info","Edit Agenda","Edit Petugas","Catatan"];
    final subtitles = ["Lihat & simpan poster DOW","Ubah info waktu & tempat","Kelola susunan acara","Atur daftar petugas","Tambahkan catatan penting"];

    return AnimatedBuilder(
      animation: Listenable.merge([_entryCtrl, _tabCtrl, _exportBtnCtrl, ..._navPressCtrlList]),
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Transform.translate(
            offset: Offset(0, _appBarSlide.value * 80),
            child: Opacity(
              opacity: _appBarFade.value.clamp(0.0, 1.0),
              child: _AnimatedAppBar(
                title: titles[_currentIndex],
                subtitle: subtitles[_currentIndex],
                showExport: _currentIndex == 0,
                isExporting: _isExporting,
                exportBtnScale: _exportBtnScale.value,
                onExport: _exportPng,
                tabIndex: _currentIndex,
              ),
            ),
          ),
        ),
        body: Transform.translate(
          offset: Offset(0, _bodySlide.value),
          child: Opacity(
            opacity: _bodyFade.value.clamp(0.0, 1.0),
            child: FadeTransition(
              opacity: _tabFade,
              child: Transform.translate(
                offset: Offset(0, _tabSlideAnim.value),
                child: IndexedStack(index: _currentIndex, children: _pages),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Transform.translate(
          offset: Offset(0, _navSlide.value * 100),
          child: _AnimatedBottomNav(currentIndex: _currentIndex, navScaleAnims: _navScaleList, onTap: _switchTab),
        ),
      ),
    );
  }
}

// ── Animated AppBar ────────────────────────────────────────
class _AnimatedAppBar extends StatelessWidget {
  final String title, subtitle;
  final bool showExport, isExporting;
  final double exportBtnScale;
  final VoidCallback onExport;
  final int tabIndex;

  const _AnimatedAppBar({required this.title, required this.subtitle, required this.showExport, required this.isExporting, required this.exportBtnScale, required this.onExport, required this.tabIndex});

  static const _gradients = [
    [Color(0xFF7B0000), Color(0xFFCC1010)],
    [Color(0xFF8B0000), Color(0xFFD4200D)],
    [Color(0xFF6D0000), Color(0xFFC01010)],
    [Color(0xFF900000), Color(0xFFD41515)],
    [Color(0xFF750000), Color(0xFFBB0E0E)],
  ];
  static const _tabIcons = [Icons.preview_rounded, Icons.info_rounded, Icons.list_alt_rounded, Icons.people_rounded, Icons.sticky_note_2_rounded];

  @override
  Widget build(BuildContext context) {
    final grad = _gradients[tabIndex.clamp(0, 4)];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: grad),
        boxShadow: [BoxShadow(color: (grad[1] as Color).withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 40, height: 40,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(_tabIcons[tabIndex], key: ValueKey(tabIndex), color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(anim), child: child)),
                  child: Column(
                    key: ValueKey(tabIndex),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 10)),
                    ],
                  ),
                ),
              ),
              if (showExport)
                Transform.scale(
                  scale: exportBtnScale.clamp(0.0, 1.2),
                  child: isExporting
                      ? Container(width: 36, height: 36, padding: const EdgeInsets.all(8), child: const CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : _ExportButton(onTap: onExport),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ExportButton({required this.onTap});
  @override
  State<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<_ExportButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.35), width: 1)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.save_alt_rounded, color: Colors.white, size: 15),
              SizedBox(width: 5),
              Text("Save", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Animated Bottom Nav ───────────────────────────────────
class _AnimatedBottomNav extends StatelessWidget {
  final int currentIndex;
  final List<Animation<double>> navScaleAnims;
  final ValueChanged<int> onTap;

  const _AnimatedBottomNav({required this.currentIndex, required this.navScaleAnims, required this.onTap});

  static const _labels = ["Preview","Info","Agenda","Petugas","Catatan"];
  static const _icons = [Icons.preview_outlined, Icons.info_outline, Icons.list_alt_outlined, Icons.people_outline, Icons.sticky_note_2_outlined];
  static const _activeIcons = [Icons.preview_rounded, Icons.info_rounded, Icons.list_alt_rounded, Icons.people_rounded, Icons.sticky_note_2_rounded];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))]),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (i) {
              final active = currentIndex == i;
              return AnimatedBuilder(
                animation: navScaleAnims[i],
                builder: (_, __) => Transform.scale(
                  scale: navScaleAnims[i].value,
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.symmetric(horizontal: active ? 16 : 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFFCC1010).withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: active ? 1.0 : 0.0),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            builder: (_, t, __) => Transform.scale(
                              scale: 0.85 + 0.15 * t,
                              child: Icon(active ? _activeIcons[i] : _icons[i], size: 22, color: Color.lerp(Colors.grey.shade400, const Color(0xFFCC1010), t)),
                            ),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            child: active
                                ? Padding(padding: const EdgeInsets.only(left: 6), child: Text(_labels[i], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFCC1010))))
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Success Sheet ─────────────────────────────────────────
class _SuccessSheet extends StatefulWidget {
  final String path;
  const _SuccessSheet({required this.path});
  @override
  State<_SuccessSheet> createState() => _SuccessSheetState();
}

class _SuccessSheetState extends State<_SuccessSheet> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _iconScale, _contentFade;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.4, 1.0, curve: Curves.easeIn)));
    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic)));
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Transform.scale(
              scale: _iconScale.value,
              child: Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.green.shade400, Colors.green.shade600], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 38),
              ),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _contentFade,
              child: SlideTransition(
                position: _contentSlide,
                child: Column(children: [
                  const Text("Poster Berhasil Disimpan!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)), child: Text(widget.path, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey.shade600))),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCC1010), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 15), elevation: 0), child: const Text("OK", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)))),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  POSTER PREVIEW
// ══════════════════════════════════════════════════════════
class PosterPreviewPage extends StatelessWidget {
  final GlobalKey boundaryKey;
  final AppState appState;
  const PosterPreviewPage({super.key, required this.boundaryKey, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFD8D8DE),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(child: RepaintBoundary(key: boundaryKey, child: AnimatedBuilder(animation: appState, builder: (context, _) => _PosterCanvas(appState: appState)))),
      ),
    );
  }
}

class _PosterCanvas extends StatelessWidget {
  final AppState appState;
  const _PosterCanvas({required this.appState});

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width - 32;
    final double pw = screenW.clamp(300.0, 500.0);
    return SizedBox(
      width: pw,
      child: Stack(
        children: [
          Positioned.fill(child: appState.bgImage != null ? Image.file(appState.bgImage!, fit: BoxFit.cover, alignment: Alignment.topCenter) : Image.asset('assets/bg_apel_dow.jpg', fit: BoxFit.cover, alignment: Alignment.topCenter)),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_HeroSection(appState: appState, pw: pw), _ContentCard(appState: appState, pw: pw)]),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final AppState appState;
  final double pw;
  const _HeroSection({required this.appState, required this.pw});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: pw * 0.66,
      child: Stack(
        children: [
          Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(0.15), Colors.transparent], begin: Alignment.topCenter, end: Alignment.center))),
          Positioned(top: 0, right: 0, child: Container(
            padding: EdgeInsets.all(pw * 0.02),
            decoration: const BoxDecoration(color: Color(0xFFCC1010), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(14))),
            child: Image.asset('assets/logo_telkom.png', height: pw * 0.08, fit: BoxFit.contain),
          )),
        ],
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final AppState appState;
  final double pw;
  const _ContentCard({required this.appState, required this.pw});

  @override
  Widget build(BuildContext context) {
    final s = pw / 500;
    return Container(
      margin: EdgeInsets.fromLTRB(pw * 0.025, 0, pw * 0.025, pw * 0.025),
      decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 10 * s),
          decoration: const BoxDecoration(color: Color(0xFFCC1010), borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("DISIPLIN OPERASI WARRIOR (DOW)", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13 * s, letterSpacing: 0.4)),
            Text("${appState.unit}, ${appState.hariTanggal} Dimulai", style: TextStyle(color: Colors.white70, fontSize: 9.5 * s, fontStyle: FontStyle.italic)),
          ]),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12 * s, 10 * s, 12 * s, 4 * s),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: appState.agenda.map((a) => Padding(padding: EdgeInsets.only(bottom: 2.5 * s), child: Text(a, style: TextStyle(fontSize: 9.5 * s, height: 1.35, fontWeight: FontWeight.bold)))).toList()),
        ),
        Padding(padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 6 * s), child: const Divider(height: 1, color: Colors.black26)),
        Padding(
          padding: EdgeInsets.fromLTRB(12 * s, 0, 12 * s, 10 * s),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Daftar Petugas Disiplin Operasi Warrior (DOW)", style: TextStyle(color: const Color(0xFFCC1010), fontWeight: FontWeight.w900, fontSize: 10.5 * s)),
            SizedBox(height: 6 * s),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: appState.petugas.asMap().entries.map((e) => Padding(padding: EdgeInsets.only(bottom: 2.5 * s), child: RichText(text: TextSpan(style: TextStyle(fontSize: 8.5 * s, color: Colors.black87, fontWeight: FontWeight.bold), children: [TextSpan(text: "${e.key + 1}. ${e.value.jabatan}", style: const TextStyle(fontWeight: FontWeight.w900)), TextSpan(text: "  :  ${e.value.nama}")])))).toList())),
              SizedBox(width: 8 * s),
              Expanded(flex: 4, child: Container(padding: EdgeInsets.all(8 * s), decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade900, width: 1.5)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _infoRow("Hari/Tanggal", appState.hariTanggal, s),
                _infoRow("Jam", appState.jam, s),
                _infoRow("Tempat", appState.tempat, s),
                _infoRow("Pakaian", appState.pakaian, s),
              ]))),
            ]),
          ]),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(12 * s, 8 * s, 12 * s, 12 * s),
          decoration: const BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.vertical(bottom: Radius.circular(14))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(appState.koordinator, style: TextStyle(fontSize: 8.5 * s, fontWeight: FontWeight.bold)),
            Text(appState.liputan, style: TextStyle(fontSize: 8.5 * s, fontWeight: FontWeight.bold)),
            Padding(padding: EdgeInsets.symmetric(vertical: 5 * s), child: const Divider(height: 1, color: Colors.black26)),
            Text(appState.pasal49, style: TextStyle(fontSize: 8.5 * s, fontWeight: FontWeight.w900)),
            SizedBox(height: 2 * s),
            RichText(text: TextSpan(style: TextStyle(fontSize: 8.5 * s, color: Colors.black87, fontWeight: FontWeight.bold), children: [const TextSpan(text: "Note: ", style: TextStyle(fontWeight: FontWeight.w900)), TextSpan(text: appState.catatan)])),
          ]),
        ),
      ]),
    );
  }

  Widget _infoRow(String key, String val, double s) => Padding(
    padding: EdgeInsets.only(bottom: 2 * s),
    child: RichText(text: TextSpan(style: TextStyle(fontSize: 8.5 * s, color: Colors.black87, fontWeight: FontWeight.bold), children: [TextSpan(text: "$key : ", style: const TextStyle(fontWeight: FontWeight.w900)), TextSpan(text: val)])),
  );
}

// ══════════════════════════════════════════════════════════
//  EDIT PAGES
// ══════════════════════════════════════════════════════════
class EditInfoPage extends StatefulWidget {
  final AppState appState;
  const EditInfoPage({super.key, required this.appState});
  @override
  State<EditInfoPage> createState() => _EditInfoPageState();
}

class _EditInfoPageState extends State<EditInfoPage> {
  late final TextEditingController _tanggal, _hariTanggal, _jam, _tempat, _pakaian, _unit;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final s = widget.appState;
    _tanggal = TextEditingController(text: s.tanggal);
    _hariTanggal = TextEditingController(text: s.hariTanggal);
    _jam = TextEditingController(text: s.jam);
    _tempat = TextEditingController(text: s.tempat);
    _pakaian = TextEditingController(text: s.pakaian);
    _unit = TextEditingController(text: s.unit);
  }

  void _sync() {
    final s = widget.appState;
    s.tanggal = _tanggal.text; s.hariTanggal = _hariTanggal.text; s.jam = _jam.text;
    s.tempat = _tempat.text; s.pakaian = _pakaian.text; s.unit = _unit.text; s.notify();
  }

  Future<void> _pickImage() async {
    final XFile? img = await _picker.pickImage(source: ImageSource.gallery);
    if (img != null) { widget.appState.bgImage = File(img.path); widget.appState.notify(); setState(() {}); }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _SectionHeader(title: "Informasi APEL", icon: Icons.info_outline),
        _Field("Hari & Tanggal Lengkap", _hariTanggal, onChanged: (_) => _sync()),
        _Field("Jam Pelaksanaan", _jam, onChanged: (_) => _sync()),
        _Field("Tempat / Lokasi", _tempat, onChanged: (_) => _sync(), maxLines: 2),
        _Field("Pakaian", _pakaian, onChanged: (_) => _sync()),
        _Field("Nama Unit / Witel", _unit, onChanged: (_) => _sync(), maxLines: 2),
        const SizedBox(height: 4),
        _SectionHeader(title: "Foto Latar Poster", icon: Icons.image_outlined),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 160, width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade300)),
            child: Stack(children: [
              ClipRRect(borderRadius: BorderRadius.circular(13), child: widget.appState.bgImage != null ? Image.file(widget.appState.bgImage!, fit: BoxFit.cover, width: double.infinity, height: double.infinity) : Image.asset('assets/bg_apel_dow.jpg', fit: BoxFit.cover, width: double.infinity, height: double.infinity)),
              Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: LinearGradient(colors: [Colors.black.withOpacity(0.55), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.center))),
              Positioned(bottom: 12, left: 14, child: Row(children: [const Icon(Icons.touch_app, color: Colors.white, size: 16), const SizedBox(width: 6), Text(widget.appState.bgImage != null ? "Tap untuk ganti foto" : "Background default · Tap untuk ganti", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))])),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _RedButton(icon: Icons.upload, label: "Pilih Foto dari Galeri", onPressed: _pickImage)),
          if (widget.appState.bgImage != null) ...[
            const SizedBox(width: 10),
            OutlinedButton.icon(onPressed: () { widget.appState.bgImage = null; widget.appState.notify(); setState(() {}); }, icon: const Icon(Icons.refresh, size: 16), label: const Text("Reset"), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFCC1010), side: const BorderSide(color: Color(0xFFCC1010)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 13))),
          ],
        ]),
        const SizedBox(height: 30),
      ]),
    );
  }
}

class EditAgendaPage extends StatefulWidget {
  final AppState appState;
  const EditAgendaPage({super.key, required this.appState});
  @override
  State<EditAgendaPage> createState() => _EditAgendaPageState();
}

class _EditAgendaPageState extends State<EditAgendaPage> {
  late List<TextEditingController> _ctrls;

  @override
  void initState() {
    super.initState();
    _ctrls = widget.appState.agenda.map((e) => TextEditingController(text: e)).toList();
  }

  void _sync() { widget.appState.agenda = _ctrls.map((c) => c.text).toList(); widget.appState.notify(); }
  void _addItem() { setState(() => _ctrls.add(TextEditingController(text: "${_ctrls.length + 1}. Agenda baru..."))); _sync(); }
  void _removeItem(int i) { setState(() => _ctrls.removeAt(i)); _sync(); }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        itemCount: _ctrls.length,
        onReorder: (old, nw) { setState(() { if (nw > old) nw--; final c = _ctrls.removeAt(old); _ctrls.insert(nw, c); }); _sync(); },
        itemBuilder: (ctx, i) => _AgendaCard(key: ObjectKey(_ctrls[i]), index: i, controller: _ctrls[i], onChanged: (_) => _sync(), onDelete: () => _removeItem(i)),
      )),
      _BottomAddBar(label: "Tambah Agenda", onTap: _addItem),
    ]);
  }
}

class _AgendaCard extends StatelessWidget {
  final int index;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;
  const _AgendaCard({super.key, required this.index, required this.controller, required this.onChanged, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0, margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          const Icon(Icons.drag_handle, color: Colors.grey, size: 20),
          const SizedBox(width: 8),
          Container(width: 26, height: 26, decoration: const BoxDecoration(color: Color(0xFFCC1010), shape: BoxShape.circle), child: Center(child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: controller, maxLines: null, onChanged: onChanged, decoration: const InputDecoration(border: InputBorder.none, hintText: "Isi agenda...", isDense: true), style: const TextStyle(fontSize: 13))),
          IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 20), onPressed: onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36)),
        ]),
      ),
    );
  }
}

class EditPetugasPage extends StatefulWidget {
  final AppState appState;
  const EditPetugasPage({super.key, required this.appState});
  @override
  State<EditPetugasPage> createState() => _EditPetugasPageState();
}

class _EditPetugasPageState extends State<EditPetugasPage> {
  void _addPetugas() { setState(() => widget.appState.petugas.add(PetugasItem(jabatan: "Jabatan Baru", nama: "Nama"))); widget.appState.notify(); }
  void _removePetugas(int i) { setState(() => widget.appState.petugas.removeAt(i)); widget.appState.notify(); }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: ListView.builder(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), itemCount: widget.appState.petugas.length, itemBuilder: (ctx, i) {
        final p = widget.appState.petugas[i];
        return _PetugasCard(key: ObjectKey(p), index: i, petugas: p, onChanged: () => widget.appState.notify(), onDelete: () => _removePetugas(i));
      })),
      _BottomAddBar(label: "Tambah Petugas", onTap: _addPetugas, icon: Icons.person_add),
    ]);
  }
}

class _PetugasCard extends StatefulWidget {
  final int index;
  final PetugasItem petugas;
  final VoidCallback onChanged, onDelete;
  const _PetugasCard({super.key, required this.index, required this.petugas, required this.onChanged, required this.onDelete});
  @override
  State<_PetugasCard> createState() => _PetugasCardState();
}

class _PetugasCardState extends State<_PetugasCard> {
  late TextEditingController _jabCtrl, _namaCtrl;
  @override
  void initState() { super.initState(); _jabCtrl = TextEditingController(text: widget.petugas.jabatan); _namaCtrl = TextEditingController(text: widget.petugas.nama); }
  @override
  void dispose() { _jabCtrl.dispose(); _namaCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0, margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle), child: Center(child: Text("${widget.index + 1}", style: const TextStyle(color: Color(0xFFCC1010), fontWeight: FontWeight.w800, fontSize: 15)))),
          const SizedBox(width: 12),
          Expanded(child: Column(children: [
            TextField(controller: _jabCtrl, onChanged: (v) { widget.petugas.jabatan = v; widget.onChanged(); }, decoration: InputDecoration(labelText: "Jabatan", isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), filled: true, fillColor: Colors.grey.shade50), style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            TextField(controller: _namaCtrl, onChanged: (v) { widget.petugas.nama = v; widget.onChanged(); }, decoration: InputDecoration(labelText: "Nama", isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), filled: true, fillColor: Colors.grey.shade50), style: const TextStyle(fontSize: 13)),
          ])),
          const SizedBox(width: 4),
          IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300), onPressed: widget.onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, minHeight: 36)),
        ]),
      ),
    );
  }
}

class EditCatatanPage extends StatefulWidget {
  final AppState appState;
  const EditCatatanPage({super.key, required this.appState});
  @override
  State<EditCatatanPage> createState() => _EditCatatanPageState();
}

class _EditCatatanPageState extends State<EditCatatanPage> {
  late final TextEditingController _koordinator, _liputan, _pasal49, _catatan;

  @override
  void initState() {
    super.initState();
    final s = widget.appState;
    _koordinator = TextEditingController(text: s.koordinator);
    _liputan = TextEditingController(text: s.liputan);
    _pasal49 = TextEditingController(text: s.pasal49);
    _catatan = TextEditingController(text: s.catatan);
  }

  void _sync() { final s = widget.appState; s.koordinator = _koordinator.text; s.liputan = _liputan.text; s.pasal49 = _pasal49.text; s.catatan = _catatan.text; s.notify(); }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _SectionHeader(title: "Catatan & Info Tambahan", icon: Icons.sticky_note_2_outlined),
        _Field("Koordinator APEL", _koordinator, onChanged: (_) => _sync()),
        _Field("Perlengkapan / Liputan", _liputan, onChanged: (_) => _sync(), maxLines: 3),
        _Field("Referensi Pasal", _pasal49, onChanged: (_) => _sync(), maxLines: 2),
        _Field("Catatan / Note", _catatan, onChanged: (_) => _sync(), maxLines: 5),
        const SizedBox(height: 30),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ══════════════════════════════════════════════════════════
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFFCC1010), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Colors.white, size: 16)),
        const SizedBox(width: 12),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLines;
  const _Field(this.label, this.controller, {required this.onChanged, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(controller: controller, maxLines: maxLines, onChanged: onChanged, decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), filled: true, fillColor: Colors.grey.shade50), style: const TextStyle(fontSize: 14)),
    );
  }
}

class _RedButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _RedButton({required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(onPressed: onPressed, icon: Icon(icon, size: 16), label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCC1010), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0));
  }
}

class _BottomAddBar extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;
  const _BottomAddBar({required this.label, required this.onTap, this.icon = Icons.add});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, -2))]),
      child: SafeArea(top: false, child: ElevatedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCC1010), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0))),
    );
  }
}