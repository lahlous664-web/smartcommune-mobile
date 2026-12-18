import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppTheme.borderLight)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  labelTextStyle: WidgetStateProperty.resolveWith((states) {
                    return GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    );
                  }),
                ),
                child: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onTabSelected,
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor: Colors.transparent,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  height: 64,
                  elevation: 0,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined, size: 22),
                      selectedIcon: Icon(Icons.home, size: 22),
                      label: 'Accueil',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.build_circle_outlined, size: 22),
                      selectedIcon: Icon(Icons.build_circle, size: 22),
                      label: 'Services',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.flag_outlined, size: 22),
                      selectedIcon: Icon(Icons.flag, size: 22),
                      label: 'Réclamations',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.contact_page_outlined, size: 22),
                      selectedIcon: Icon(Icons.contact_page, size: 22),
                      label: 'Contact',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.newspaper_outlined, size: 22),
                      selectedIcon: Icon(Icons.newspaper, size: 22),
                      label: 'Actualités',
                    ),
                  ],
                ),
              ),
            ),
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

  String _dayNameFr(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Lun';
      case DateTime.tuesday:
        return 'Mar';
      case DateTime.wednesday:
        return 'Mer';
      case DateTime.thursday:
        return 'Jeu';
      case DateTime.friday:
        return 'Ven';
      case DateTime.saturday:
        return 'Sam';
      case DateTime.sunday:
        return 'Dim';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayName = _dayNameFr(now.weekday);
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final dateText = '$dayName • $dateStr';

    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return Column(
          children: [
            CommuneHeader(
              title: 'Accueil',
              subtitle: 'Bienvenue sur le portail citoyen de Bni Tadjite',
              dateText: dateText,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await app.loadServices(force: true);
                  await app.loadActualites(force: true);
                },
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Services Municipaux Grid
                      _buildSectionTitle(
                        context,
                        'Services Municipaux',
                        onPressed: () {
                          final homeState =
                              context.findAncestorStateOfType<_HomeScreenState>();
                          if (homeState != null) {
                            homeState._onTabSelected(widget.onServices);
                          }
                        },
                      ),

                      const SizedBox(height: 12),

                      if (app.isLoadingServices && app.services.isEmpty)
                        const Center(child: CircularProgressIndicator())
                      else if (app.services.isEmpty)
                        _buildEmptyState(
                          icon: Icons.handyman_outlined,
                          title: app.error != null
                              ? 'Erreur: ${app.error}'
                              : 'Aucun service disponible',
                          onRetry: app.error != null
                              ? () => context
                                  .read<AppProvider>()
                                  .loadServices(force: true)
                              : null,
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 176,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount:
                              app.services.length > 6 ? 6 : app.services.length,
                          itemBuilder: (context, index) {
                            final service = app.services[index];
                            return _buildServiceCard(context, service);
                          },
                        ),

                      const SizedBox(height: 28),

                      // Dernières Actualités Horizontal List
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

                      if (app.isLoadingActualites && app.actualites.isEmpty)
                        const SizedBox.shrink()
                      else if (app.actualites.isEmpty)
                        _buildEmptyState(
                          icon: Icons.article_outlined,
                          title: app.error != null
                              ? 'Erreur: ${app.error}'
                              : 'Aucune actualité disponible',
                          onRetry: () => context
                              .read<AppProvider>()
                              .loadActualites(force: true),
                        )
                      else
                        SizedBox(
                          height: 264,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                app.actualites.length > 3 ? 3 : app.actualites.length,
                            itemBuilder: (context, index) {
                              final act = app.actualites[index];
                              return _buildActualiteCard(context, act);
                            },
                          ),
                        ),

                      const SizedBox(height: 28),

                      // Actions Rapides
                      _buildSectionTitle(
                        context,
                        'Actions Rapides',
                      ),

                      const SizedBox(height: 12),

                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                context,
                                label: 'Déposer une Réclamation',
                                icon: Icons.flag_outlined,
                                tintColor: const Color(0xFFFBCFE8),
                                borderColor: const Color(0xFFF472B6),
                                iconColor: const Color(0xFFEC4899),
                                onTap: () {
                                  final homeState =
                                      context
                                          .findAncestorStateOfType<
                                              _HomeScreenState>();
                                  if (homeState != null) {
                                    homeState
                                        ._onTabSelected(widget.onReclamation);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionCard(
                                context,
                                label: 'Nous Contacter',
                                icon: Icons.email_outlined,
                                tintColor: const Color(0xFFD1FAE5),
                                borderColor: const Color(0xFFA7F3D0),
                                iconColor: AppTheme.secondary,
                                onTap: () {
                                  final homeState =
                                      context
                                          .findAncestorStateOfType<
                                              _HomeScreenState>();
                                  if (homeState != null) {
                                    homeState._onTabSelected(widget.onContact);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================================
  // Section title
  // =========================================================================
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

  // =========================================================================
  // Service card (pastel tinted)
  // =========================================================================
  Widget _buildServiceCard(BuildContext context, ServiceModel service) {
    final color = ServiceHelper.getServiceColor(service);
    final icon = ServiceHelper.getServiceIcon(service);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: serviceBorder(color)),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Solid colored icon badge
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 14),
              Text(
                service.title,
                style: GoogleFonts.cairo(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: serviceTint(color),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: serviceBorder(color)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 10, color: color),
                    const SizedBox(width: 5),
                    Text(
                      service.delay ?? '',
                      style: GoogleFonts.cairo(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // Actualité card (horizontal list)
  // =========================================================================
  Widget _buildActualiteCard(BuildContext context, ActualiteModel act) {
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rounded top image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: CachedNetworkImage(
              imageUrl: act.image?.isNotEmpty == true ? act.image! : '',
              height: 112,
              width: double.infinity,
              fit: BoxFit.cover,
              memCacheWidth: 400,
              fadeInDuration: const Duration(milliseconds: 150),
              errorWidget: (context, error, stackTrace) => Container(
                height: 112,
                width: double.infinity,
                color: AppTheme.borderLight,
                child: const Icon(
                  Icons.newspaper,
                  color: AppTheme.textMuted,
                  size: 40,
                ),
              ),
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: serviceTint(AppTheme.primary),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: serviceBorder(AppTheme.primary)),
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
                      formatDateDDMMYYYY(act.publishedAt),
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
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  ActualiteModel.stripHtml(act.description),
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary,
                    height: 1.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // Action card (Actions Rapides)
  // =========================================================================
  Widget _buildActionCard(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color tintColor,
    required Color borderColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: tintColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // Empty state
  // =========================================================================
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
              color: AppTheme.borderLight,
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