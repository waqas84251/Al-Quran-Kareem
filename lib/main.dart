import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:hijri/hijri_calendar.dart';
import 'package:adhan/adhan.dart';
import 'para_list_screen.dart';
import 'para_reader_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'القرآن',
      home: QuranHomeScreen(),
    );
  }
}

class QuranHomeScreen extends StatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  State<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends State<QuranHomeScreen> {
  late String _englishDay;
  late String _englishDate;
  late String _hijriDayMonth;
  late String _hijriYear;

  PrayerTimes? _prayerTimes;
  Prayer? _nextPrayer;
  DateTime? _nextPrayerTime;
  Prayer? _currentPrayer;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _loadAllData();
    // Update the times every minute to keep dynamic timings accurate
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _loadAllData();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _loadAllData() {
    _loadDynamicDates();
    _loadPrayerTimes();
  }

  void _loadDynamicDates() {
    // 1. Gregorian date
    final DateTime now = DateTime.now();
    _englishDay = DateFormat('EEE').format(now);
    _englishDate = DateFormat('dd . MM . yyyy').format(now);

    // 2. Hijri date
    HijriCalendar.setLocal('en');
    final HijriCalendar hijriNow = HijriCalendar.now();
    _hijriDayMonth = "${hijriNow.hDay} ${hijriNow.longMonthName}";
    _hijriYear = "${hijriNow.hYear} Hijri";
  }

  void _loadPrayerTimes() {
    // Updated coordinates to Islamabad as Fajr starts at 5:04 AM there.
    final myCoordinates = Coordinates(33.6844, 73.0479);
    final params = CalculationMethod.karachi.getParameters();
    params.madhab = Madhab.hanafi;
    
    _prayerTimes = PrayerTimes.today(myCoordinates, params);
    _nextPrayer = _prayerTimes?.nextPrayer();
    _currentPrayer = _prayerTimes?.currentPrayer();
    
    if (_nextPrayer != null && _nextPrayer != Prayer.none) {
      _nextPrayerTime = _prayerTimes?.timeForPrayer(_nextPrayer!);
    } else {
      _nextPrayerTime = null;
    }
  }

  String formatTime(DateTime? time) {
    if (time == null) return "--:--";
    return DateFormat('hh:mm').format(time); // Returns e.g. "06:15"
  }
  
  String formatAmPm(DateTime? time) {
    if (time == null) return "";
    return DateFormat('a').format(time); // Returns "AM" or "PM"
  }

  String getPrayerName(Prayer? prayer) {
    if (prayer == null) return "None";
    switch (prayer) {
      case Prayer.fajr: return "Fajr";
      case Prayer.sunrise: return "Sunrise";
      case Prayer.dhuhr: return "Dhuhr";
      case Prayer.asr: return "Asr";
      case Prayer.maghrib: return "Maghrib";
      case Prayer.isha: return "Isha";
      case Prayer.none: return "Done";
    }
  }

  String _getBackgroundImage() {
    if (_prayerTimes == null) return 'assets/images/Gemini_Generated_Image_3q9aq93q9aq93q9a.png';

    final now = DateTime.now();
    
    // Define special times (approximate for Ishraq, Chasht based on sunrise)
    final sunrise = _prayerTimes!.sunrise;
    final ishraqTime = sunrise.add(const Duration(minutes: 15));
    final chashtTime = sunrise.add(const Duration(hours: 2));
    final dhuhr = _prayerTimes!.dhuhr;
    
    // Makruh times: 
    // 1. Sunrise (already handled by checking if before ishraq)
    // 2. Zawwal (approx 10-15 mins before Dhuhr)
    final zawwalTime = dhuhr.subtract(const Duration(minutes: 15));
    // 3. Sunset (handled by Maghrib)

    if (_currentPrayer == Prayer.fajr) {
      return 'assets/images/for fajr prayer.png';
    } else if (now.isAfter(sunrise) && now.isBefore(ishraqTime)) {
      return 'assets/images/makruh waqt k liay.png'; // Sunrise makruh
    } else if (now.isAfter(ishraqTime) && now.isBefore(chashtTime)) {
      return 'assets/images/ishraq prayer time.png';
    } else if (now.isAfter(chashtTime) && now.isBefore(zawwalTime)) {
      return 'assets/images/chasht ki namz k liay.png';
    } else if (now.isAfter(zawwalTime) && now.isBefore(dhuhr)) {
      return 'assets/images/makruh waqt k liay.png'; // Zawwal makruh
    } else if (_currentPrayer == Prayer.dhuhr) {
      return 'assets/images/zuhr k liay.png';
    } else if (_currentPrayer == Prayer.asr) {
      return 'assets/images/asr k prayer.png';
    } else if (_currentPrayer == Prayer.maghrib) {
      return 'assets/images/maghrib time k liay.png';
    } else if (_currentPrayer == Prayer.isha) {
      return 'assets/images/isha k prayer.png';
    }

    // Default background
    return 'assets/images/Gemini_Generated_Image_3q9aq93q9aq93q9a.png';
  }

  Widget _buildPrayerItem(String name, DateTime? time, bool isNext) {
    return Column(
      children: [
        Text(
          name,
          style: TextStyle(
            color: isNext ? const Color(0xFFD4AF37) : Colors.white70,
            fontSize: 13,
            fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              formatTime(time),
              style: TextStyle(
                color: isNext ? const Color(0xFFD4AF37) : Colors.white,
                fontSize: 15,
                fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              formatAmPm(time),
              style: TextStyle(
                color: isNext ? const Color(0xFFD4AF37) : Colors.white70,
                fontSize: 10,
                fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String imageAsset,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    // Beautiful corner shape
    const cardBorderRadius = BorderRadius.all(Radius.circular(30));

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: cardBorderRadius,
        border: Border.all(
          color: const Color(0xFFD4AF37).withOpacity(0.5), // Elegant Gold Border
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.4),
            spreadRadius: 2,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: cardBorderRadius,
        child: Stack(
          children: [
            // Islamic Geometric Corner Elements (Rub El Hizb)
            Positioned(
              top: -20,
              left: -20,
              child: Text(
                '۞',
                style: TextStyle(
                  fontSize: 80,
                  color: const Color(0xFFD4AF37).withOpacity(0.15),
                  height: 1,
                ),
              ),
            ),
            Positioned(
              top: -20,
              right: -20,
              child: Text(
                '۞',
                style: TextStyle(
                  fontSize: 80,
                  color: const Color(0xFFD4AF37).withOpacity(0.15),
                  height: 1,
                ),
              ),
            ),
            Positioned(
              bottom: -20,
              left: -20,
              child: Text(
                '۞',
                style: TextStyle(
                  fontSize: 80,
                  color: const Color(0xFFD4AF37).withOpacity(0.15),
                  height: 1,
                ),
              ),
            ),
            Positioned(
              bottom: -20,
              right: -20,
              child: Text(
                '۞',
                style: TextStyle(
                  fontSize: 80,
                  color: const Color(0xFFD4AF37).withOpacity(0.15),
                  height: 1,
                ),
              ),
            ),
            // Elegant Gold Corner Brackets
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                    left: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                    right: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                    left: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                width: 15,
                height: 15,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                    right: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
                  ),
                ),
              ),
            ),
            // Interactive Card Content
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: cardBorderRadius,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              imageAsset,
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/Gemini_Generated_Image_3q9aq93q9aq93q9a.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.4),
              BlendMode.darken,
            ),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
              // Beautiful Islamic Date Header (Dynamic)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F9D58), Color(0xFF1B5E20)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left Side: English Date & Day
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.calendar_today,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _englishDay,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _englishDate,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    
                    // Vertical Divider
                    Container(
                      height: 30,
                      width: 1,
                      color: Colors.white.withOpacity(0.3),
                    ),

                    // Right Side: Islamic Date (Hijri)
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _hijriDayMonth,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _hijriYear,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.nights_stay,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Dynamic Namaz Timings Widget
              if (_prayerTimes != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(_getBackgroundImage()),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.5),
                        BlendMode.darken,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Current Prayer",
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                getPrayerName(_currentPrayer),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                "Upcoming Prayer",
                                style: TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    getPrayerName(_nextPrayer),
                                    style: const TextStyle(
                                      color: Color(0xFFD4AF37), // Gold accent
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatTime(_nextPrayerTime),
                                    style: const TextStyle(
                                      color: Color(0xFFD4AF37),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    formatAmPm(_nextPrayerTime),
                                    style: const TextStyle(
                                      color: Color(0xFFD4AF37),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      const SizedBox(height: 20),
                      // All today's prayers list
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildPrayerItem("Fajr", _prayerTimes!.fajr, _nextPrayer == Prayer.fajr),
                            const SizedBox(width: 15),
                            _buildPrayerItem("Dhuhr", _prayerTimes!.dhuhr, _nextPrayer == Prayer.dhuhr),
                            const SizedBox(width: 15),
                            _buildPrayerItem("Asr", _prayerTimes!.asr, _nextPrayer == Prayer.asr),
                            const SizedBox(width: 15),
                            _buildPrayerItem("Maghrib", _prayerTimes!.maghrib, _nextPrayer == Prayer.maghrib),
                            const SizedBox(width: 15),
                            _buildPrayerItem("Isha", _prayerTimes!.isha, _nextPrayer == Prayer.isha),
                          ],
                        ),
                      )
                    ],
                  ),
                ),

              // Al Quran Card — full width, bigger size
              Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 50, bottom: 20),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: _buildActionCard(
                    title: "القرآن",
                    imageAsset: "assets/images/Al Quran.png",
                    gradientColors: [const Color(0xFF333333), const Color(0xFF141414)],
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ParaListScreen(),
                        ),
                      );
                      setState(() {}); // Refresh when returning from Para list
                    },
                  ),
                ),
              ),

              // Bookmarks Section - Show below Al Quran card
              _buildBookmarksSection(context),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    ),
  );
}

// Widget to build bookmarks list
Widget _buildBookmarksSection(BuildContext context) {
  final List<Map<String, String>> allParas = ParaListScreen.paras;
  
  return FutureBuilder<List<Map<String, dynamic>>>(
    future: _loadBookmarkedParas(allParas),
    builder: (context, snapshot) {
      if (!snapshot.hasData || snapshot.data!.isEmpty) {
        return const SizedBox.shrink(); 
      }

      final bookmarks = snapshot.data!;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.bookmark, color: Color(0xFFD4AF37), size: 18),
                SizedBox(width: 8),
                Text(
                  'محفوظ کردہ مقامات (Bookmarks)',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 110,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final b = bookmarks[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ParaReaderScreen(
                          assetPath: b['asset']!,
                          title: 'Para ${b['number']} - ${b['urduName']}',
                          arabicTitle: b['arabicStart']!,
                          paraNumber: b['number']!, // Pass paraNumber
                        ),
                      ),
                    ).then((_) => (context as Element).markNeedsBuild()); 
                  },
                  child: Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E2D40), Color(0xFF16213E)],
                      ),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'پارہ ${b['number']} - صفحہ ${b['lastPage']}',
                          style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          b['urduName']!,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    },
  );
}

// Function to scan all Paras for bookmarks
Future<List<Map<String, dynamic>>> _loadBookmarkedParas(List<Map<String, String>> paras) async {
  final prefs = await SharedPreferences.getInstance();
  List<Map<String, dynamic>> bookmarked = [];

  for (var p in paras) {
    // Unique key based on para number
    final paraNum = p['number']!;
    final isBookmarked = prefs.getBool("bookmark_para_$paraNum") ?? false;
    
    if (isBookmarked) {
      final lastPage = (prefs.getInt("last_read_para_$paraNum") ?? 0) + 1;
      final Map<String, dynamic> data = Map<String, dynamic>.from(p);
      data['lastPage'] = lastPage;
      bookmarked.add(data);
    }
  }
  return bookmarked;
}
}
