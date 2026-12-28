# Barbershop

Barbershop — Flutter ilova: xizmatlar, blog, izohlar, bron qilish va admin panel.
Dizayn: qora/qizil, kunduzgi va tungi tema.

## Imkoniyatlar

- **Kirish va ro'yxatdan o'tish**: mahalliy hisoblar. Parol murakkabligi: Oson / O'rta / Qiyin.
- **Admin panel**: maxsus admin hisobi orqali kiriladi. Admin panelda banner, xizmat va blog ma'lumotlari qo'shiladi, tahrirlanadi va o'chiriladi.
- **Tillar**: O'zbekcha, Русский, English (`easy_localization`). Tanlangan til qayta ishga tushganda saqlanadi.
- **Tema**: tungi (Dark) va kunduzgi (Light) rejim, tanlov saqlanadi.
- **Intro**: 3 sahifali tanishuv ekrani.
- **Bosh sahifa**: admin panelda qo'shilgan 3 ta banner karuseli va xizmatlar.
- **Sahifalar**: splash, intro, login, signup, bosh sahifa, xizmatlar, blog, blog batafsil, aloqa, biz haqimizda, profil, admin panel, bronlarim, izohlarim, internet yo'q sahifasi.
- **Internet tekshiruvi**: har bir sahifaga o'tishda yuklanish oynasi chiqadi va internet tekshiriladi. Internet bo'lmasa "Internet yo'q" sahifasi ochiladi (Qayta urinish / Davom etish).
- **Izohlar**: yangi izoh ro'yxat oxiriga qo'shiladi, lokal xotiraga saqlanadi va "Siz yozgan sharh qabul qilindi" xabari chiqadi. "Izohlarim" bo'limida ko'rinadi.
- **Firebase**: `firebase_core` + `cloud_firestore`. Sozlanmagan bo'lsa ilova lokal rejimda ishlaydi.

## Ishga tushirish

```bash
flutter pub get
flutter run
```

## Firebase (onlayn rejim)

1. Firebase konsolida loyiha yarating va Firestore Database ni yoqing.
2. Android ilova qo'shing: paket nomi `javohir.com.barbershop`.
3. Quyidagi qiymatlarni `--dart-define` orqali bering:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

Birinchi ishga tushganda `banners`, `services`, `blogs` kolleksiyalari standart ma'lumotlar bilan to'ldiriladi. Admin panelda qilingan o'zgarishlar Firestore'ga yoziladi. Admin panel yuqorisida holat ko'rsatiladi: "Onlayn: Firebase" yoki "Lokal rejim".

## Ilova ikonkasi

`assets/icon/app_icon.jpg` dan yaratilgan:

```bash
dart run flutter_launcher_icons
```

## GitHub

```bash
git remote add origin <repo-url>
git push -u origin main
```
