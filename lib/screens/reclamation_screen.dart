import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/commune_header.dart';

class ReclamationScreen extends StatefulWidget {
  const ReclamationScreen({super.key});

  @override
  State<ReclamationScreen> createState() => _ReclamationScreenState();
}

class _ReclamationScreenState extends State<ReclamationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _quartierController = TextEditingController();
  final _objetController = TextEditingController();
  final _descriptionController = TextEditingController();
  File? _attachment;
  String? _attachmentName;
  bool _isSubmitting = false;

  final List<String> _categories = [
    'Voirie & Routes',
    'Éclairage public',
    'Eau & Assainissement',
    'Environnement & Propreté',
    'Sécurité',
    'Bruit',
    'Autre',
  ];

  String? _selectedCategorie;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _quartierController.dispose();
    _objetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Choisir une source',
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppTheme.primary),
              title: Text(
                'Appareil photo',
                style: GoogleFonts.cairo(fontSize: 14),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromSource(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.primary),
              title: Text(
                'Galerie',
                style: GoogleFonts.cairo(fontSize: 14),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromSource(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromSource(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final file = await picker.pickImage(source: source, imageQuality: 70);
      if (!mounted || file == null) return;
      setState(() {
        _attachment = File(file.path);
        _attachmentName = file.path.split('/').last;
      });
    } catch (e) {
      if (mounted) {
        _showSnackBar('Impossible de sélectionner l\'image: $e', AppTheme.error);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.cairo(fontSize: 13)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _phoneController.clear();
    _emailController.clear();
    _quartierController.clear();
    _objetController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedCategorie = null;
      _attachment = null;
      _attachmentName = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    try {
      final result = await ApiService().submitReclamation(
        citizenName: _nameController.text.trim(),
        citizenPhone: _phoneController.text.trim(),
        citizenEmail: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        quartier: _quartierController.text.trim(),
        categorie: _selectedCategorie ?? '',
        objet: _objetController.text.trim(),
        description: _descriptionController.text.trim(),
        attachment: _attachment,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (result['success'] == true) {
        _showSnackBar('Réclamation soumise avec succès !', AppTheme.secondary);
        _clearForm();
      } else {
        _showSnackBar(
          result['message']?.toString() ?? 'Erreur lors de l\'envoi',
          AppTheme.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showSnackBar('Erreur lors de l\'envoi: $e', AppTheme.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          // Curved edge-to-edge header
          CommuneHeader(
            title: 'Nouvelle Réclamation',
            subtitle: 'Signaler un incident • CityAccess',
          ),

          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Déposer une Réclamation',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Remplissez ce formulaire pour alerter les services communaux',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Form card
                  Container(
                    decoration: AppTheme.cardDecoration,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Name
                            _buildOutlinedField(
                              controller: _nameController,
                              label: 'Nom complet *',
                              icon: Icons.person_outline,
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Requis' : null,
                            ),
                            const SizedBox(height: 16),

                            // Phone
                            _buildOutlinedField(
                              controller: _phoneController,
                              label: 'Téléphone *',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Requis' : null,
                            ),
                            const SizedBox(height: 16),

                            // Email
                            _buildOutlinedField(
                              controller: _emailController,
                              label: 'Email (Optionnel)',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),

                            // Quartier
                            _buildOutlinedField(
                              controller: _quartierController,
                              label: 'Quartier / Secteur *',
                              icon: Icons.location_city_outlined,
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Requis' : null,
                            ),
                            const SizedBox(height: 16),

                            // Category dropdown
                            _buildOutlinedDropdown(),
                            const SizedBox(height: 16),

                            // Objet
                            _buildOutlinedField(
                              controller: _objetController,
                              label: 'Objet de la réclamation *',
                              icon: Icons.title_outlined,
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Requis' : null,
                            ),
                            const SizedBox(height: 16),

                            // Description
                            _buildOutlinedField(
                              controller: _descriptionController,
                              label: 'Description détaillée *',
                              icon: Icons.description_outlined,
                              maxLines: 4,
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Requis' : null,
                            ),
                            const SizedBox(height: 20),

                            // Attachment section
                            _buildAttachmentSection(),

                            const SizedBox(height: 28),

                            // Submit button - solid Emerald Green
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.secondary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.send,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Soumettre la réclamation',
                                            style: GoogleFonts.cairo(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlinedField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: GoogleFonts.cairo(fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.cairo(
              fontSize: 13.5,
              color: AppTheme.textMuted,
            ),
            prefixIcon: Icon(icon, color: AppTheme.primary, size: 20),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.8),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.error),
            ),
            errorStyle: GoogleFonts.cairo(
              fontSize: 12,
              color: AppTheme.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutlinedDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedCategorie,
          style: GoogleFonts.cairo(fontSize: 14),
          decoration: InputDecoration(
            labelText: 'Catégorie de l\'incident *',
            labelStyle: GoogleFonts.cairo(
              fontSize: 13.5,
              color: AppTheme.textMuted,
            ),
            prefixIcon: const Icon(Icons.category, color: AppTheme.primary, size: 20),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.8),
            ),
            errorStyle: GoogleFonts.cairo(
              fontSize: 12,
              color: AppTheme.error,
            ),
          ),
          items: _categories.map((c) {
            return DropdownMenuItem(
              value: c,
              child: Text(c, style: GoogleFonts.cairo(fontSize: 14, color: AppTheme.textPrimary)),
            );
          }).toList(),
          onChanged: (v) => setState(() => _selectedCategorie = v),
          validator: (v) => v == null ? 'Requis' : null,
        ),
      ],
    );
  }

  Widget _buildAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pièce jointe (Photo)',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_attachment != null)
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.borderLight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    _attachment!,
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      iconSize: 20,
                      padding: const EdgeInsets.all(4),
                      onPressed: () => setState(() {
                        _attachment = null;
                        _attachmentName = null;
                      }),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  left: 8,
                  right: 40,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _attachmentName ?? '',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.borderLight,
              border: Border.all(color: AppTheme.borderLight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickImage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    color: AppTheme.primary,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ajouter une photo',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Appareil photo / Galerie (optionnel)',
                    style: GoogleFonts.cairo(
                      fontSize: 10.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
