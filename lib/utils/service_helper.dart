import 'package:flutter/material.dart';
import '../models/service_model.dart';
import 'app_theme.dart';

/// Service Helper - Returns appropriate icon and color for each service type
class ServiceHelper {
  static IconData getServiceIcon(ServiceModel service) {
    final title = service.title.toLowerCase();
    final titleAr = service.titleAr.toLowerCase();

    // État civil / Documentation
    if (title.contains('état civil') ||
        title.contains('etat civil') ||
        title.contains('document') ||
        title.contains('carte') ||
        title.contains(' acte') ||
        titleAr.contains('الحالة المدنية') ||
        titleAr.contains('وثيقة') ||
        titleAr.contains('بطاقة')) {
      return Icons.badge_outlined;
    }

    // Urbanisme / Permis / Construction
    if (title.contains('urbanisme') ||
        title.contains('permis') ||
        title.contains('construction') ||
        title.contains('batiment') ||
        title.contains('bâtiment') ||
        titleAr.contains('التعمير') ||
        titleAr.contains('رخصة') ||
        titleAr.contains('بناء')) {
      return Icons.home_work_outlined;
    }

    // Social / Aide / Solidarité
    if (title.contains('social') ||
        title.contains('aide') ||
        title.contains('solidarit') ||
        title.contains('solidarité') ||
        title.contains('personne') ||
        titleAr.contains('الشؤون الاجتماعية') ||
        titleAr.contains('مساعدة') ||
        titleAr.contains('تضامن')) {
      return Icons.volunteer_activism_outlined;
    }

    // Travaux / Voirie / Routes
    if (title.contains('travaux') ||
        title.contains('voirie') ||
        title.contains('route') ||
        title.contains('rout') ||
        title.contains('infrastructure') ||
        titleAr.contains('الأشغال') ||
        titleAr.contains('الطرق') ||
        titleAr.contains('الطريق') ||
        titleAr.contains('بنية تحتية')) {
      return Icons.construction_outlined;
    }

    // Hygiène / Environnement / Propreté
    if (title.contains('hygiène') ||
        title.contains('hygiene') ||
        title.contains('environnement') ||
        title.contains('propret') ||
        title.contains('nettoi') ||
        title.contains('déchet') ||
        title.contains('dechet') ||
        titleAr.contains('النظافة') ||
        titleAr.contains('البيئة') ||
        titleAr.contains('محلات') ||
        titleAr.contains('نظافة')) {
      return Icons.eco_outlined;
    }

    // Éclairage / Électricité / Énergie
    if (title.contains('éclairage') ||
        title.contains('eclairage') ||
        title.contains('électricité') ||
        title.contains('electricite') ||
        title.contains('énergie') ||
        title.contains('energie') ||
        titleAr.contains('الإضاءة') ||
        titleAr.contains('الكهرباء') ||
        titleAr.contains('طاقة')) {
      return Icons.lightbulb_outline;
    }

    // Eau / Assainissement
    if (title.contains('eau') ||
        title.contains('assainissement') ||
        title.contains('plomberie') ||
        titleAr.contains('الماء') ||
        titleAr.contains('الماء والصرف') ||
        titleAr.contains('صرف')) {
      return Icons.water_drop_outlined;
    }

    // Sécurité / Police / Protection
    if (title.contains('sécurité') ||
        title.contains('securite') ||
        title.contains('police') ||
        title.contains('protection') ||
        titleAr.contains('الأمن') ||
        titleAr.contains('الشرطة') ||
        titleAr.contains('أمان')) {
      return Icons.build_circle_outlined;
    }

    // Bruit / Nuisance
    if (title.contains('bruit') ||
        title.contains('nuisance') ||
        titleAr.contains('الضجيج') ||
        titleAr.contains('ضوضاء')) {
      return Icons.volume_off_outlined;
    }

    // Default
    return Icons.build_circle_outlined;
  }

  static Color getServiceColor(ServiceModel service) {
    final title = service.title.toLowerCase();
    final titleAr = service.titleAr.toLowerCase();

    // État civil / Documentation - Blue
    if (title.contains('état civil') ||
        title.contains('etat civil') ||
        title.contains('document') ||
        title.contains('carte') ||
        title.contains(' acte') ||
        titleAr.contains('الحالة المدنية') ||
        titleAr.contains('وثيقة') ||
        titleAr.contains('بطاقة')) {
      return const Color(0xFF0F4C81); // Royal Blue
    }

    // Urbanisme / Permis - Orange
    if (title.contains('urbanisme') ||
        title.contains('permis') ||
        title.contains('construction') ||
        title.contains('batiment') ||
        title.contains('bâtiment') ||
        titleAr.contains('التعمير') ||
        titleAr.contains('رخصة') ||
        titleAr.contains('بناء')) {
      return const Color(0xFFF97316); // Orange
    }

    // Social / Aide - Pink
    if (title.contains('social') ||
        title.contains('aide') ||
        title.contains('solidarit') ||
        title.contains('solidarité') ||
        title.contains('personne') ||
        titleAr.contains('الشؤون الاجتماعية') ||
        titleAr.contains('مساعدة') ||
        titleAr.contains('تضامن')) {
      return const Color(0xFFEC4899); // Pink
    }

    // Travaux / Voirie - Yellow/Amber
    if (title.contains('travaux') ||
        title.contains('voirie') ||
        title.contains('route') ||
        title.contains('rout') ||
        title.contains('infrastructure') ||
        titleAr.contains('الأشغال') ||
        titleAr.contains('الطرق') ||
        titleAr.contains('الطريق') ||
        titleAr.contains('بنية تحتية')) {
      return const Color(0xFFFBBF24); // Amber
    }

    // Hygiène / Environnement - Green
    if (title.contains('hygiène') ||
        title.contains('hygiene') ||
        title.contains('environnement') ||
        title.contains('propret') ||
        title.contains('nettoi') ||
        title.contains('déchet') ||
        title.contains('dechet') ||
        titleAr.contains('النظافة') ||
        titleAr.contains('البيئة') ||
        titleAr.contains('محلات') ||
        titleAr.contains('نظافة')) {
      return const Color(0xFF10B981); // Emerald Green
    }

    // Éclairage / Électricité - Indigo
    if (title.contains('éclairage') ||
        title.contains('eclairage') ||
        title.contains('électricité') ||
        title.contains('electricite') ||
        title.contains('énergie') ||
        title.contains('energie') ||
        titleAr.contains('الإضاءة') ||
        titleAr.contains('الكهرباء') ||
        titleAr.contains('طاقة')) {
      return const Color(0xFF6366F1); // Indigo
    }

    // Eau / Assainissement - Cyan
    if (title.contains('eau') ||
        title.contains('assainissement') ||
        title.contains('plomberie') ||
        titleAr.contains('الماء') ||
        titleAr.contains('الماء والصرف') ||
        titleAr.contains('صرف')) {
      return const Color(0xFF06B6D4); // Cyan
    }

    // Sécurité - Red
    if (title.contains('sécurité') ||
        title.contains('securite') ||
        title.contains('police') ||
        title.contains('protection') ||
        titleAr.contains('الأمن') ||
        titleAr.contains('الشرطة') ||
        titleAr.contains('أمان')) {
      return const Color(0xFFEF4444); // Red
    }

    // Bruit - Purple
    if (title.contains('bruit') ||
        title.contains('nuisance') ||
        titleAr.contains('الضجيج') ||
        titleAr.contains('ضوضاء')) {
      return const Color(0xFFA855F7); // Purple
    }

    // Default - Primary
    return AppTheme.primary;
  }

  static Color getServiceBgColor(ServiceModel service) {
    return getServiceColor(service).withValues(alpha: 0.1);
  }

  static String getServiceCategory(ServiceModel service) {
    final title = service.title.toLowerCase();
    final titleAr = service.titleAr.toLowerCase();

    if (title.contains('état civil') ||
        title.contains('etat civil') ||
        titleAr.contains('الحالة المدنية')) {
      return 'État Civil';
    }
    if (title.contains('urbanisme') ||
        title.contains('permis') ||
        titleAr.contains('التعمير') ||
        titleAr.contains('رخصة')) {
      return 'Urbanisme';
    }
    if (title.contains('social') ||
        title.contains('aide') ||
        titleAr.contains('الشؤون الاجتماعية') ||
        titleAr.contains('مساعدة')) {
      return 'Social';
    }
    if (title.contains('travaux') ||
        title.contains('voirie') ||
        titleAr.contains('الأشغال') ||
        titleAr.contains('الطرق')) {
      return 'Voirie';
    }
    if (title.contains('hygiène') ||
        title.contains('hygiene') ||
        title.contains('environnement') ||
        titleAr.contains('النظافة') ||
        titleAr.contains('البيئة')) {
      return 'Environnement';
    }
    if (title.contains('éclairage') ||
        title.contains('eclairage') ||
        title.contains('électricité') ||
        titleAr.contains('الإضاءة') ||
        titleAr.contains('الكهرباء')) {
      return 'Énergie';
    }
    if (title.contains('eau') ||
        title.contains('assainissement') ||
        titleAr.contains('الماء')) {
      return 'Eau';
    }
    if (title.contains('sécurité') ||
        title.contains('securite') ||
        titleAr.contains('الأمن')) {
      return 'Sécurité';
    }
    return 'Général';
  }
}
