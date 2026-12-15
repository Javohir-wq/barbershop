String formatSom(int price) {
  final s = price.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return "$buf so'm";
}

class ServiceItem {
  final String id;
  final String name;
  final int price;
  final String image;
  final String description;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
  });

  String get priceLabel => formatSom(price);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'image': image,
        'description': description,
      };

  factory ServiceItem.fromMap(Map<String, dynamic> map) => ServiceItem(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        price: (map['price'] as num?)?.toInt() ?? 0,
        image: map['image'] as String? ?? '',
        description: map['description'] as String? ?? '',
      );
}

class BannerItem {
  final String id;
  final String title;
  final String accent;
  final String image;
  final String serviceId;

  const BannerItem({
    required this.id,
    required this.title,
    required this.accent,
    required this.image,
    this.serviceId = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'accent': accent,
        'image': image,
        'serviceId': serviceId,
      };

  factory BannerItem.fromMap(Map<String, dynamic> map) => BannerItem(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        accent: map['accent'] as String? ?? '',
        image: map['image'] as String? ?? '',
        serviceId: map['serviceId'] as String? ?? '',
      );
}

class CommentItem {
  final String name;
  final String text;
  final String time;
  int likes;

  CommentItem(this.name, this.text, this.time, {this.likes = 0});

  Map<String, dynamic> toMap() => {
        'name': name,
        'text': text,
        'time': time,
        'likes': likes,
      };

  factory CommentItem.fromMap(Map<String, dynamic> map) => CommentItem(
        map['name'] as String? ?? '',
        map['text'] as String? ?? '',
        map['time'] as String? ?? '',
        likes: (map['likes'] as num?)?.toInt() ?? 0,
      );
}

class BlogItem {
  final String id;
  final String title;
  final String day;
  final String month;
  final String date;
  final String image;
  final String excerpt;
  final String content;

  const BlogItem({
    required this.id,
    required this.title,
    required this.day,
    required this.month,
    required this.date,
    required this.image,
    required this.excerpt,
    required this.content,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'day': day,
        'month': month,
        'date': date,
        'image': image,
        'excerpt': excerpt,
        'content': content,
      };

  factory BlogItem.fromMap(Map<String, dynamic> map) => BlogItem(
        id: map['id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        day: map['day'] as String? ?? '',
        month: map['month'] as String? ?? '',
        date: map['date'] as String? ?? '',
        image: map['image'] as String? ?? '',
        excerpt: map['excerpt'] as String? ?? '',
        content: map['content'] as String? ?? '',
      );
}

class AppLanguage {
  final String code;
  final String label;
  final String flag;

  const AppLanguage(this.code, this.label, this.flag);
}

const List<AppLanguage> languages = [
  AppLanguage('uz', "O'zbekcha", '🇺🇿'),
  AppLanguage('ru', 'Русский', '🇷🇺'),
  AppLanguage('en', 'English', '🇬🇧'),
];

const List<String> assetImages = [
  'assets/images/hero.jpg',
  'assets/images/barber.jpg',
  'assets/images/svc_haircut.jpg',
  'assets/images/svc_style.jpg',
  'assets/images/svc_beard.jpg',
  'assets/images/svc_kid.jpg',
  'assets/images/svc_face.jpg',
  'assets/images/svc_brow.jpg',
  'assets/images/blog_style.jpg',
];

const List<BannerItem> defaultBanners = [
  BannerItem(
    id: 'b1',
    title: 'Professional',
    accent: 'Barber Service',
    image: 'assets/images/barber.jpg',
  ),
  BannerItem(
    id: 'b2',
    title: 'Tajribali',
    accent: 'Ustalar',
    image: 'assets/images/hero.jpg',
  ),
  BannerItem(
    id: 'b3',
    title: 'Zamonaviy',
    accent: 'Uslub',
    image: 'assets/images/blog_style.jpg',
  ),
];

const List<ServiceItem> defaultServices = [
  ServiceItem(
    id: 's1',
    name: 'Soch kesish',
    price: 50000,
    image: 'assets/images/svc_haircut.jpg',
    description:
        "Zamonaviy uslubda soch kesish. Usta sizning yuz tuzilishingizga mos uslubni tanlaydi.",
  ),
  ServiceItem(
    id: 's2',
    name: 'Soch turmaklash',
    price: 40000,
    image: 'assets/images/svc_style.jpg',
    description:
        'Toza va zamonaviy soch turmaklash, styling vositalari bilan.',
  ),
  ServiceItem(
    id: 's3',
    name: 'Soqol olish',
    price: 30000,
    image: 'assets/images/svc_beard.jpg',
    description: 'Soqolni professional darajada shakllantirish va tozalash.',
  ),
  ServiceItem(
    id: 's4',
    name: 'Bolalar uchun',
    price: 30000,
    image: 'assets/images/svc_kid.jpg',
    description: 'Bolalar uchun xavfsiz va shinam soch kesish.',
  ),
  ServiceItem(
    id: 's5',
    name: 'Yuz parvarishi',
    price: 50000,
    image: 'assets/images/svc_face.jpg',
    description: 'Yuz terisini tozalash va parvarishlash xizmati.',
  ),
  ServiceItem(
    id: 's6',
    name: 'Qosh va soqol',
    price: 20000,
    image: 'assets/images/svc_brow.jpg',
    description: "Qosh va soqolni shakllantirish, tozalash va parvarishlash.",
  ),
];

const List<BlogItem> defaultBlogs = [
  BlogItem(
    id: 'bl1',
    title: "Soch turmaklash bo'yicha maslahatlar",
    day: '12',
    month: 'Dek',
    date: '12 Dekabr 2026',
    image: 'assets/images/svc_style.jpg',
    excerpt:
        "To'g'ri soch turmaklash — sizning uslubingiz va ishonchingiz kaliti...",
    content:
        "To'g'ri soch turmaklash — sizning uslubingiz va ishonchingiz kaliti. "
        "Har kuni sochni toza va tartibli saqlash uchun oddiy qoidalarga amal qiling. "
        "Sochni ho'l holda tarang, keyin turmaklash vositasini ozgina qo'llang. "
        "Yuz turiga mos uslub tanlash esa ko'rinishni yanada yaxshilaydi. "
        "Professional ustalarimiz sizga eng mos uslubni tavsiya qiladi.",
  ),
  BlogItem(
    id: 'bl2',
    title: 'Zamonaviy soch uslublari',
    day: '05',
    month: 'Dek',
    date: '05 Dekabr 2026',
    image: 'assets/images/blog_style.jpg',
    excerpt:
        "2026 yilning eng mashhur soch uslublari va ularga mos parvarish...",
    content:
        "2026 yilning eng mashhur soch uslublari: fade, crop, quiff va textured cut. "
        "Har bir uslub o'z xarakteriga ega. Fade uslubi har kuni toza ko'rinish beradi. "
        "Quiff esa hajm va e'tibor qozonadi. Ustalarimiz sizning sochingizga mos "
        "zamonaviy uslubni tanlashga yordam beradi.",
  ),
];

Map<String, List<CommentItem>> defaultComments() => {
      'bl1': [
        CommentItem('Akrom', "Zo'r maslahat!", '2 daqiqa oldin', likes: 1),
        CommentItem('Jasur', "Rahmat, foydali bo'ldi.", '15 daqiqa oldin',
            likes: 2),
        CommentItem('Dilshod', "Keyingi safar sinab ko'raman.", '1 soat oldin'),
      ],
      'bl2': [
        CommentItem('Sardor', 'Fade juda chiroyli.', '1 kun oldin', likes: 3),
      ],
    };
