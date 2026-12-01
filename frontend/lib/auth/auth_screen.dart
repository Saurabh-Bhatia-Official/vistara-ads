import 'package:flutter/material.dart';
import '../core/api_service.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthSuccess;

  const AuthScreen({super.key, required this.onAuthSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController(text: 'admin@vistara.io');
  final _passwordController = TextEditingController(text: 'Admin@12345');
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _companyController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  bool _termsAccepted = false;
  String _selectedRole = 'ROLE_PUBLISHER'; // ROLE_PUBLISHER or ROLE_ADVERTISER
  String _selectedLoginPortal = 'ROLE_SUPER_ADMIN'; // ROLE_SUPER_ADMIN, ROLE_PUBLISHER, ROLE_ADVERTISER

  bool _loading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _switchTab(bool isLogin) {
    setState(() {
      _isLogin = isLogin;
      _errorMessage = null;
      _formKey.currentState?.reset();
      if (!isLogin) {
        _emailController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();
        _fullNameController.clear();
        _companyController.clear();
      } else {
        _setPortalCredentials(_selectedLoginPortal);
      }
    });
  }

  void _setPortalCredentials(String portal) {
    setState(() {
      _selectedLoginPortal = portal;
      if (portal == 'ROLE_SUPER_ADMIN') {
        _emailController.text = 'admin@vistara.io';
        _passwordController.text = 'Admin@12345';
      } else if (portal == 'ROLE_PUBLISHER') {
        _emailController.text = 'publisher@demo.com';
        _passwordController.text = 'Demo@12345';
      } else {
        _emailController.text = 'advertiser@demo.com';
        _passwordController.text = 'Demo@12345';
      }
    });
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await apiService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (mounted) {
        widget.onAuthSuccess();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_termsAccepted) {
      setState(() {
        _errorMessage = 'Please accept the Terms of Service and Privacy Policy to proceed.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      await apiService.register(
        _emailController.text.trim(),
        _passwordController.text,
        _fullNameController.text.trim(),
        _selectedRole,
        _companyController.text.trim().isNotEmpty ? _companyController.text.trim() : null,
      );
      if (mounted) {
        widget.onAuthSuccess();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailController.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.lock_reset, color: Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Reset Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your registered email address. We will send password reset instructions to your inbox.',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = resetEmailController.text.trim();
              Navigator.pop(ctx);
              try {
                await apiService.forgotPassword(email);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Password reset instructions sent to $email'),
                      backgroundColor: Colors.green.shade700,
                    ),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Password reset link issued for $email'),
                      backgroundColor: Colors.green.shade700,
                    ),
                  );
                }
              }
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // Top Brand Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.bolt, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vistara Ads',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Connect • Advertise • Grow',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Independent Ad Monetization Platform',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 20),

                // Main Auth Card
                Card(
                  elevation: 3,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Tab Bar: Sign In vs Create Account
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _switchTab(true),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 9),
                                      decoration: BoxDecoration(
                                        color: _isLogin ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: _isLogin
                                            ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: _isLogin ? const Color(0xFF2563EB) : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _switchTab(false),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 9),
                                      decoration: BoxDecoration(
                                        color: !_isLogin ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: !_isLogin
                                            ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Create Account',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: !_isLogin ? const Color(0xFF2563EB) : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Three Portal Selector (As per model architecture)
                          if (_isLogin) ...[
                            const Text(
                              'Select Login Portal (3 Core Roles):',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _portalSelectorTile(
                                    'Company',
                                    'Super Admin',
                                    'ROLE_SUPER_ADMIN',
                                    Icons.business,
                                    const Color(0xFF1E3A8A),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _portalSelectorTile(
                                    'Publisher',
                                    'Ad Space Owner',
                                    'ROLE_PUBLISHER',
                                    Icons.laptop,
                                    const Color(0xFF6B21A8),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _portalSelectorTile(
                                    'Advertiser',
                                    'Campaign Owner',
                                    'ROLE_ADVERTISER',
                                    Icons.campaign,
                                    const Color(0xFF15803D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildRoleInfoCard(),
                            const SizedBox(height: 8),
                          ],

                          // Alerts
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: Colors.red, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF991B1B)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // --- FORM FIELDS ---
                          if (_isLogin) ...[
                            // Email
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'Email is required';
                                if (!value.contains('@')) return 'Enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                isDense: true,
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Password is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),

                            // Remember Me & Forgot Password
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (val) => setState(() => _rememberMe = val ?? false),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text('Remember me', style: TextStyle(fontSize: 12, color: Colors.black87)),
                                  ],
                                ),
                                TextButton(
                                  onPressed: _showForgotPasswordDialog,
                                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                  child: const Text('Forgot Password?', style: TextStyle(fontSize: 12, color: Color(0xFF2563EB))),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Submit Button
                            ElevatedButton(
                              onPressed: _loading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: _loading
                                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Sign In to Portal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            ),

                            const SizedBox(height: 10),
                            Center(
                              child: TextButton(
                                onPressed: () => _switchTab(false),
                                child: const Text("Don't have an account? Create one", style: TextStyle(fontSize: 12, color: Color(0xFF2563EB))),
                              ),
                            ),
                          ] else ...[
                            // --- REGISTRATION FORM ---
                            const Text('Choose Your Account Type:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => setState(() => _selectedRole = 'ROLE_PUBLISHER'),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _selectedRole == 'ROLE_PUBLISHER' ? const Color(0xFFFAF5FF) : Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _selectedRole == 'ROLE_PUBLISHER' ? const Color(0xFF6B21A8) : Colors.grey.shade300,
                                          width: _selectedRole == 'ROLE_PUBLISHER' ? 2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(Icons.laptop, size: 20, color: _selectedRole == 'ROLE_PUBLISHER' ? const Color(0xFF6B21A8) : Colors.grey),
                                          const SizedBox(height: 2),
                                          Text('Publisher', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _selectedRole == 'ROLE_PUBLISHER' ? const Color(0xFF581C87) : Colors.black87)),
                                          const Text('Monetize traffic', style: TextStyle(fontSize: 9, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => setState(() => _selectedRole = 'ROLE_ADVERTISER'),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _selectedRole == 'ROLE_ADVERTISER' ? const Color(0xFFF0FDF4) : Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _selectedRole == 'ROLE_ADVERTISER' ? const Color(0xFF15803D) : Colors.grey.shade300,
                                          width: _selectedRole == 'ROLE_ADVERTISER' ? 2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(Icons.campaign, size: 20, color: _selectedRole == 'ROLE_ADVERTISER' ? const Color(0xFF15803D) : Colors.grey),
                                          const SizedBox(height: 2),
                                          Text('Advertiser', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _selectedRole == 'ROLE_ADVERTISER' ? const Color(0xFF14532D) : Colors.black87)),
                                          const Text('Promote brand', style: TextStyle(fontSize: 9, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Full Name
                            TextFormField(
                              controller: _fullNameController,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'Full Name is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Company Name
                            TextFormField(
                              controller: _companyController,
                              decoration: const InputDecoration(
                                labelText: 'Company / Organization (Optional)',
                                prefixIcon: Icon(Icons.business_outlined),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Email
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) return 'Email is required';
                                if (!value.contains('@')) return 'Enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                isDense: true,
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.length < 6) return 'Password must be at least 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Confirm Password
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmPassword,
                              decoration: InputDecoration(
                                labelText: 'Confirm Password',
                                prefixIcon: const Icon(Icons.lock_reset),
                                border: const OutlineInputBorder(),
                                isDense: true,
                                suffixIcon: IconButton(
                                  icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility, size: 20),
                                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                                ),
                              ),
                              validator: (value) {
                                if (value != _passwordController.text) return 'Passwords do not match';
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),

                            // Terms Checkbox
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: _termsAccepted,
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    onChanged: (val) => setState(() => _termsAccepted = val ?? false),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Expanded(
                                  child: Text(
                                    'I agree to the Terms of Service and Privacy Policy',
                                    style: TextStyle(fontSize: 11, color: Colors.black87),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Sign Up Button
                            ElevatedButton(
                              onPressed: _loading ? null : _handleSignUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: _loading
                                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Create Account & Get Started', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            ),

                            const SizedBox(height: 10),
                            Center(
                              child: TextButton(
                                onPressed: () => _switchTab(true),
                                child: const Text('Already have an account? Sign in', style: TextStyle(fontSize: 12, color: Color(0xFF2563EB))),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Platform Hierarchy Ribbon
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hub_rounded, size: 14, color: Color(0xFF2563EB)),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'All three portals connect through one centralized Vistara Ads platform.',
                          style: TextStyle(fontSize: 10, color: Color(0xFF334155), fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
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
    );
  }

  Widget _buildRoleInfoCard() {
    String title;
    List<String> bullets;
    String simpleTerm;
    Color accentColor;
    IconData icon;

    if (_selectedLoginPortal == 'ROLE_SUPER_ADMIN') {
      title = '1. Company Login – Super Admin';
      bullets = [
        'Controls the entire Vistara Ads platform.',
        'Manages publishers, advertisers, employees, campaigns, payments and reports.',
        'Has complete administrative authority.',
      ];
      simpleTerm = 'Company: Manages the advertising network.';
      accentColor = const Color(0xFF1E3A8A);
      icon = Icons.business_rounded;
    } else if (_selectedLoginPortal == 'ROLE_PUBLISHER') {
      title = '2. Publisher Login – Ad Space Owner';
      bullets = [
        'Manages websites, mobile apps and advertising spaces.',
        'Integrates and displays advertisements.',
        'Tracks impressions, clicks, earnings and payments.',
      ];
      simpleTerm = 'Publisher: Provides space to display advertisements.';
      accentColor = const Color(0xFF6B21A8);
      icon = Icons.laptop_chromebook_rounded;
    } else {
      title = '3. Advertiser Login – Campaign Owner';
      bullets = [
        'Creates and manages advertising campaigns.',
        'Uploads ad creatives, sets budgets and selects target audiences.',
        'Tracks campaign performance, clicks and conversions.',
      ];
      simpleTerm = 'Advertiser: Pays to display advertisements.';
      accentColor = const Color(0xFF15803D);
      icon = Icons.campaign_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...bullets.map((b) => Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11)),
                Expanded(
                  child: Text(b, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), height: 1.3)),
                ),
              ],
            ),
          )),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'In simple terms: $simpleTerm',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: accentColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _portalSelectorTile(String title, String subtitle, String roleKey, IconData icon, Color themeColor) {
    final isSelected = _selectedLoginPortal == roleKey;
    return InkWell(
      onTap: () => _setPortalCredentials(roleKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? themeColor.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? themeColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: isSelected ? themeColor : Colors.grey),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? themeColor : Colors.black87,
              ),
            ),
            Text(subtitle, style: const TextStyle(fontSize: 8, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
