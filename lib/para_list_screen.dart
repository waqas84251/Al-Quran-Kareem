import 'dart:io';
import 'package:flutter/material.dart';
import 'para_reader_screen.dart';

class ParaListScreen extends StatelessWidget {
  const ParaListScreen({super.key});

  // List of all 30 Paras — tamam Paras ke PDF assets available hain
  static const List<Map<String, String>> paras = [
    {'number': '1',  'urduName': 'الم',                   'arabicStart': 'الم ذَٰلِكَ الْكِتَابُ',          'surahRange': 'Al-Fatihah – Al-Baqarah (1-141)',           'asset': 'assets/chapters/Chapter01.pdf', 'available': 'true'},
    {'number': '2',  'urduName': 'سَيَقُولُ',             'arabicStart': 'سَيَقُولُ السُّفَهَاءُ',           'surahRange': 'Al-Baqarah (142-252)',                       'asset': 'assets/chapters/Chapter02.pdf', 'available': 'true'},
    {'number': '3',  'urduName': 'تِلْكَ الرُّسُلُ',     'arabicStart': 'تِلْكَ الرُّسُلُ',                 'surahRange': 'Al-Baqarah (253) – Aal-Imran (91)',          'asset': 'assets/chapters/Chapter03.pdf', 'available': 'true'},
    {'number': '4',  'urduName': 'لَنْ تَنَالُوا',        'arabicStart': 'لَنْ تَنَالُوا الْبِرَّ',          'surahRange': 'Aal-Imran (92) – An-Nisa (23)',              'asset': 'assets/chapters/Chapter04.pdf', 'available': 'true'},
    {'number': '5',  'urduName': 'وَالْمُحْصَنَاتُ',     'arabicStart': 'وَالْمُحْصَنَاتُ مِنَ',            'surahRange': 'An-Nisa (24-147)',                           'asset': 'assets/chapters/Chapter05.pdf', 'available': 'true'},
    {'number': '6',  'urduName': 'لَا يُحِبُّ اللَّهُ',  'arabicStart': 'لَا يُحِبُّ اللَّهُ',              'surahRange': "An-Nisa (148) – Al-Ma'idah (81)",            'asset': 'assets/chapters/Chapter06.pdf', 'available': 'true'},
    {'number': '7',  'urduName': 'وَإِذَا سَمِعُوا',     'arabicStart': 'وَإِذَا سَمِعُوا مَا',             'surahRange': "Al-Ma'idah (82) – Al-An'am (110)",           'asset': 'assets/chapters/Chapter07.pdf', 'available': 'true'},
    {'number': '8',  'urduName': 'وَلَوْ أَنَّنَا',      'arabicStart': 'وَلَوْ أَنَّنَا أَنزَلْنَا',       'surahRange': "Al-An'am (111) – Al-A'raf (87)",             'asset': 'assets/chapters/Chapter08.pdf', 'available': 'true'},
    {'number': '9',  'urduName': 'قَالَ الْمَلَأُ',      'arabicStart': 'قَالَ الْمَلَأُ',                  'surahRange': "Al-A'raf (88-206) – Al-Anfal (40)",          'asset': 'assets/chapters/Chapter09.pdf', 'available': 'true'},
    {'number': '10', 'urduName': 'وَاعْلَمُوا',           'arabicStart': 'وَاعْلَمُوا أَنَّمَا',             'surahRange': 'Al-Anfal (41) – At-Tawbah (92)',             'asset': 'assets/chapters/Chapter10.pdf', 'available': 'true'},
    {'number': '11', 'urduName': 'يَعْتَذِرُونَ',         'arabicStart': 'يَعْتَذِرُونَ إِلَيْكُمْ',         'surahRange': 'At-Tawbah (93) – Hud (5)',                   'asset': 'assets/chapters/Chapter11.pdf', 'available': 'true'},
    {'number': '12', 'urduName': 'وَمَا مِنْ دَابَّةٍ',  'arabicStart': 'وَمَا مِنْ دَابَّةٍ',              'surahRange': 'Hud (6-123) – Yusuf (52)',                   'asset': 'assets/chapters/Chapter12.pdf', 'available': 'true'},
    {'number': '13', 'urduName': 'وَمَا أُبَرِّئُ',      'arabicStart': 'وَمَا أُبَرِّئُ نَفْسِي',          'surahRange': 'Yusuf (53-111) – Ibrahim (52)',               'asset': 'assets/chapters/Chapter13.pdf', 'available': 'true'},
    {'number': '14', 'urduName': 'رُبَمَا',               'arabicStart': 'رُبَمَا يَوَدُّ',                  'surahRange': 'Al-Hijr – An-Nahl (128)',                    'asset': 'assets/chapters/Chapter14.pdf', 'available': 'true'},
    {'number': '15', 'urduName': 'سُبْحَانَ الَّذِي',    'arabicStart': 'سُبْحَانَ الَّذِي',                'surahRange': 'Al-Isra – Al-Kahf (74)',                     'asset': 'assets/chapters/Chapter15.pdf', 'available': 'true'},
    {'number': '16', 'urduName': 'قَالَ أَلَمْ',          'arabicStart': 'قَالَ أَلَمْ أَقُلْ',              'surahRange': 'Al-Kahf (75-110) – Ta-Ha (135)',             'asset': 'assets/chapters/Chapter16.pdf', 'available': 'true'},
    {'number': '17', 'urduName': 'اقْتَرَبَ',             'arabicStart': 'اقْتَرَبَ لِلنَّاسِ',              'surahRange': 'Al-Anbiya – Al-Hajj (78)',                   'asset': 'assets/chapters/Chapter17.pdf', 'available': 'true'},
    {'number': '18', 'urduName': 'قَدْ أَفْلَحَ',        'arabicStart': 'قَدْ أَفْلَحَ الْمُؤْمِنُونَ',    'surahRange': "Al-Mu'minun – Al-Furqan (20)",               'asset': 'assets/chapters/Chapter18.pdf', 'available': 'true'},
    {'number': '19', 'urduName': 'وَقَالَ الَّذِينَ',    'arabicStart': 'وَقَالَ الَّذِينَ',                'surahRange': 'Al-Furqan (21-77) – An-Naml (55)',           'asset': 'assets/chapters/Chapter19.pdf', 'available': 'true'},
    {'number': '20', 'urduName': 'أَمَّنْ خَلَقَ',       'arabicStart': 'أَمَّنْ خَلَقَ السَّمَاوَاتِ',    'surahRange': 'An-Naml (56-93) – Al-Ankabut (45)',          'asset': 'assets/chapters/Chapter20.pdf', 'available': 'true'},
    {'number': '21', 'urduName': 'اتْلُ مَا أُوحِيَ',   'arabicStart': 'اتْلُ مَا أُوحِيَ',                'surahRange': 'Al-Ankabut (46-69) – Al-Ahzab (30)',         'asset': 'assets/chapters/Chapter21.pdf', 'available': 'true'},
    {'number': '22', 'urduName': 'وَمَنْ يَقْنُتْ',      'arabicStart': 'وَمَنْ يَقْنُتْ مِنكُنَّ',         'surahRange': 'Al-Ahzab (31-73) – Ya-Sin (27)',             'asset': 'assets/chapters/Chapter22.pdf', 'available': 'true'},
    {'number': '23', 'urduName': 'وَمَا لِيَ',            'arabicStart': 'وَمَا لِيَ لَا أَعْبُدُ',          'surahRange': 'Ya-Sin (28-83) – Az-Zumar (31)',             'asset': 'assets/chapters/Chapter23.pdf', 'available': 'true'},
    {'number': '24', 'urduName': 'فَمَنْ أَظْلَمُ',      'arabicStart': 'فَمَنْ أَظْلَمُ مِمَّن',           'surahRange': 'Az-Zumar (32-75) – Fussilat (46)',           'asset': 'assets/chapters/Chapter24.pdf', 'available': 'true'},
    {'number': '25', 'urduName': 'إِلَيْهِ يُرَدُّ',     'arabicStart': 'إِلَيْهِ يُرَدُّ',                 'surahRange': 'Fussilat (47-54) – Al-Jathiyah (37)',        'asset': 'assets/chapters/Chapter25.pdf', 'available': 'true'},
    {'number': '26', 'urduName': 'حم',                    'arabicStart': 'حم عسق',                          'surahRange': 'Al-Ahqaf – Adh-Dhariyat (30)',               'asset': 'assets/chapters/Chapter26.pdf', 'available': 'true'},
    {'number': '27', 'urduName': 'قَالَ فَمَا خَطْبُكُمْ','arabicStart': 'قَالَ فَمَا خَطْبُكُمْ',          'surahRange': 'Adh-Dhariyat (31-60) – Al-Hadid (29)',       'asset': 'assets/chapters/Chapter27.pdf', 'available': 'true'},
    {'number': '28', 'urduName': 'قَدْ سَمِعَ اللَّهُ',  'arabicStart': 'قَدْ سَمِعَ اللَّهُ',              'surahRange': 'Al-Mujadila – At-Tahrim (12)',               'asset': 'assets/chapters/Chapter28.pdf', 'available': 'true'},
    {'number': '29', 'urduName': 'تَبَارَكَ الَّذِي',    'arabicStart': 'تَبَارَكَ الَّذِي',                'surahRange': 'Al-Mulk – Al-Mursalat (50)',                 'asset': 'assets/chapters/Chapter29.pdf', 'available': 'true'},
    {'number': '30', 'urduName': 'عَمَّ',                  'arabicStart': 'عَمَّ يَتَسَاءَلُونَ',             'surahRange': 'An-Naba – An-Nas',                           'asset': 'assets/chapters/Chapter30.pdf', 'available': 'true'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Al Quran - القرآن الكريم',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '30 Paras',
              style: TextStyle(color: Color(0xFFD4AF37), fontSize: 12),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: paras.length,
        itemBuilder: (context, index) {
          final para = paras[index];
          final isAvailable = para['available'] == 'true';
          return _buildParaCard(context, para, isAvailable);
        },
      ),
    );
  }

  Widget _buildParaCard(BuildContext context, Map<String, String> para, bool isAvailable) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isAvailable
              ? [const Color(0xFF1E2D40), const Color(0xFF16213E)]
              : [const Color(0xFF1A1A1A), const Color(0xFF111111)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAvailable
              ? const Color(0xFFD4AF37).withOpacity(0.5)
              : Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isAvailable
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ParaReaderScreen(
                        assetPath: para['asset']!,
                        title: 'Para ${para['number']} - ${para['urduName']}',
                        arabicTitle: para['arabicStart']!,
                        paraNumber: para['number']!, 
                      ),
                    ),
                  );
                }
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('یہ پارہ جلد آرہا ہے — Coming Soon!'),
                      backgroundColor: Color(0xFF16213E),
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Para Number Circle
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isAvailable
                        ? const Color(0xFFD4AF37).withOpacity(0.15)
                        : Colors.white.withOpacity(0.05),
                    border: Border.all(
                      color: isAvailable
                          ? const Color(0xFFD4AF37)
                          : Colors.white24,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      para['number']!,
                      style: TextStyle(
                        color: isAvailable ? const Color(0xFFD4AF37) : Colors.white38,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Para Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Para ${para['number']}',
                            style: TextStyle(
                              color: isAvailable ? Colors.white : Colors.white38,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isAvailable)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white10,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Coming Soon',
                                style: TextStyle(color: Colors.white38, fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        para['surahRange']!,
                        style: TextStyle(
                          color: isAvailable ? Colors.white60 : Colors.white24,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arabic Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      para['urduName']!,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: isAvailable ? const Color(0xFFD4AF37) : Colors.white24,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isAvailable)
                      const Icon(Icons.arrow_forward_ios, color: Color(0xFFD4AF37), size: 14),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
