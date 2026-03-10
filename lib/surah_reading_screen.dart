import 'package:flutter/material.dart';
import 'theme.dart';

class SurahReadingScreen extends StatelessWidget {
  final int surahNumber;

  const SurahReadingScreen({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Al-Fatihah",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "Surah $surahNumber",
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.0),
        itemCount: 7, // Example 7 ayahs
        separatorBuilder:
            (context, index) => const Divider(height: 48, color: Colors.grey),
        itemBuilder: (context, index) {
          return _buildAyahItem(index + 1);
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomButton(Icons.play_arrow, "Play"),
              _buildBottomButton(Icons.copy, "Copy"),
              _buildBottomButton(Icons.bookmark_border, "Save"),
              _buildBottomButton(Icons.text_increase, "Font"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton(IconData icon, String label) {
    return InkWell(
      onTap: () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahItem(int ayahNumber) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Text(
                "$ayahNumber",
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(Icons.more_horiz, color: AppColors.textGrey),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ",
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 32, // Large Arabic font
            fontWeight: FontWeight.bold,
            color: AppColors.textBlack,
            height: 1.8,
            // fontFamily: 'Amiri' // Can be enabled with google_fonts package
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "In the name of Allah, the Entirely Merciful, the Especially Merciful.",
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textGrey,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
