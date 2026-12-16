class ActualiteModel {
  final int id;
  final String reference;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String? excerpt;
  final String? image;
  final String category;
  final String categoryAr;
  final DateTime? publishedAt;
  final bool isPublished;
  final String? author;
  final int? authorId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ActualiteModel({
    required this.id,
    required this.reference,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    this.excerpt,
    this.image,
    required this.category,
    required this.categoryAr,
    this.publishedAt,
    required this.isPublished,
    this.author,
    this.authorId,
    this.createdAt,
    this.updatedAt,
  });

  factory ActualiteModel.fromJson(Map<String, dynamic> json) {
    return ActualiteModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      reference: json['reference']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      titleAr: json['title_ar']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      descriptionAr: json['description_ar']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      image: json['image']?.toString(),
      category: json['category']?.toString() ?? '',
      categoryAr: json['category_ar']?.toString() ?? '',
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at']?.toString() ?? '')
          : null,
      isPublished: json['is_published'] == true ||
          json['is_published'] == 1 ||
          json['is_published']?.toString() == '1',
      author: json['author']?.toString(),
      authorId: int.tryParse(json['author_id']?.toString() ?? '0'),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']?.toString() ?? '')
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at']?.toString() ?? '')
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'title': title,
      'title_ar': titleAr,
      'description': description,
      'description_ar': descriptionAr,
      'excerpt': excerpt,
      'image': image,
      'category': category,
      'category_ar': categoryAr,
      'published_at': publishedAt?.toIso8601String(),
      'is_published': isPublished,
      'author': author,
      'author_id': authorId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nettoie les balises HTML d'une chaîne de texte
  static String stripHtml(String? html) {
    if (html == null || html.isEmpty) return '';
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'&nbsp;'), ' ')
        .replaceAll(RegExp(r'&amp;'), '&')
        .replaceAll(RegExp(r'&lt;'), '<')
        .replaceAll(RegExp(r'&gt;'), '>')
        .replaceAll(RegExp(r'&quot;'), '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
