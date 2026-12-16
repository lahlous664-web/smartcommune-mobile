class ReclamationModel {
  final int id;
  final String reference;
  final String citizenName;
  final String citizenPhone;
  final String? citizenEmail;
  final String quartier;
  final String categorie;
  final String objet;
  final String description;
  final String? attachment;
  final String status;
  final String priority;
  final DateTime? submittedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ReclamationModel({
    required this.id,
    required this.reference,
    required this.citizenName,
    required this.citizenPhone,
    this.citizenEmail,
    required this.quartier,
    required this.categorie,
    required this.objet,
    required this.description,
    this.attachment,
    required this.status,
    required this.priority,
    this.submittedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory ReclamationModel.fromJson(Map<String, dynamic> json) {
    return ReclamationModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      reference: json['reference']?.toString() ?? '',
      citizenName: json['citizen_name']?.toString() ?? '',
      citizenPhone: json['citizen_phone']?.toString() ?? '',
      citizenEmail: json['citizen_email']?.toString(),
      quartier: json['quartier']?.toString() ?? '',
      categorie: json['categorie']?.toString() ?? '',
      objet: json['objet']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      attachment: json['attachment']?.toString(),
      status: json['status']?.toString() ?? 'en_attente',
      priority: json['priority']?.toString() ?? 'normale',
      submittedAt: json['submitted_at'] != null
          ? DateTime.tryParse(json['submitted_at']?.toString() ?? '')
          : null,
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
      'citizen_name': citizenName,
      'citizen_phone': citizenPhone,
      'citizen_email': citizenEmail,
      'quartier': quartier,
      'categorie': categorie,
      'objet': objet,
      'description': description,
      'attachment': attachment,
      'status': status,
      'priority': priority,
      'submitted_at': submittedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
