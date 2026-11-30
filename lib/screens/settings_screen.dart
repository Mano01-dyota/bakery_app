import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;

import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../models/settings.dart';
import 'auth/login_screen.dart';
import '../core/theme.dart';
import '../widgets/premium_page_background.dart';
import 'settings/help_center_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ImagePicker _picker = ImagePicker();
  
  final _bakeryNameCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _bizPhoneCtrl = TextEditingController();

  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _bizEmailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _bakeryNameCtrl.dispose();
    _gstCtrl.dispose();
    _addressCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _bizPhoneCtrl.dispose();
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _bizEmailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo(SettingsProvider provider, BakerySettings settings) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 400, maxHeight: 400);
      if (image != null) {
        final bytes = await image.readAsBytes();
        settings.logoBase64 = base64Encode(bytes);
        await provider.updateSettings(settings);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logo updated successfully!')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _saveChanges(SettingsProvider provider) async {
    setState(() => _isSaving = true);
    try {
      final settings = provider.settings;
      settings.bakeryName = _bakeryNameCtrl.text;
      settings.gstNumber = _gstCtrl.text;
      settings.address = _addressCtrl.text;
      settings.state = _stateCtrl.text;
      settings.pincode = _pincodeCtrl.text;
      settings.phoneNumber = _bizPhoneCtrl.text;
      settings.personalMobile = _mobileCtrl.text;
      settings.email = _bizEmailCtrl.text;

      await provider.updateSettings(settings);

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        if (_nameCtrl.text != user.displayName) {
          await user.updateDisplayName(_nameCtrl.text);
        }
        if (_passwordCtrl.text.isNotEmpty) {
          await user.updatePassword(_passwordCtrl.text);
          _passwordCtrl.clear();
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved successfully!')));
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        // Handle specific re-authentication required error
        if (e.code == 'requires-recent-login') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Changing password requires recent login. Please log out and log in again.')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Auth error: ${e.message}')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving settings: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PremiumPageBackground(
      heroImage: AppIllustrations.settings,
      title: 'Bakery',
      subtitle: 'Settings',
      gradient: AppGradients.glassGradient,
      floatingIcons: const [Icons.settings_rounded, Icons.store_rounded, Icons.tune_rounded, Icons.build_circle_rounded, Icons.kitchen_rounded],
      slivers: [
        Consumer<SettingsProvider>(
          builder: (context, provider, child) {
            final settings = provider.settings;
            final user = FirebaseAuth.instance.currentUser;
            final authProvider = Provider.of<AuthProvider>(context, listen: false);

            if (!_initialized && !provider.isLoading) {
              _bakeryNameCtrl.text = settings.bakeryName;
              _gstCtrl.text = settings.gstNumber;
              _addressCtrl.text = settings.address;
              _stateCtrl.text = settings.state;
              _pincodeCtrl.text = settings.pincode;
              _bizPhoneCtrl.text = settings.phoneNumber;
              
              _nameCtrl.text = user?.displayName ?? '';
              _mobileCtrl.text = settings.personalMobile.isEmpty ? (user?.phoneNumber ?? '') : settings.personalMobile;
              _bizEmailCtrl.text = settings.email.isEmpty ? (user?.email ?? '') : settings.email;
              
              // Schedule setting initialized to true after build to avoid state issues
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _initialized = true);
              });
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Container(
                    decoration: AppTheme.glassDecoration(context),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'Business Profile'),
                        
                        Center(
                          child: GestureDetector(
                            onTap: () => _pickLogo(provider, settings),
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: AppColors.primaryAccent.withValues(alpha: 0.1),
                                  backgroundImage: settings.logoBase64.isNotEmpty 
                                    ? MemoryImage(base64Decode(settings.logoBase64))
                                    : null,
                                  child: settings.logoBase64.isEmpty 
                                    ? const Icon(Icons.add_a_photo, size: 40, color: AppColors.primaryAccent)
                                    : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryAccent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.edit, size: 16, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().fadeIn().scale(),
                        const SizedBox(height: 24),

                        _buildTextField(context, 'Bakery Name', _bakeryNameCtrl),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'GST Number', _gstCtrl),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'Address', _addressCtrl, maxLines: 3),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildTextField(context, 'State', _stateCtrl)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildTextField(context, 'Pincode', _pincodeCtrl)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'Business Phone', _bizPhoneCtrl),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: 0.1),
                  
                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    decoration: AppTheme.glassDecoration(context),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'Contact & Security'),
                        
                        _buildTextField(context, 'Your Name', _nameCtrl),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'Mobile Number', _mobileCtrl),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'Business Email', _bizEmailCtrl),
                        const SizedBox(height: 16),
                        _buildTextField(context, 'New Password (Optional)', _passwordCtrl, obscureText: true),
                        
                        const Padding(
                          padding: EdgeInsets.only(top: 16.0),
                          child: Text(
                            "Note: Email and Phone changes here apply to your business receipts and contacts, not your core login credentials for security reasons. Enter a new password only if you wish to change your login password.",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  Container(
                    decoration: AppTheme.glassDecoration(context),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'App Preferences'),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Dark Mode', style: (Theme.of(context).textTheme.titleLarge!)),
                          subtitle: Text(settings.isDarkMode ? 'Enabled' : 'Disabled', style: (Theme.of(context).textTheme.bodyMedium!)),
                          trailing: Switch(
                            value: settings.isDarkMode,
                            onChanged: (val) async {
                              settings.isDarkMode = val;
                              await provider.updateSettings(settings);
                            },
                            activeColor: AppColors.primaryAccent,
                          ),
                        ).animate().fadeIn().slideX(begin: 0.1),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    decoration: AppTheme.glassDecoration(context),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, 'Help & Support'),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Help Center', style: (Theme.of(context).textTheme.titleLarge!)),
                          subtitle: Text('Guides and tutorials', style: (Theme.of(context).textTheme.bodyMedium!)),
                          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.primaryAccent),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
                            );
                          },
                        ).animate().fadeIn().slideX(begin: 0.1),
                        const Divider(color: Colors.white24),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Reset App Tours', style: (Theme.of(context).textTheme.titleLarge!)),
                          subtitle: Text('Show all tooltips again', style: (Theme.of(context).textTheme.bodyMedium!)),
                          trailing: const Icon(Icons.refresh_rounded, color: AppColors.primaryAccent),
                          onTap: () async {
                            settings.hasSeenInventoryTour = false;
                            settings.hasSeenRecipeTour = false;
                            settings.hasSeenOrdersTour = false;
                            settings.hasSeenReportsTour = false;
                            await provider.updateSettings(settings);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('App tours reset successfully!'), backgroundColor: AppColors.successGreen),
                              );
                            }
                          },
                        ).animate().fadeIn().slideX(begin: 0.1),
                        const Divider(color: Colors.white24),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Replay Onboarding', style: (Theme.of(context).textTheme.titleLarge!)),
                          subtitle: Text('Show welcome carousel', style: (Theme.of(context).textTheme.bodyMedium!)),
                          trailing: const Icon(Icons.play_circle_fill_rounded, color: AppColors.primaryAccent),
                          onTap: () async {
                            settings.hasSeenOnboarding = false;
                            await provider.updateSettings(settings);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Onboarding reset! Restart app to view.'), backgroundColor: AppColors.successGreen),
                              );
                            }
                          },
                        ).animate().fadeIn().slideX(begin: 0.1),
                      ],
                    ),
                  ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
                  
                  const SizedBox(height: AppSpacing.lg),

                  // Save Changes Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : () => _saveChanges(provider),
                      icon: _isSaving 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.save_rounded, color: Colors.white),
                      label: Text(_isSaving ? 'Saving...' : 'Save Changes', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),

                  const SizedBox(height: 16),

                  // Logout Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await authProvider.logout();
                        
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout_rounded, color: Colors.white),
                      label: const Text('Log Out', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 2,
                      ),
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                ]),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Text(title, style: Theme.of(context).textTheme.headlineMedium).animate().fadeIn(),
    );
  }

  Widget _buildTextField(BuildContext context, String label, TextEditingController controller, {int maxLines = 1, bool obscureText = false}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }
}
