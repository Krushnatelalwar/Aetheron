import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/holographic_panel.dart';
import '../widgets/glowing_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isAdminMode = false;
  bool _isLoading = false;

  void _handleLogin() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter credentials')),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    final authService = Provider.of<AuthService>(context, listen: false);
    final success = await authService.login(
      _usernameController.text, 
      _passwordController.text,
      asAdmin: _isAdminMode,
    );
    
    if (!mounted) return;
    setState(() => _isLoading = false);
    
    if (success) {
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      String msg = 'Login failed. Invalid credentials.';
      if (!_isAdminMode && _usernameController.text.trim() == 'admin_solapur') {
        msg = 'Admin ID detected. Please switch to ADMIN mode above.';
      } else if (_isAdminMode) {
        msg = 'Admin login failed. Check ID and Password.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.alertRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark 
                ? [AppColors.backgroundDark, AppColors.surfaceDark]
                : [AppColors.backgroundLight, AppColors.surfaceLight],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isAdminMode ? Icons.admin_panel_settings : Icons.water_drop, 
                    size: 80, 
                    color: isDark ? AppColors.primary : AppColors.secondary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _isAdminMode ? 'ADMINISTRATOR LOGIN' : 'CITIZEN PORTAL',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isAdminMode 
                      ? 'Municipal Command Center Access'
                      : 'Smart Solapur Water Governance',
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // Role Toggle
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildRoleTab('CITIZEN', !_isAdminMode, isDark)),
                        Expanded(child: _buildRoleTab('ADMIN', _isAdminMode, isDark)),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: HolographicPanel(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _buildField(
                            controller: _usernameController,
                            label: _isAdminMode ? 'Admin ID' : 'Username / Phone',
                            icon: _isAdminMode ? Icons.badge : Icons.person,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 16),
                          _buildField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock_clock,
                            isDark: isDark,
                            obscureText: true,
                          ),
                          const SizedBox(height: 32),
                          _isLoading
                              ? const CircularProgressIndicator()
                              : GlowingButton(
                                  text: 'ENTER PORTAL',
                                  isFullWidth: true,
                                  onPressed: _handleLogin,
                                ),
                          
                          if (_isAdminMode) ...[
                            const SizedBox(height: 16),
                            Text(
                              'Hint: ${_usernameController.text.isEmpty ? "admin_solapur" : "secure_admin_123"}',
                              style: TextStyle(color: isDark ? Colors.white24 : Colors.black12, fontSize: 10),
                            ),
                          ],
                          
                          if (!_isAdminMode) ...[
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'New user?', 
                                  style: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pushNamed(context, '/register'),
                                  child: Text(
                                    'REGISTER NOW', 
                                    style: TextStyle(
                                      color: isDark ? AppColors.primary : AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleTab(String label, bool isActive, bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _isAdminMode = label == 'ADMIN'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? (isDark ? AppColors.primary : AppColors.secondary) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isActive ? (isDark ? Colors.black : Colors.white) : (isDark ? Colors.white70 : Colors.black54),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(color: isDark ? Colors.white : AppColors.textPrimaryLight, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, fontSize: 12),
        prefixIcon: Icon(
          icon, 
          color: isDark ? AppColors.primary : AppColors.secondary,
          size: 20,
        ),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: isDark ? AppColors.primary : AppColors.secondary)),
      ),
    );
  }
}
