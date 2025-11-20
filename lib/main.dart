import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback için
import 'dart:async';
import 'dart:math';
import 'dart:ui'; // ImageFilter için

// NOT: AdMob (Google Ads) paketini ileride eklerseniz burayı açarsınız.
// import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // AdMob kullanacağınız zaman aşağıdaki satırı açarsınız:
  // MobileAds.instance.initialize();

  runApp(const MyApp());
}

// --- 1. MODERN TASARIM SİSTEMİ ---
class AppColors {
  static const Color background = Color(0xFF020617); // Ultra Dark Blue
  static const Color surface = Color(0xFF0F172A); // Slate 900
  static const Color surfaceLight = Color(0xFF1E293B); // Slate 800

  static const Color primary = Color(0xFF0EA5E9); // Sky Blue
  static const Color secondary = Color(0xFF6366F1); // Indigo
  static const Color accent = Color(0xFFF59E0B); // Amber
  static const Color success = Color(0xFF22C55E); // Green
  static const Color error = Color(0xFFEF4444); // Red

  static const Color textMain = Colors.white;
  static const Color textMuted = Color(0xFF94A3B8);
}

// --- 2. REKLAM YÖNETİCİSİ (SİMÜLASYON) ---
class AdManager {
  // Gerçek AdMob ID'leri buraya gelecek
  static String get bannerAdUnitId => 'ca-app-pub-3940256099942544/6300978111';

  static Future<void> showInterstitialAd(VoidCallback onAdDismissed) async {
    // Şu an reklam paketi olmadığı için direkt geçiş yapıyoruz.
    onAdDismissed();
  }
}

// --- 3. VERİ MODELLERİ ---
class Soru {
  final String id;
  final String metin;
  final List<String> secenekler;
  final int dogruCevapIndex;

  Soru({
    required this.id,
    required this.metin,
    required this.secenekler,
    required this.dogruCevapIndex,
  });
}

class Bildirim {
  final String baslik;
  final String icerik;
  final String zaman;
  final bool okunduMu;

  Bildirim({
    required this.baslik,
    required this.icerik,
    required this.zaman,
    this.okunduMu = false,
  });
}

// --- 4. VERİ SERVİSİ ---
class DataService {
  static const List<String> dersler = [
    "Hareket ve Antrenman Bilimleri",
    "Spor ve Sağlık Bilimleri",
    "Sporda Psikososyal Alanlar",
    "Spor Yönetimi",
    "Sporda Öğrenme ve Öğretme",
  ];

  static List<Bildirim> bildirimler = [
    Bildirim(
      baslik: "Sınav Takvimi Açıklandı!",
      icerik:
          "2025 Güz dönemi sınavları 06-07 Aralık tarihlerinde yapılacaktır. Çalışmalarına hız ver!",
      zaman: "2 Saat Önce",
      okunduMu: false,
    ),
    Bildirim(
      baslik: "Yeni Sorular Eklendi",
      icerik:
          "Hareket ve Antrenman Bilimleri dersine ait 50 yeni soru sisteme yüklendi.",
      zaman: "1 Gün Önce",
      okunduMu: true,
    ),
    Bildirim(
      baslik: "Uygulama Güncellemesi",
      icerik:
          "Daha hızlı ve güvenli bir deneyim için altyapımızı güçlendirdik.",
      zaman: "3 Gün Önce",
      okunduMu: true,
    ),
  ];

  static Future<List<Soru>> getSinavSorulari(
    String dersAdi,
    int kademe,
    int denemeNo,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.generate(20, (index) {
      return Soru(
        id: "${dersAdi.substring(0, 3)}-K$kademe-D$denemeNo-$index",
        metin:
            "$dersAdi\n$kademe. KADEME - Deneme $denemeNo\nSoru ${index + 1}\n\nBu içerik telif hakları kapsamında korunmaktadır. İzinsiz paylaşılması yasaktır.",
        secenekler: [
          "A) Seçenek A içeriği.",
          "B) Seçenek B içeriği.",
          "C) Seçenek C içeriği.",
          "D) Seçenek D içeriği.",
          "E) Seçenek E içeriği.",
        ],
        dogruCevapIndex: Random().nextInt(5),
      );
    });
  }
}

// --- GÜVENLİK KATMANI: GİZLİLİK PERDESİ (Saf Flutter Çözümü) ---
class PrivacyGuard extends StatefulWidget {
  final Widget child;
  const PrivacyGuard({super.key, required this.child});

  @override
  State<PrivacyGuard> createState() => _PrivacyGuardState();
}

class _PrivacyGuardState extends State<PrivacyGuard>
    with WidgetsBindingObserver {
  bool _isBlurred = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      // Uygulama arka plana atılırsa ekranı buzla
      _isBlurred =
          (state == AppLifecycleState.inactive ||
          state == AppLifecycleState.paused);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isBlurred)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.black.withOpacity(0.5),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.lock_outline, color: Colors.white, size: 64),
                    SizedBox(height: 16),
                    Text(
                      "Güvenli Mod",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Antrenörlük Cepte',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        primaryColor: AppColors.primary,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.primary,
          selectionColor: Colors.transparent,
          selectionHandleColor: Colors.transparent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
            shadowColor: AppColors.primary.withOpacity(0.4),
          ),
        ),
      ),
      builder: (context, child) => PrivacyGuard(child: child!),
      home: const DashboardScreen(),
    );
  }
}

// --- 5. ANA DASHBOARD EKRANI ---
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Arka Plan Efektleri
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildStatusCard(),
                      const SizedBox(height: 24),
                      Row(
                        children: const [
                          Icon(
                            Icons.grid_view_rounded,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Eğitim Modülleri",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...DataService.dersler.map(
                        (ders) => CourseCard(dersAdi: ders),
                      ),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          children: const [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            SizedBox(height: 8),
                            Text(
                              "YASAL BİLGİLENDİRME",
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Bu uygulama GSB veya Anadolu Üniversitesi'nin resmi uygulaması değildir. Sınava hazırlık amacıyla bağımsız olarak geliştirilmiştir.",
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
                const BannerAdWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Hoş Geldin, Koç",
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              Text(
                "Antrenörlük Cepte",
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white10),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 8),
              ],
            ),
            child: Stack(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textMain,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Sınav Takvimi 2025",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Kalan Süre",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const Text(
                  "15 Gün 4 Saat",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.timer_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }
}

// --- YENİ EKLENEN: BİLDİRİMLER EKRANI ---
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Duyurular & Bildirimler",
          style: TextStyle(
            color: AppColors.textMain,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textMain,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: DataService.bildirimler.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final bildirim = DataService.bildirimler[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: bildirim.okunduMu
                    ? Colors.white.withOpacity(0.05)
                    : AppColors.primary.withOpacity(0.3),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bildirim.okunduMu
                        ? AppColors.surfaceLight
                        : AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bildirim.okunduMu
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: bildirim.okunduMu
                        ? AppColors.textMuted
                        : AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              bildirim.baslik,
                              style: const TextStyle(
                                color: AppColors.textMain,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (!bildirim.okunduMu)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bildirim.icerik,
                        style: TextStyle(
                          color: AppColors.textMuted.withOpacity(0.8),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        bildirim.zaman,
                        style: TextStyle(
                          color: AppColors.textMuted.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// --- 6. AKILLI DERS KARTI ---
class CourseCard extends StatefulWidget {
  final String dersAdi;
  const CourseCard({super.key, required this.dersAdi});

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  int selectedKademe = 1;
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isExpanded
              ? AppColors.primary.withOpacity(0.5)
              : Colors.white.withOpacity(0.05),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (val) => setState(() => isExpanded = val),
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isExpanded ? AppColors.primary : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.book_rounded,
              color: isExpanded ? Colors.white : AppColors.textMuted,
              size: 22,
            ),
          ),
          title: Text(
            widget.dersAdi,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: isExpanded ? Colors.white : AppColors.textMain,
            ),
          ),
          trailing: Icon(
            isExpanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            color: AppColors.textMuted,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  Container(
                    height: 40,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildKademeTab(1, "1. Kademe (Temel)"),
                        _buildKademeTab(2, "2. Kademe (İleri)"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(5, (index) {
                    return _buildExamItem(index + 1);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKademeTab(int kademe, String title) {
    bool isActive = selectedKademe == kademe;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedKademe = kademe;
            HapticFeedback.lightImpact();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isActive ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExamItem(int denemeNo) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuizScreen(
              dersAdi: widget.dersAdi,
              kademe: selectedKademe,
              denemeNo: denemeNo,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.background.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.03)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline_rounded,
                  color: selectedKademe == 1
                      ? AppColors.success
                      : AppColors.accent,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  "Deneme Sınavı $denemeNo",
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// --- 7. GÜVENLİ QUIZ EKRANI ---
class QuizScreen extends StatefulWidget {
  final String dersAdi;
  final int kademe;
  final int denemeNo;

  const QuizScreen({
    super.key,
    required this.dersAdi,
    required this.kademe,
    required this.denemeNo,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with WidgetsBindingObserver {
  List<Soru>? sorular;
  int currentIndex = 0;
  int? selectedOption;
  bool isLocked = false;
  int dogruSayisi = 0;
  int yanlisSayisi = 0;

  Timer? _timer;
  int _durationSeconds = 1800;
  DateTime? _endTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initQuiz();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_endTime != null) {
        final remaining = _endTime!.difference(DateTime.now()).inSeconds;
        if (remaining <= 0) {
          _finishExam();
        } else {
          setState(() {
            _durationSeconds = remaining;
          });
        }
      }
    }
  }

  Future<void> _initQuiz() async {
    final data = await DataService.getSinavSorulari(
      widget.dersAdi,
      widget.kademe,
      widget.denemeNo,
    );
    setState(() {
      sorular = data;
      _endTime = DateTime.now().add(Duration(seconds: _durationSeconds));
    });
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_durationSeconds > 0) {
        setState(() {
          _durationSeconds--;
        });
      } else {
        _finishExam();
      }
    });
  }

  void _finishExam() {
    _timer?.cancel();
    AdManager.showInterstitialAd(() {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            dogru: dogruSayisi,
            yanlis: yanlisSayisi,
            bos: sorular!.length - (dogruSayisi + yanlisSayisi),
            toplamSoru: sorular!.length,
          ),
        ),
      );
    });
  }

  Future<bool> _onWillPop() async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              "Sınavdan Çık?",
              style: TextStyle(color: AppColors.textMain),
            ),
            content: const Text(
              "Çıkarsan ilerlemen kaybolacak ve sınav iptal edilecek.",
              style: TextStyle(color: AppColors.textMuted),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Devam Et'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  'Çıkış Yap',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        )) ??
        false;
  }

  String get timerText {
    int m = _durationSeconds ~/ 60;
    int s = _durationSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (sorular == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    final soru = sorular![currentIndex];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${currentIndex + 1}/${sorular!.length}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _durationSeconds < 300
                      ? AppColors.error.withOpacity(0.2)
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _durationSeconds < 300
                        ? AppColors.error
                        : Colors.white10,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 16,
                      color: _durationSeconds < 300
                          ? AppColors.error
                          : Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      timerText,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _durationSeconds < 300
                            ? AppColors.error
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            LinearProgressIndicator(
              value: (currentIndex + 1) / sorular!.length,
              backgroundColor: AppColors.surface,
              color: AppColors.primary,
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.05),
                        ),
                      ),
                      child: Text(
                        soru.metin,
                        style: const TextStyle(
                          color: AppColors.textMain,
                          fontSize: 18,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...List.generate(5, (index) {
                      bool isSelected = selectedOption == index;
                      bool isCorrect = index == soru.dogruCevapIndex;

                      Color borderColor = Colors.transparent;
                      Color bgColor = AppColors.surface;
                      IconData? icon;

                      if (isLocked) {
                        if (isCorrect) {
                          borderColor = AppColors.success;
                          bgColor = AppColors.success.withOpacity(0.15);
                          icon = Icons.check_circle_rounded;
                        } else if (isSelected) {
                          borderColor = AppColors.error;
                          bgColor = AppColors.error.withOpacity(0.15);
                          icon = Icons.cancel_rounded;
                        }
                      } else if (isSelected) {
                        borderColor = AppColors.primary;
                        bgColor = AppColors.primary.withOpacity(0.15);
                      }

                      return GestureDetector(
                        onTap: isLocked
                            ? null
                            : () {
                                setState(() {
                                  selectedOption = index;
                                  HapticFeedback.selectionClick();
                                });
                              },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isLocked && !isSelected && !isCorrect
                                  ? Colors.transparent
                                  : borderColor.withOpacity(
                                      isSelected || isLocked ? 1 : 0,
                                    ),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isLocked && !isCorrect
                                            ? AppColors.error
                                            : AppColors.primary)
                                      : AppColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Center(
                                  child: Text(
                                    ["A", "B", "C", "D", "E"][index],
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  soru.secenekler[index],
                                  style: TextStyle(
                                    color: isLocked && !isCorrect && !isSelected
                                        ? AppColors.textMuted
                                        : AppColors.textMain,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (icon != null)
                                Icon(icon, color: borderColor, size: 22),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Colors.white10)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    if (!isLocked)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: selectedOption == null
                              ? null
                              : () {
                                  setState(() {
                                    isLocked = true;
                                    if (selectedOption ==
                                        soru.dogruCevapIndex) {
                                      dogruSayisi++;
                                    } else {
                                      yanlisSayisi++;
                                    }
                                    HapticFeedback.mediumImpact();
                                  });
                                },
                          child: const Text(
                            "Cevabı Onayla",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                          ),
                          onPressed: () {
                            if (currentIndex < sorular!.length - 1) {
                              setState(() {
                                currentIndex++;
                                selectedOption = null;
                                isLocked = false;
                              });
                            } else {
                              _finishExam();
                            }
                          },
                          child: Text(
                            currentIndex == sorular!.length - 1
                                ? "Sınavı Bitir"
                                : "Sonraki Soru",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 8. SONUÇ EKRANI ---
class ResultScreen extends StatelessWidget {
  final int dogru, yanlis, bos, toplamSoru;
  const ResultScreen({
    super.key,
    required this.dogru,
    required this.yanlis,
    required this.bos,
    required this.toplamSoru,
  });

  @override
  Widget build(BuildContext context) {
    double puan = (dogru / toplamSoru) * 100;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.8,
                  colors: [AppColors.surfaceLight, AppColors.background],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        TweenAnimationBuilder(
                          tween: Tween<double>(begin: 0, end: puan),
                          duration: const Duration(seconds: 2),
                          builder: (context, value, child) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 180,
                                  height: 180,
                                  child: CircularProgressIndicator(
                                    value: value / 100,
                                    strokeWidth: 15,
                                    backgroundColor: Colors.white10,
                                    color: value >= 70
                                        ? AppColors.success
                                        : AppColors.error,
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "${value.toInt()}",
                                      style: const TextStyle(
                                        fontSize: 56,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textMain,
                                      ),
                                    ),
                                    const Text(
                                      "PUAN",
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 40),
                        Text(
                          puan >= 70
                              ? "Tebrikler Şampiyon! 🏆"
                              : "Pes Etmek Yok! 💪",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          puan >= 70
                              ? "Bu denemeyi başarıyla tamamladın."
                              : "Eksiklerini kapatıp tekrar dene.",
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 40),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statItem("Doğru", dogru, AppColors.success),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.white10,
                              ),
                              _statItem("Yanlış", yanlis, AppColors.error),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.white10,
                              ),
                              _statItem("Boş", bos, AppColors.textMuted),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surfaceLight,
                            ),
                            child: const Text("Ana Menüye Dön"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const BannerAdWidget(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          "$value",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  final bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    // _loadAd(); // Reklam kapalı
  }

  @override
  Widget build(BuildContext context) {
    return _isLoaded
        ? Container(
            alignment: Alignment.center,
            width: double.infinity,
            height: 50,
            child: const SizedBox(),
          )
        : const SizedBox.shrink();
  }
}
