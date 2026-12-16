import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final settings = app.settings;

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),

                // App header
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/city_access_logo.jpg',
                      height: 80,
                      width: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'CityAccess',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E408A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Commune de Bni Tadjite',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blueGrey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  settings['commune_description'] ??
                      'Plateforme numérique officielle de la commune.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Info cards
                _infoCard(
                  context,
                  icon: Icons.location_on,
                  title: 'Adresse',
                  value: settings['address'] ??
                      'Commune de Bni Tadjite\nProvince de Figuig, Oriental\nMaroc',
                ),
                const SizedBox(height: 12),

                _infoCard(
                  context,
                  icon: Icons.phone,
                  title: 'Téléphone',
                  value: settings['phone'] ?? '+212 661 23 45 67',
                ),
                const SizedBox(height: 12),

                _infoCard(
                  context,
                  icon: Icons.email,
                  title: 'Email',
                  value: settings['email'] ?? 'contact@commune-bnitadjite.ma',
                ),
                const SizedBox(height: 12),

                _infoCard(
                  context,
                  icon: Icons.access_time,
                  title: 'Horaires',
                  value: '${settings['hours_week'] ?? 'Lundi - Jeudi : 08h00 - 16h30'}\n${settings['hours_friday'] ?? 'Vendredi : 08h00 - 16h30'}',
                ),
                const SizedBox(height: 32),

                // App version
                Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey[400]),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blueGrey[100] ?? Colors.grey),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E408A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF1E408A), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey[500],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

