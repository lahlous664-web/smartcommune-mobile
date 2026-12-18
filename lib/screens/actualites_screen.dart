import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/app_theme.dart';
import '../utils/commune_header.dart';
import '../providers/app_provider.dart';
import '../models/actualite_model.dart';

class ActualitesScreen extends StatefulWidget {
  const ActualitesScreen({super.key});

  @override
  State<ActualitesScreen> createState() => _ActualitesScreenState();
}

class _ActualitesScreenState extends State<ActualitesScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppProvider>().loadActualites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    var filtered = app.actualites.where((a) {
      final title = a.title.toLowerCase();
      final desc = a.description.toLowerCase();
      final cat = a.category.toLowerCase();
      return title.contains(_searchQuery.toLowerCase()) ||
          desc.contains(_searchQuery.toLowerCase()) ||
          cat.contains(_searchQuery.toLowerCase());
    }).toList();

    final selectedCategory = _selectedCategory;
    if (selectedCategory != null && selectedCategory.isNotEmpty) {
      filtered = filtered.where((a) {
        return a.category.toLowerCase() ==
            selectedCategory.toLowerCase();
      }).toList();
    }

    final categories = <String>{};
    for (final a in app.actualites) {
      categories.add(a.category);
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          CommuneHeader(
            title: 'Actualités',
            subtitle: 'Restez informé des actualités de votre commune',
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSearchBar(),
          ),

          const SizedBox(height: 12),

          SizedBox(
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
                      onSelected: (val) =>
                          setState(() => _selectedCategory = null),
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
                final cat = categories.elementAt(index - 1);
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      cat,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? _getCategoryColor(cat)
                            : AppTheme.textSecondary,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (val) =>
                        setState(() => _selectedCategory = val ? cat : null),
                    backgroundColor: Colors.white,
                    checkmarkColor: _getCategoryColor(cat),
                    selectedColor: serviceTint(_getCategoryColor(cat)),
                    side: BorderSide(
                      color: isSelected ? _getCategoryColor(cat) : AppTheme.borderLight,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: Consumer<AppProvider>(
              builder: (context, app, _) {
                if (app.isLoadingActualites && app.actualites.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (filtered.isEmpty) {
                  final hasError =
                      app.error != null && app.actualites.isEmpty;
                  return _buildEmptyState(
                    icon: hasError
                        ? Icons.error_outline
                        : Icons.article_outlined,
                    title: hasError
                        ? 'Erreur de chargement'
                        : 'Aucune actualité trouvée',
                    subtitle: hasError
                        ? app.error
                        : 'Aucune actualité ne correspond à votre recherche',
                    onRetry:
                        hasError ? () => app.loadActualites(force: true) : null,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => app.loadActualites(force: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const ClampingScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final act = filtered[index];
                      return _buildActualiteCard(context, act);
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
          hintText: 'Rechercher une actualité...',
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

  Widget _buildActualiteCard(BuildContext context, ActualiteModel act) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              memCacheWidth: 800,
              fadeInDuration: const Duration(milliseconds: 150),
              errorWidget: (context, error, stackTrace) => Container(
                height: 180,
                width: double.infinity,
                color: AppTheme.borderLight,
                child: const Icon(
                  Icons.newspaper,
                  color: AppTheme.textMuted,
                  size: 48,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: serviceTint(AppTheme.primary),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: serviceBorder(AppTheme.primary)),
                      ),
                      child: Text(
                        act.category,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatDateDDMMYYYY(act.publishedAt),
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  act.title,
                  style: GoogleFonts.cairo(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Text(
                  ActualiteModel.stripHtml(act.description),
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      padding: EdgeInsets.zero,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lire la suite',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: AppTheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    String? subtitle,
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
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                subtitle,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(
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
