import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../utils/commune_header.dart';
import '../utils/service_helper.dart';
import '../providers/app_provider.dart';
import '../models/service_model.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppProvider>().loadServices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    final allServices = app.services;

    var filtered = allServices.where((s) {
      final title = s.title.toLowerCase();
      final titleAr = s.titleAr.toLowerCase();
      final desc = s.description.toLowerCase();
      return title.contains(_searchQuery.toLowerCase()) ||
          titleAr.contains(_searchQuery.toLowerCase()) ||
          desc.contains(_searchQuery.toLowerCase());
    }).toList();

    final selectedCategory = _selectedCategory;
    if (selectedCategory != null && selectedCategory.isNotEmpty) {
      filtered = filtered.where((s) {
        final cat = ServiceHelper.getServiceCategory(s).toLowerCase();
        return cat == selectedCategory.toLowerCase();
      }).toList();
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          CommuneHeader(
            title: 'Services Municipaux',
            subtitle: 'Découvrez tous les services de votre commune',
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSearchBar(),
          ),

          const SizedBox(height: 12),

          _buildFilterChips(allServices),

          const SizedBox(height: 16),

          Expanded(
            child: Consumer<AppProvider>(
              builder: (context, app, _) {
                if (app.isLoadingServices && allServices.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (filtered.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.search_off_outlined,
                    title: app.error != null
                        ? 'Erreur: ${app.error}'
                        : 'Aucun service trouvé',
                    onRetry: app.error != null
                        ? () => context.read<AppProvider>().loadServices(force: true)
                        : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => app.loadServices(force: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const ClampingScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final service = filtered[index];
                      return _buildServiceListItem(context, service);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: TextField(
        onChanged: (val) => setState(() => _searchQuery = val),
        style: GoogleFonts.cairo(fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Rechercher un service...',
          hintStyle: GoogleFonts.cairo(
            fontSize: 14,
            color: AppTheme.textMuted,
          ),
          prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppTheme.textMuted),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips(List<ServiceModel> allServices) {
    final categories = <String>[];
    for (final s in allServices) {
      final cat = ServiceHelper.getServiceCategory(s);
      if (!categories.contains(cat)) {
        categories.add(cat);
      }
    }

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: FilterChip(
                label: Text(
                  'Tous',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _selectedCategory == null
                        ? AppTheme.primary
                        : AppTheme.textSecondary,
                  ),
                ),
                selected: _selectedCategory == null,
                onSelected: (val) => setState(() => _selectedCategory = null),
                backgroundColor: Colors.white,
                checkmarkColor: AppTheme.primary,
                selectedColor: serviceTint(AppTheme.primary),
                side: BorderSide(
                  color: _selectedCategory == null
                      ? AppTheme.primary
                      : AppTheme.borderLight,
                ),
              ),
            );
          }
          final cat = categories[index - 1];
          final isSelected = _selectedCategory == cat;
          final color = _getCategoryColor(cat);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                cat,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? color : AppTheme.textSecondary,
                ),
              ),
              selected: isSelected,
              onSelected: (val) => setState(() =>
                  _selectedCategory = val ? cat : null),
              backgroundColor: Colors.white,
              checkmarkColor: color,
              selectedColor: serviceTint(color),
              side: BorderSide(
                color: isSelected ? color : AppTheme.borderLight,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceListItem(BuildContext context, ServiceModel service) {
    final icon = ServiceHelper.getServiceIcon(service);
    final color = ServiceHelper.getServiceColor(service);
    final category = ServiceHelper.getServiceCategory(service);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: serviceTint(color),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: serviceBorder(color)),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          title: Text(
            service.title,
            style: GoogleFonts.cairo(
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text(
                category,
                style: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              if (service.description.isNotEmpty)
                Text(
                  service.description,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (service.delay != null && service.delay!.isNotEmpty)
                const SizedBox(height: 6),
              if (service.delay != null && service.delay!.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.access_time, size: 13, color: AppTheme.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      service.delay!,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: serviceTint(color),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: serviceBorder(color)),
            ),
            child: Text(
              category,
              style: GoogleFonts.cairo(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          onTap: () {},
        ),
      ),
    );
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'État Civil':
        return AppTheme.primary;
      case 'Urbanisme':
        return const Color(0xFFF97316);
      case 'Social':
        return const Color(0xFFEC4899);
      case 'Voirie':
        return const Color(0xFFFBBF24);
      case 'Environnement':
        return AppTheme.secondary;
      case 'Énergie':
        return const Color(0xFF6366F1);
      case 'Eau':
        return const Color(0xFF06B6D4);
      case 'Sécurité':
        return const Color(0xFFEF4444);
      default:
        return AppTheme.primary;
    }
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
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.borderLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, size: 56, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vérifiez votre recherche ou réessayez plus tard',
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
              child: Text(
                'Réessayer',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
