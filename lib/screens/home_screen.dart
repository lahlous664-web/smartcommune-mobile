import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../utils/commune_header.dart';
import '../utils/service_helper.dart';
import '../providers/app_provider.dart';
import '../models/service_model.dart';
import '../models/actualite_model.dart';
import '../screens/services_screen.dart';
import '../screens/actualites_screen.dart';
import '../screens/contact_screen.dart';
import '../screens/reclamation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardScreen(
        onReclamation: 2,
        onContact: 3,
        onServices: 1,
        onActualites: 4,
      ),
      const ServicesScreen(),
      const ReclamationScreen(),
      const ContactScreen(),
      const ActualitesScreen(),
    ];
  }

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildModernNavBar(),
    );
  }

  Widget _buildModernNavBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              return GoogleFonts.cairo(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              );
            }),
          ),
          child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onTabSelected,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          indicatorColor: AppTheme.primary.withValues(alpha: 0.1),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          height: 70,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, size: 24),
              selectedIcon: Icon(Icons.home, size: 24),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.build_circle_outlined, size: 24),
              selectedIcon: Icon(Icons.build_circle, size: 24),
              label: 'Services',
            ),
            NavigationDestination(
              icon: Icon(Icons.flag_outlined, size: 24),
              selectedIcon: Icon(Icons.flag, size: 24),
              label: 'Réclamations',
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_page_outlined, size: 24),
              selectedIcon: Icon(Icons.contact_page, size: 24),
              label: 'Contact',
            ),
            NavigationDestination(
              icon: Icon(Icons.newspaper_outlined, size: 24),
              selectedIcon: Icon(Icons.newspaper, size: 24),
              label: 'Actualités',
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final int onReclamation;
  final int onContact;
  final int onServices;
  final int onActualites;

  const DashboardScreen({
    super.key,
    required this.onReclamation,
    required this.onContact,
    required this.onServices,
    required this.onActualites,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppProvider>().loadServices();
        context.read<AppProvider>().loadActualites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGradientHeader(app),

              const SizedBox(height: 24),

              _buildStatsSection(app),

              const SizedBox(height: 24),

              _buildSectionTitle(
                context,
                'Services Populaires',
                onPressed: () {
                  final homeState =
                      context.findAncestorStateOfType<_HomeScreenState>();
                  if (homeState != null) {
                    homeState._onTabSelected(widget.onServices);
                  }
                },
              ),

              const SizedBox(height: 12),

              Consumer<AppProvider>(
                builder: (context, app, _) {
                  if (app.isLoadingServices && app.services.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (app.services.isEmpty) {
                    return _buildEmptyState(
                      icon: Icons.handyman_outlined,
                      title: app.error != null
                          ? 'Erreur: ${app.error}'
                          : 'Aucun service disponible',
                      onRetry: app.error != null
                          ? () => context.read<AppProvider>().loadServices()
                          : null,
                    );
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.82,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: app.services.length > 6 ? 6 : app.services.length,
                    itemBuilder: (context, index) {
                      final service = app.services[index];
                      return _buildServiceCard(context, service);
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              _buildSectionTitle(
                context,
                'Dernières Actualités',
                onPressed: () {
                  final homeState =
                      context.findAncestorStateOfType<_HomeScreenState>();
                  if (homeState != null) {
                    homeState._onTabSelected(widget.onActualites);
                  }
                },
              ),

              const SizedBox(height: 12),

              Consumer<AppProvider>(
                builder: (context, app, _) {
                  if (app.isLoadingActualites && app.actualites.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  if (app.actualites.isEmpty) {
                    return _buildEmptyState(
                      icon: Icons.article_outlined,
                      title: app.error != null
                          ? 'Erreur: ${app.error}'
                          : 'Aucune actualité disponible',
                      onRetry: () =>
                          context.read<AppProvider>().loadActualites(),
                    );
                  }
                  return SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: app.actualites.length > 3 ? 3 : app.actualites.length,
                      itemBuilder: (context, index) {
                        final act = app.actualites[index];
                        return _buildActualiteCard(context, act);
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              _buildSectionTitle(
                context,
                'Actions Rapides',
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      context,
                      'Déposer une Réclamation',
                      Icons.flag_outlined,
                      const Color(0xFFF472B6), // Pink
                      () {
                        final homeState =
                            context.findAncestorStateOfType<_HomeScreenState>();
                        if (homeState != null) {
                          homeState._onTabSelected(widget.onReclamation);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      context,
                      'Nous Contacter',
                      Icons.email_outlined,
                      AppTheme.secondary,
                      () {
                        final homeState =
                            context.findAncestorStateOfType<_HomeScreenState>();
                        if (homeState != null) {
                          homeState._onTabSelected(widget.onContact);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGradientHeader(AppProvider app) {
    return CommuneHeader(
      title: 'Commune de Bni Tadjite',
      subtitle: 'Services Municipaux & Citoyenneté',
    );
  }

  Widget _buildStatsSection(AppProvider app) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Services Disponibles',
            app.isLoadingServices ? '...' : '${app.services.length}',
            Icons.build_outlined,
            AppTheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Actualités Publiées',
            app.isLoadingActualites ? '...' : '${app.actualites.length}',
            Icons.article_outlined,
            AppTheme.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (appIsLoading(label, value))
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  bool appIsLoading(String label, String value) {
    return value == '...';
  }

  Widget _buildSectionTitle(BuildContext context, String title,
      {VoidCallback? onPressed}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        if (onPressed != null)
          TextButton(
            onPressed: onPressed,
            child: Text(
              'Voir tous',
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceModel service) {
    final icon = ServiceHelper.getServiceIcon(service);
    final color = ServiceHelper.getServiceColor(service);
    final category = ServiceHelper.getServiceCategory(service);

    return Container(
      decoration: AppTheme.cardDecoration,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon badge
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              Text(
                service.title,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                category,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              if (service.delay != null && service.delay!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    service.delay!,
                    style: GoogleFonts.cairo(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActualiteCard(BuildContext context, ActualiteModel act) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          if (act.image != null && act.image!.isNotEmpty)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                act.image!,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 110,
                  width: double.infinity,
                  color: AppTheme.border,
                  child: Icon(
                    Icons.newspaper,
                    color: AppTheme.textMuted,
                    size: 40,
                  ),
                ),
              ),
            )
          else
            Container(
              height: 110,
              width: double.infinity,
              color: AppTheme.border,
              child: Icon(
                Icons.newspaper,
                color: AppTheme.textMuted,
                size: 40,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        act.category,
                        style: GoogleFonts.cairo(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      act.publishedAt != null
                          ? '${act.publishedAt!.day}/${act.publishedAt!.month}/${act.publishedAt!.year}'
                          : '',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  act.title,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, size: 48, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onRetry,
              child: Text(
                'Réessayer',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
