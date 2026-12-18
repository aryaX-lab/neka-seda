# نکا صدا (Neka Seda)

پخش‌کننده موسیقی مازنی ساخته‌شده با Flutter — بدون سرور بک‌اند، بدون لاگین،
بدون آنالیتیکس. تمام داده‌های کاربر روی دستگاه ذخیره می‌شود.

**توسعه‌دهنده:** Melika

---

## ساختار پوشه روی هاست

فایل‌ها باید روی یک هاست دانلود استاتیک (HTTPS) با این ساختار قرار بگیرند:

```
/playlist.json
/audio/{id}.mp3
/covers/{id}.jpg
```

مثال:

```
https://your-download-host.example.com/playlist.json
https://your-download-host.example.com/audio/a7f3c9b1.mp3
https://your-download-host.example.com/covers/a7f3c9b1.jpg
```

> **نکته مهم:** هاست باید از درخواست‌های `Range` پشتیبانی کند تا امکان
> streaming و resume وجود داشته باشد. بسیاری از هاست‌های دانلود ایرانی
> (مثل پارس‌پک لینک مستقیم) این قابلیت را دارند؛ قبل از انتشار تست کنید.

### تست پشتیبانی Range

```bash
curl -I -H "Range: bytes=0-100" https://your-host/audio/test.mp3
```

پاسخ صحیح باید `HTTP/2 206 Partial Content` باشد و هدرهای
`Content-Range` و `Accept-Ranges: bytes` را شامل شود.

---

## نمونه playlist.json

```json
{
  "version": 1,
  "updatedAt": "2026-12-01T10:00:00Z",
  "baseUrl": "https://your-download-host.example.com",
  "songs": [
    {
      "id": "a7f3c9b1",
      "title": "آهنگ نمونه",
      "artist": "خواننده",
      "genre": "shotti",
      "audio": "audio/a7f3c9b1.mp3",
      "cover": "covers/a7f3c9b1.jpg",
      "durationMs": 215000
    },
    {
      "id": "b2c4d6e8",
      "title": "ترانه دوم",
      "artist": "خواننده دیگر",
      "genre": "jaddei",
      "audio": "audio/b2c4d6e8.mp3",
      "cover": "covers/b2c4d6e8.jpg",
      "durationMs": 198000
    }
  ]
}
```

ژانرهای پشتیبانی‌شده: `shotti` (شوتی)، `takdast` (تک‌دست)، `hamasi` (حماسی)،
`jaddei` (جاده‌ای)، `remix` (ریمیکس).

مسیرهای `audio` و `cover` نسبی هستند و با `baseUrl` ترکیب می‌شوند. اگر کاربر
در تنظیمات `baseUrl` را تغییر دهد، همان مسیرهای نسبی روی هاست جدید اعمال
می‌شوند — بدون نیاز به build مجدد APK.

---

## قابلیت‌ها

- پخش آنلاین + کش خودکار هر آهنگ هنگام پخش
- دانلود دستی برای پخش آفلاین
- حذف کش + محدودیت حجم با الگوریتم LRU
- علاقه‌مندی‌ها، لیست‌پخش کاربر، تاریخچه پخش
- جستجو با نرمال‌سازی فارسی/عربی (ي↔ی، ك↔ک، نیم‌فاصله، اعراب)
- کنترل‌های قفل صفحه و نوتیفیکیشن اندروید (audio_service)
- حالت رانندگی با دکمه‌های بزرگ
- تم تاریک پیش‌فرض + گزینه AMOLED
- RTL کامل، رابط کاربری فارسی

---

## ساخت پروژه

```bash
flutter pub get
flutter run                 # اجرای دیباگ
flutter build apk --release # ساخت APK ریلیز
```

برای ساخت APK با تفکیک ABI:

```bash
flutter build apk --release --split-per-abi
```

خروجی‌ها در `build/app/outputs/flutter-apk/` قرار می‌گیرند.

---

## انتشار با GitHub Actions

وقتی تگی با فرمت `v*` (مثلاً `v1.0.0`) push کنید، workflow موجود در
`.github/workflows/build.yml` به‌صورت خودکار APK ریلیز را ساخته و در Releases
منتشر می‌کند. کافی است `GITHUB_TOKEN` پیش‌فرض runner را داشته باشید (نیازی به
secret اضافی نیست).

```bash
git tag v1.0.0
git push origin v1.0.0
```

---

## حریم خصوصی

هیچ سرویس تحلیلی، لاگین یا حساب کاربری در اپ وجود ندارد. تنها داده‌ای که
روی دستگاه ذخیره می‌شود: علاقه‌مندی‌ها، لیست‌پخش‌ها، تاریخچه، تنظیمات و متادیتای
کش. هیچ‌کدام به بیرون ارسال نمی‌شوند.