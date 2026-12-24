import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/icons/app_icons.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('درباره نکا صدا')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Center(child: Image.asset('assets/icon.png', width: 120, height: 120)),
        const SizedBox(height: 16),
        const Center(child: Text('نکا صدا', style: TextStyle(fontFamily: 'Lalezar', fontSize: 40, color: AppTheme.amberVivid))),
        Center(child: Text('نسخه ${FaNum.fa(AppConstants.appVersion)}', style: const TextStyle(color: Colors.white70))),
        const SizedBox(height: 8),
        Center(child: RichText(text: TextSpan(style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Colors.white70), children: [const TextSpan(text: 'ساخته‌شده با '), const TextSpan(text: '❤️', style: TextStyle(color: AppTheme.danger)), const TextSpan(text: ' برای '), TextSpan(text: 'موسیقی مازنی', style: TextStyle(color: AppTheme.goldLight, fontWeight: FontWeight.w800))]))),
        const SizedBox(height: 24),
        _row('admin', 'سازنده', AppConstants.developer),
        _row('android', 'سازگاری', 'اندروید ۵ تا ۱۷ (API 21–37)'),
        _row('cloud', 'معماری', 'بدون سرور مرکزی — داده‌ها فقط روی دستگاه'),
        _row('lock', 'حریم خصوصی', 'بدون اشتراک‌گذاری آهنگ؛ پخش فقط داخل اپ'),
        _row('info', 'دسترسی اینترنت', 'برای پخش آنلاین و به‌روزرسانی فهرست لازم است'),
        const SizedBox(height: 24),
        Text('تغییرات نسخه ${FaNum.fa(AppConstants.appVersion)}', style: const TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: AppTheme.amberVivid)),
        const SizedBox(height: 12),
        ...[
          'ویژوالایزر FFT واقعی با رنگ حرارتی',
          'انیمیشن چرخش کاور (vinyl) + ذرات معلق',
          'دستیار هوشمند محلی (بدون API)',
          'پلی‌لیست‌های هوشمند خودکار (صبح/عصر/شب)',
          'پیشنهاد آهنگ‌های مشابه',
          'حالت مازندران (صدای محیطی جنگل/دریا/کوه)',
          'کنترل صوتی فارسی',
          'تشخیص حالت کاربر (رانندگی/پیاده‌روی)',
          'Crossfade و Normalization هوشمند',
          'QR Code برای اشتراک‌گذاری پلی‌لیست',
          'چالش‌های موسیقیایی هفتگی',
          'نظر و امتیاز به آهنگ‌ها',
          'Gesture Controls (swipe برای next/prev/volume)',
          'Shake to Shuffle',
          'Proximity Sensor → ولوم استاندارد 85dB',
          'آمار لحظه‌ای + بینش‌های هوشمند',
          'مقایسه با ماه قبل',
          'گزارش حریم خصوصی شفاف',
          'بهینه‌سازی حجم و عملکرد',
        ].map((t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [const AppIcon('check', size: 20, color: AppTheme.amberVivid), const SizedBox(width: 10), Expanded(child: Text(t, style: const TextStyle(fontSize: 14, color: Colors.white70)))]))),
        const SizedBox(height: 24),
        const Text('درباره اپ', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22, color: AppTheme.amberVivid)),
        const SizedBox(height: 8),
        const Text('نکا صدا یک پخش‌کنندهٔ موسیقی مازندرانی است که هدف آن دسترسی به همهٔ موسیقی‌های مازنی در یک اپ است. فهرست آهنگ‌ها به‌صورت زنده از فضای ابری به‌روز می‌شود و پس از دانلود، پخش به‌صورت کاملاً آفلاین انجام می‌گیرد. امکانات شامل اکولایزر واقعی، ویژوالایزر همگام با ریتم، تایمر خواب، حالت رانندگی، پلی‌لیست، آمار و سال‌نما است.', style: TextStyle(color: Colors.white70, height: 1.7)),
      ]),
    );
  }
  Widget _row(String i, String t, String s) {
    return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppTheme.card), child: Row(children: [AppIcon(i, color: AppTheme.amberVivid), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontFamily: 'Lalezar', color: AppTheme.amberVivid, fontSize: 16)), Text(s, style: const TextStyle(color: Colors.white))]))]));
  }
}