import 'dart:math' as math;

import '../app_state.dart';

class CityInfo {
  final String id;
  final String uz;
  final String ru;
  final String en;
  final double lat;
  final double lng;

  const CityInfo({
    required this.id,
    required this.uz,
    required this.ru,
    required this.en,
    required this.lat,
    required this.lng,
  });

  String name(String lang) => switch (lang) {
        'ru' => ru,
        'en' => en,
        _ => uz,
      };
}

class Barbershop {
  final String id;
  final String name;
  final String cityId;
  final String street;
  final double lat;
  final double lng;
  final double rating;
  final int priceFrom;
  final String openUntil;
  final String phone;

  const Barbershop({
    required this.id,
    required this.name,
    required this.cityId,
    required this.street,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.priceFrom,
    required this.openUntil,
    required this.phone,
  });
}

const List<CityInfo> cities = [
  CityInfo(id: 'tashkent', uz: 'Toshkent', ru: 'Ташкент', en: 'Tashkent', lat: 41.2995, lng: 69.2401),
  CityInfo(id: 'samarkand', uz: 'Samarqand', ru: 'Самарканд', en: 'Samarkand', lat: 39.6542, lng: 66.9597),
  CityInfo(id: 'bukhara', uz: 'Buxoro', ru: 'Бухара', en: 'Bukhara', lat: 39.7747, lng: 64.4286),
  CityInfo(id: 'andijan', uz: 'Andijon', ru: 'Андижан', en: 'Andijan', lat: 40.7829, lng: 72.3442),
  CityInfo(id: 'fergana', uz: "Farg'ona", ru: 'Фергана', en: 'Fergana', lat: 40.3864, lng: 71.7864),
  CityInfo(id: 'namangan', uz: 'Namangan', ru: 'Наманган', en: 'Namangan', lat: 40.9983, lng: 71.6726),
  CityInfo(id: 'nukus', uz: 'Nukus', ru: 'Нукус', en: 'Nukus', lat: 42.4531, lng: 59.6103),
  CityInfo(id: 'urgench', uz: 'Urganch', ru: 'Ургенч', en: 'Urgench', lat: 41.5500, lng: 60.6333),
  CityInfo(id: 'khiva', uz: 'Xiva', ru: 'Хива', en: 'Khiva', lat: 41.3783, lng: 60.3639),
  CityInfo(id: 'karshi', uz: 'Qarshi', ru: 'Карши', en: 'Karshi', lat: 38.8606, lng: 65.7891),
  CityInfo(id: 'kitab', uz: 'Kitob', ru: 'Китаб', en: 'Kitab', lat: 39.1200, lng: 66.8800),
  CityInfo(id: 'shahrisabz', uz: 'Shahrisabz', ru: 'Шахрисабз', en: 'Shahrisabz', lat: 39.0578, lng: 66.8342),
  CityInfo(id: 'termiz', uz: 'Termiz', ru: 'Термез', en: 'Termez', lat: 37.2242, lng: 67.2783),
  CityInfo(id: 'jizzakh', uz: 'Jizzax', ru: 'Джизак', en: 'Jizzakh', lat: 40.1158, lng: 67.8422),
  CityInfo(id: 'navoi', uz: 'Navoiy', ru: 'Навои', en: 'Navoi', lat: 40.0844, lng: 65.3792),
  CityInfo(id: 'gulistan', uz: 'Guliston', ru: 'Гулистан', en: 'Gulistan', lat: 40.4897, lng: 68.7842),
  CityInfo(id: 'kokand', uz: "Qo'qon", ru: 'Коканд', en: 'Kokand', lat: 40.5286, lng: 70.9425),
  CityInfo(id: 'chirchiq', uz: 'Chirchiq', ru: 'Чирчик', en: 'Chirchiq', lat: 41.4689, lng: 69.5822),
  CityInfo(id: 'angren', uz: 'Angren', ru: 'Ангрен', en: 'Angren', lat: 41.0167, lng: 70.1436),
  CityInfo(id: 'denov', uz: 'Denov', ru: 'Денау', en: 'Denau', lat: 38.2667, lng: 67.9000),
  CityInfo(id: 'margilan', uz: "Marg'ilon", ru: 'Маргилан', en: 'Margilan', lat: 40.4711, lng: 71.7247),
  CityInfo(id: 'kattakurgan', uz: "Kattaqo'rg'on", ru: 'Каттакурган', en: 'Kattakurgan', lat: 39.8989, lng: 66.2561),
  CityInfo(id: 'zarafshan', uz: 'Zarafshon', ru: 'Зарафшан', en: 'Zarafshan', lat: 41.5667, lng: 64.2000),
  CityInfo(id: 'bekabad', uz: 'Bekobod', ru: 'Бекабад', en: 'Bekabad', lat: 40.2167, lng: 69.2667),
];

const List<Barbershop> barbershops = [
  // Toshkent
  Barbershop(id: 't1', name: 'BarberShop — Amir Temur', cityId: 'tashkent', street: 'Amir Temur shoh ko\'chasi 108', lat: 41.3111, lng: 69.2797, rating: 4.9, priceFrom: 60000, openUntil: '22:00', phone: '+998 90 111 22 33'),
  Barbershop(id: 't2', name: 'BarberShop — Chilonzor', cityId: 'tashkent', street: 'Chilonzor 19-kvartal', lat: 41.2755, lng: 69.2035, rating: 4.8, priceFrom: 50000, openUntil: '21:00', phone: '+998 90 111 22 34'),
  Barbershop(id: 't3', name: 'BarberShop — Yunusobod', cityId: 'tashkent', street: 'Yunusobod 4-kvartal', lat: 41.3520, lng: 69.2890, rating: 4.7, priceFrom: 50000, openUntil: '21:00', phone: '+998 90 111 22 35'),
  // Samarqand
  Barbershop(id: 's1', name: 'BarberShop — Registon', cityId: 'samarkand', street: 'Registon ko\'chasi 12', lat: 39.6550, lng: 66.9750, rating: 4.9, priceFrom: 50000, openUntil: '22:00', phone: '+998 90 222 33 44'),
  Barbershop(id: 's2', name: 'BarberShop — Sattepo', cityId: 'samarkand', street: 'Sattepo ko\'chasi 45', lat: 39.6380, lng: 66.9400, rating: 4.7, priceFrom: 40000, openUntil: '20:00', phone: '+998 90 222 33 45'),
  // Buxoro
  Barbershop(id: 'b1', name: 'BarberShop — Ark', cityId: 'bukhara', street: 'Mustaqillik maydoni 8', lat: 39.7780, lng: 64.4150, rating: 4.8, priceFrom: 45000, openUntil: '21:00', phone: '+998 90 333 44 55'),
  // Andijon
  Barbershop(id: 'a1', name: 'BarberShop — Bobur', cityId: 'andijan', street: 'Bobur shoh ko\'chasi 21', lat: 40.7860, lng: 72.3530, rating: 4.8, priceFrom: 40000, openUntil: '21:00', phone: '+998 90 444 55 66'),
  // Farg'ona
  Barbershop(id: 'f1', name: 'BarberShop — Al-Farg\'oniy', cityId: 'fergana', street: 'Al-Farg\'oniy ko\'chasi 5', lat: 40.3890, lng: 71.7920, rating: 4.7, priceFrom: 40000, openUntil: '21:00', phone: '+998 90 555 66 77'),
  // Namangan
  Barbershop(id: 'n1', name: 'BarberShop — Navoiy', cityId: 'namangan', street: 'Navoiy ko\'chasi 33', lat: 41.0020, lng: 71.6790, rating: 4.7, priceFrom: 40000, openUntil: '20:00', phone: '+998 90 666 77 88'),
  // Nukus
  Barbershop(id: 'nk1', name: 'BarberShop — Savitskiy', cityId: 'nukus', street: 'A. Dosnazarov ko\'chasi 14', lat: 42.4590, lng: 59.6180, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 90 777 88 99'),
  // Urganch
  Barbershop(id: 'u1', name: 'BarberShop — Al-Xorazmiy', cityId: 'urgench', street: 'Al-Xorazmiy ko\'chasi 7', lat: 41.5550, lng: 60.6420, rating: 4.8, priceFrom: 40000, openUntil: '21:00', phone: '+998 90 888 99 00'),
  // Xiva
  Barbershop(id: 'x1', name: 'BarberShop — Ichan Qal\'a', cityId: 'khiva', street: 'Pahlavon Mahmud ko\'chasi 2', lat: 41.3810, lng: 60.3690, rating: 4.9, priceFrom: 40000, openUntil: '21:00', phone: '+998 90 999 00 11'),
  // Qarshi
  Barbershop(id: 'q1', name: 'BarberShop — Nasaf', cityId: 'karshi', street: 'Mustaqillik ko\'chasi 19', lat: 38.8650, lng: 65.7960, rating: 4.8, priceFrom: 40000, openUntil: '21:00', phone: '+998 91 123 45 67'),
  // Kitob
  Barbershop(id: 'kt1', name: 'BarberShop — Kitob', cityId: 'kitab', street: 'Buyuk Ipak Yo\'li 3', lat: 39.1240, lng: 66.8850, rating: 5.0, priceFrom: 35000, openUntil: '21:00', phone: '+998 97 637 36 60'),
  // Shahrisabz
  Barbershop(id: 'sh1', name: 'BarberShop — Oq Saroy', cityId: 'shahrisabz', street: 'Ipak Yo\'li ko\'chasi 11', lat: 39.0610, lng: 66.8400, rating: 4.8, priceFrom: 35000, openUntil: '20:00', phone: '+998 91 234 56 78'),
  // Termiz
  Barbershop(id: 'tm1', name: 'BarberShop — Termiz', cityId: 'termiz', street: 'At-Termiziy ko\'chasi 26', lat: 37.2290, lng: 67.2840, rating: 4.7, priceFrom: 35000, openUntil: '20:00', phone: '+998 91 345 67 89'),
  // Jizzax
  Barbershop(id: 'j1', name: 'BarberShop — Sharof Rashidov', cityId: 'jizzakh', street: 'Sharof Rashidov ko\'chasi 9', lat: 40.1200, lng: 67.8480, rating: 4.7, priceFrom: 40000, openUntil: '21:00', phone: '+998 91 456 78 90'),
  // Navoiy
  Barbershop(id: 'nv1', name: 'BarberShop — Navoiy', cityId: 'navoi', street: 'Navoiy ko\'chasi 52', lat: 40.0890, lng: 65.3850, rating: 4.7, priceFrom: 40000, openUntil: '20:00', phone: '+998 91 567 89 01'),
  // Guliston
  Barbershop(id: 'g1', name: 'BarberShop — Guliston', cityId: 'gulistan', street: 'G\'afur G\'ulom ko\'chasi 18', lat: 40.4940, lng: 68.7900, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 91 678 90 12'),
  // Qo'qon
  Barbershop(id: 'k1', name: 'BarberShop — Xudoyorxon', cityId: 'kokand', street: 'Xudoyorxon ko\'chasi 6', lat: 40.5330, lng: 70.9480, rating: 4.8, priceFrom: 40000, openUntil: '21:00', phone: '+998 91 789 01 23'),
  // Chirchiq
  Barbershop(id: 'c1', name: 'BarberShop — Chirchiq', cityId: 'chirchiq', street: 'Amir Temur ko\'chasi 14', lat: 41.4730, lng: 69.5870, rating: 4.7, priceFrom: 40000, openUntil: '20:00', phone: '+998 91 890 12 34'),
  // Angren
  Barbershop(id: 'an1', name: 'BarberShop — Angren', cityId: 'angren', street: 'Istiqlol ko\'chasi 5', lat: 41.0210, lng: 70.1490, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 91 901 23 45'),
  // Denov
  Barbershop(id: 'd1', name: 'BarberShop — Denov', cityId: 'denov', street: 'A. Navoiy ko\'chasi 12', lat: 38.2710, lng: 67.9050, rating: 4.7, priceFrom: 35000, openUntil: '20:00', phone: '+998 93 123 45 67'),
  // Marg'ilon
  Barbershop(id: 'm1', name: 'BarberShop — Marg\'ilon', cityId: 'margilan', street: 'Mustaqillik ko\'chasi 24', lat: 40.4750, lng: 71.7300, rating: 4.7, priceFrom: 40000, openUntil: '20:00', phone: '+998 93 234 56 78'),
  // Kattaqo'rg'on
  Barbershop(id: 'kk1', name: 'BarberShop — Kattaqo\'rg\'on', cityId: 'kattakurgan', street: 'Amir Temur ko\'chasi 8', lat: 39.9040, lng: 66.2610, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 93 345 67 89'),
  // Zarafshon
  Barbershop(id: 'z1', name: 'BarberShop — Zarafshon', cityId: 'zarafshan', street: 'Mustaqillik ko\'chasi 30', lat: 41.5710, lng: 64.2060, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 93 456 78 90'),
  // Bekobod
  Barbershop(id: 'bk1', name: 'BarberShop — Bekobod', cityId: 'bekabad', street: 'Farg\'ona ko\'chasi 16', lat: 40.2220, lng: 69.2720, rating: 4.6, priceFrom: 35000, openUntil: '20:00', phone: '+998 93 567 89 01'),
];

CityInfo cityById(String id) {
  for (final c in cities) {
    if (c.id == id) return c;
  }
  return cities.first;
}

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLng = (lng2 - lng1) * math.pi / 180;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double shopDistanceKm(Barbershop shop, String cityId) {
  final c = cityById(cityId);
  return distanceKm(c.lat, c.lng, shop.lat, shop.lng);
}

String distanceLabel(double km) {
  final ru = appState.localeCode == 'ru';
  final m = ru ? 'м' : 'm';
  final k = ru ? 'км' : 'km';
  if (km < 1) return '${(km * 1000).round()} $m';
  if (km < 10) return '${km.toStringAsFixed(1)} $k';
  return '${km.round()} $k';
}

/// Shops sorted by distance from the selected city center.
List<Barbershop> nearbyShops(String cityId) {
  final list = [...barbershops];
  list.sort((a, b) =>
      shopDistanceKm(a, cityId).compareTo(shopDistanceKm(b, cityId)));
  return list;
}
