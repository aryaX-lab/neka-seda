import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('درباره نکا صدا')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: Image.asset('assets/icon.png', width: 120, height: 120)),
          const SizedBox(height: 16),
          const Center(child: Text('نکا صدا', style: TextStyle(fontFamily: 'Estedad', fontSize: 32, color: AppTheme.amberVivid))),
          Center(child: Text('نسخه ${FaNum.fa(AppConstants.appVersion)}', style: const TextStyle(color: Colors.white70))),
          const SizedBox(height: 24),
          _row(Icons.person_rounded, 'سازنده', AppConstants.developer),
          _row(Icons.android_rounded, 'سازگاری', 'اندروید ۵ تا ۱۷'),
          _row(Icons.cloud_off_rounded, 'معماری', 'بدون سرور مرکزی'),
          _row(Icons.lock_rounded, 'حریم خصوصی', 'پخش فقط داخل اپ'),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'ساخته‌شده با ❤️ در مازندران',
              style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData i, String t, String s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppTheme.card,
      ),
      child: Row(
        children: [
          Icon(i, color: AppTheme.amberVivid),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: const TextStyle(color: AppTheme.amberVivid, fontSize: 12)),
                Text(s, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}