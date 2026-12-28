import 'app_state.dart';

String formatSom(int price) {
  final s = price.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  final suffix = switch (appState.localeCode) {
    'ru' => 'сум',
    'en' => 'sum',
    _ => "so'm",
  };
  return '$buf $suffix';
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

class ContactInfo {
  String phone;
  String email;
  String address;
  String mapQuery;
  String telegram;
  String instagram;
  String youtube;
  String tiktok;

  ContactInfo({
    required this.phone,
    required this.email,
    required this.address,
    required this.mapQuery,
    this.telegram = '',
    this.instagram = '',
    this.youtube = '',
    this.tiktok = '',
  });

  Map<String, dynamic> toMap() => {
        'phone': phone,
        'email': email,
        'address': address,
        'mapQuery': mapQuery,
        'telegram': telegram,
        'instagram': instagram,
        'youtube': youtube,
        'tiktok': tiktok,
      };

  factory ContactInfo.fromMap(Map<String, dynamic> map) => ContactInfo(
        phone: map['phone'] as String? ?? '',
        email: map['email'] as String? ?? '',
        address: map['address'] as String? ?? '',
        mapQuery: map['mapQuery'] as String? ?? '',
        telegram: map['telegram'] as String? ?? '',
        instagram: map['instagram'] as String? ?? '',
        youtube: map['youtube'] as String? ?? '',
        tiktok: map['tiktok'] as String? ?? '',
      );
}

final ContactInfo defaultContactInfo = ContactInfo(
  phone: '+998 97 637 36 60',
  email: 'abdusalomov.j780@gmail.com',
  address: 'contact_default_address',
  mapQuery: 'Kitob tumani, Qashqadaryo',
  telegram: '@barbershop',
  instagram: '@barbershop',
  youtube: 'Barbershop',
  tiktok: '@barbershop',
);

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
    title: 'banner_1_title',
    accent: 'banner_1_accent',
    image: 'assets/images/barber.jpg',
  ),
  BannerItem(
    id: 'b2',
    title: 'banner_2_title',
    accent: 'banner_2_accent',
    image: 'assets/images/hero.jpg',
  ),
  BannerItem(
    id: 'b3',
    title: 'banner_3_title',
    accent: 'banner_3_accent',
    image: 'assets/images/blog_style.jpg',
  ),
];

const List<ServiceItem> defaultServices = [
  ServiceItem(
    id: 's1',
    name: 'svc_1_name',
    price: 50000,
    image: 'assets/images/svc_haircut.jpg',
    description: 'svc_1_desc',
  ),
  ServiceItem(
    id: 's2',
    name: 'svc_2_name',
    price: 40000,
    image: 'assets/images/svc_style.jpg',
    description: 'svc_2_desc',
  ),
  ServiceItem(
    id: 's3',
    name: 'svc_3_name',
    price: 30000,
    image: 'assets/images/svc_beard.jpg',
    description: 'svc_3_desc',
  ),
  ServiceItem(
    id: 's4',
    name: 'svc_4_name',
    price: 30000,
    image: 'assets/images/svc_kid.jpg',
    description: 'svc_4_desc',
  ),
  ServiceItem(
    id: 's5',
    name: 'svc_5_name',
    price: 50000,
    image: 'assets/images/svc_face.jpg',
    description: 'svc_5_desc',
  ),
  ServiceItem(
    id: 's6',
    name: 'svc_6_name',
    price: 20000,
    image: 'assets/images/svc_brow.jpg',
    description: 'svc_6_desc',
  ),
];

const List<BlogItem> defaultBlogs = [
  BlogItem(
    id: 'bl1',
    title: 'blog_1_title',
    day: '12',
    month: 'blog_1_month',
    date: 'blog_1_date',
    image: 'assets/images/svc_style.jpg',
    excerpt: 'blog_1_excerpt',
    content: 'blog_1_content',
  ),
  BlogItem(
    id: 'bl2',
    title: 'blog_2_title',
    day: '05',
    month: 'blog_2_month',
    date: 'blog_2_date',
    image: 'assets/images/blog_style.jpg',
    excerpt: 'blog_2_excerpt',
    content: 'blog_2_content',
  ),
];

Map<String, List<CommentItem>> defaultComments() => {
      'bl1': [
        CommentItem('Akrom', 'comment_seed_1_text', 'comment_seed_1_time',
            likes: 1),
        CommentItem('Jasur', 'comment_seed_2_text', 'comment_seed_2_time',
            likes: 2),
        CommentItem('Dilshod', 'comment_seed_3_text', 'comment_seed_3_time'),
      ],
      'bl2': [
        CommentItem('Sardor', 'comment_seed_4_text', 'comment_seed_4_time',
            likes: 3),
      ],
    };
