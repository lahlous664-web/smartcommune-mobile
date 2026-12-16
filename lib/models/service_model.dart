class ServiceModel {
  final int id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String icon;
  final String? delay;
  final String? delayAr;
  final String linkType;
  final bool isActive;

  ServiceModel({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.icon,
    this.delay,
    this.delayAr,
    required this.linkType,
    required this.isActive,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      titleAr: json['title_ar']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      descriptionAr: json['description_ar']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'fas fa-concierge-bell',
      delay: json['delay']?.toString(),
      delayAr: json['delay_ar']?.toString(),
      linkType: json['link_type']?.toString() ?? 'contact',
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active']?.toString() == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'title_ar': titleAr,
      'description': description,
      'description_ar': descriptionAr,
      'icon': icon,
      'delay': delay,
      'delay_ar': delayAr,
      'link_type': linkType,
      'is_active': isActive,
    };
  }
}
