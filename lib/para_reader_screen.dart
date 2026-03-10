import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ParaReaderScreen extends StatefulWidget {
  final String assetPath;
  final String title;
  final String arabicTitle;
  final String paraNumber; // Para number for consistent key

  const ParaReaderScreen({
    super.key,
    required this.assetPath,
    required this.title,
    required this.arabicTitle,
    required this.paraNumber,
  });

  @override
  State<ParaReaderScreen> createState() => _ParaReaderScreenState();
}

class _ParaReaderScreenState extends State<ParaReaderScreen> {
  String? localFilePath;
  bool isLoading = true;
  int currentPage = 0;
  int totalPages = 0;
  PDFViewController? _pdfController;
  bool _isBookmark = false;
  bool _showUI = true;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _loadPdfAndState();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _loadPdfAndState() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final fileName = widget.assetPath.replaceAll('/', '_').replaceAll(' ', '_');
    final cachedFile = File('${docsDir.path}/$fileName');

    if (!await cachedFile.exists()) {
      final byteData = await rootBundle.load(widget.assetPath);
      await cachedFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    }

    final prefs = await SharedPreferences.getInstance();
    // Use consistent key based on para number
    final lastReadPage = prefs.getInt("last_read_para_${widget.paraNumber}") ?? 0;
    final isPageBookmarked = prefs.getBool("bookmark_para_${widget.paraNumber}") ?? false;

    setState(() {
      localFilePath = cachedFile.path;
      currentPage = lastReadPage;
      _isBookmark = isPageBookmarked;
      isLoading = false;
    });
  }

  Future<void> _saveLastRead(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("last_read_para_${widget.paraNumber}", page);
  }

  Future<void> _toggleBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    final newStatus = !_isBookmark;
    await prefs.setBool("bookmark_para_${widget.paraNumber}", newStatus);
    setState(() => _isBookmark = newStatus);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newStatus ? 'بک مارک محفوظ کر لیا گیا' : 'بک مارک ختم کر دیا گیا'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF16213E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      appBar: _showUI 
        ? AppBar(
            backgroundColor: const Color(0xFF16213E).withOpacity(0.9),
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(widget.arabicTitle, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 13)),
              ],
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(onPressed: _toggleBookmark, icon: Icon(_isBookmark ? Icons.bookmark : Icons.bookmark_border, color: const Color(0xFFD4AF37))),
              Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${currentPage + 1} / $totalPages', style: const TextStyle(color: Colors.white70, fontSize: 14)))),
            ],
          )
        : null,
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFFD4AF37)),
                  SizedBox(height: 20),
                  Text('قرآن مجید لوڈ ہو رہا ہے...', style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            )
          : GestureDetector(
              onTap: () => setState(() => _showUI = !_showUI),
              child: PDFView(
                filePath: localFilePath!,
                enableSwipe: true,
                swipeHorizontal: false, 
                autoSpacing: false,
                pageFling: false, 
                pageSnap: false, 
                defaultPage: currentPage,
                onRender: (pages) => setState(() => totalPages = pages ?? 0),
                onViewCreated: (controller) => _pdfController = controller,
                onPageChanged: (page, total) {
                  setState(() {
                    currentPage = page ?? 0;
                    totalPages = total ?? 0;
                  });
                  _saveLastRead(page ?? 0);
                },
              ),
            ),
      bottomNavigationBar: null, 
    );
  }
}
