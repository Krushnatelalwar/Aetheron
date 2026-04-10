import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';

import '../core/theme/app_colors.dart';
import '../services/location_service.dart';
import '../services/complaint_service.dart';
import '../models/complaint_model.dart';
import '../services/auth_service.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';
import 'dart:math';

class IssueReportingScreen extends StatefulWidget {
  const IssueReportingScreen({super.key});

  @override
  State<IssueReportingScreen> createState() => _IssueReportingScreenState();
}

class _IssueReportingScreenState extends State<IssueReportingScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  String? _selectedCategory;
  bool _isLocating = false;

  Future<void> _pickImage() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _imageFile = photo;
        });
      }
    } catch (e) {
      if (kDebugMode) print("Error picking image: $e");
    }
  }

  void _detectLocation() async {
    setState(() => _isLocating = true);
    final coords = await LocationService.getCurrentLocation();
    final address = await LocationService.getAddressFromCoordinates(coords['latitude']!, coords['longitude']!);
    
    setState(() {
      _addressController.text = address;
      _isLocating = false;
    });
  }

  void _submitReport() {
    if (_selectedCategory == null || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: isDark ? AppColors.primary : AppColors.secondary, width: 1),
          ),
          title: Text('Confirm Submission', 
            style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight),
          ),
          content: Text(
            'Are you sure you want to submit this report? Verified complaints earn JalPoints.',
            style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                final auth = Provider.of<AuthService>(context, listen: false);
                final complaintService = Provider.of<ComplaintService>(context, listen: false);
                
                final newComplaint = ComplaintModel(
                  id: (1040 + Random().nextInt(9000)).toString(),
                  userId: auth.currentUser?.id ?? 'guest',
                  category: _selectedCategory!,
                  description: _descriptionController.text,
                  latitude: 17.6599, // Should ideally come from LocationService cache
                  longitude: 75.9064,
                  address: _addressController.text.isNotEmpty ? _addressController.text : "Auto-detected Location",
                  createdAt: DateTime.now(),
                  status: ComplaintStatus.pending,
                  photoUrl: _imageFile?.path, // Local path for preview
                );

                complaintService.addComplaint(newComplaint);

                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Return to dashboard
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.accentGreen,
                    content: Text('Report submitted successfully! Admin will review shortly.'),
                  ),
                );
              },
              child: Text('SUBMIT', 
                style: TextStyle(
                  color: isDark ? AppColors.primary : AppColors.secondary, 
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _reportViaWhatsApp() {
    if (_selectedCategory == null || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category and add a description')),
      );
      return;
    }

    final locationText = _addressController.text.isNotEmpty 
        ? _addressController.text 
        : "GPS Location (Auto-detected)";

    final message = "Water Issue Report – JalNirnay AI\n"
        "Location: ${locationText}\n"
        "Issue Type: ${_selectedCategory}\n"
        "Description: ${_descriptionController.text}";

    final phoneNumber = "919322242762"; // Official complaint number
    final urlString = "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";
    final url = Uri.parse(urlString);

    try {
      launchUrl(url, mode: LaunchMode.externalApplication);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Opening WhatsApp...'),
        ),
      );
    } catch (e) {
      if (kDebugMode) print("Error launching WhatsApp: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Could not open WhatsApp. Please ensure it is installed.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final categories = [l10n.leak, l10n.illegalConnection, l10n.lowPressure, l10n.waterTheft];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.reportIssue.toUpperCase()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Box
            HolographicPanel(
              glowColor: AppColors.alertRed,
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.alertRed, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.issueWarning,
                      style: TextStyle(
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight, 
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Photo Shortcut
            InkWell(
              onTap: _pickImage,
              child: HolographicPanel(
                padding: _imageFile != null ? EdgeInsets.zero : const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: _imageFile != null 
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            Image.file(
                              File(_imageFile!.path), 
                              height: 150, 
                              width: double.infinity, 
                              fit: BoxFit.cover,
                            ),
                            IconButton(
                              onPressed: () => setState(() => _imageFile = null),
                              icon: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close, size: 16, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined, 
                            size: 40, 
                            color: isDark ? AppColors.primary : AppColors.secondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'CAPTURE PHOTO EVIDENCE', 
                            style: TextStyle(
                              color: isDark ? AppColors.primary : AppColors.secondary, 
                              fontSize: 12, 
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Category Selection
            Text(
              'ISSUE CATEGORY', 
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                fontSize: 13, 
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            HolographicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  dropdownColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  hint: Text(
                    'Select Category', 
                    style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                  isExpanded: true,
                  items: categories.map((cat) => DropdownMenuItem<String>(
                    value: cat,
                    child: Text(
                      cat, 
                      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight),
                    ),
                  )).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Location
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LOCATION', 
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                    fontSize: 13, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _isLocating ? null : _detectLocation,
                  icon: _isLocating 
                      ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location, size: 16),
                  label: Text(_isLocating ? 'LOCATING...' : 'AUTO-DETECT', style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
            HolographicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _addressController,
                maxLines: 2,
                style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Enter address manually or auto-detect',
                  hintStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            Text(
              'DESCRIPTION', 
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                fontSize: 13, 
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            HolographicPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _descriptionController,
                maxLines: 4,
                style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Describe the issue...',
                  hintStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Buttons
            GlowingButton(
              text: 'SUBMIT VERIFIED REPORT',
              isFullWidth: true,
              onPressed: _submitReport,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _reportViaWhatsApp,
                icon: const Icon(Icons.chat, color: Colors.green),
                label: const Text('REPORT VIA WHATSAPP', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.green, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}
