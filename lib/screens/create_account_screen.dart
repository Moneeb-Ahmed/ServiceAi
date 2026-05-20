import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../widgets/bottom_nav_shell.dart';
import '../widgets/three_dots_loader.dart';
import '../main.dart'; // To access the global 'supabase' client

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationKey = GlobalKey();
  
  // Profile Fields
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  late final TextEditingController _autoCompleteCtrl;
  late final FocusNode _locationFocusNode;
  late final ScrollController _scrollCtrl;

  // Auth Fields
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  static const List<String> _allAreas = [
    'G-13, Islamabad', 'F-10, Islamabad', 'G-11, Islamabad', 'I-8, Islamabad', 'F-7, Islamabad', 'F-8, Islamabad', 'E-11, Islamabad', 'G-10, Islamabad', 'G-9, Islamabad', 'I-10, Islamabad',
    'Gulberg, Lahore', 'DHA, Lahore', 'Model Town, Lahore', 'Johar Town, Lahore', 'Bahria Town, Lahore',
    'Clifton, Karachi', 'DHA, Karachi', 'Gulshan-e-Iqbal, Karachi', 'PECHS, Karachi', 'North Nazimabad, Karachi',
    'Cantt, Multan', 'Gulgasht, Multan', 'Bosan Road, Multan', 'New Multan',
    'D Ground, Faisalabad', 'Peoples Colony, Faisalabad', 'Madina Town, Faisalabad', 'Gulberg, Faisalabad',
    'Saddar, Rawalpindi', 'Bahria Town, Rawalpindi', 'DHA, Rawalpindi', 'Satellite Town, Rawalpindi',
  ];

  @override
  void initState() {
    super.initState();
    _phoneCtrl.text = '+92';
    _autoCompleteCtrl = TextEditingController();
    _locationFocusNode = FocusNode();
    _scrollCtrl = ScrollController();

    _locationFocusNode.addListener(_onFocusChange);
    _autoCompleteCtrl.addListener(_onTextChanged);
  }

  void _onFocusChange() {
    setState(() {});
    if (_locationFocusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (_locationKey.currentContext != null) {
          Scrollable.ensureVisible(
            _locationKey.currentContext!,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: 0.05,
          );
        }
      });
    }
  }

  void _onTextChanged() {
    setState(() {});
    if (_locationFocusNode.hasFocus && _autoCompleteCtrl.text.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (_locationKey.currentContext != null) {
          Scrollable.ensureVisible(
            _locationKey.currentContext!,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: 0.05,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locationFocusNode.removeListener(_onFocusChange);
    _locationFocusNode.dispose();
    _autoCompleteCtrl.removeListener(_onTextChanged);
    _autoCompleteCtrl.dispose();
    _scrollCtrl.dispose();
    
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    final colors = Theme.of(context).colorScheme;

    // Check if the error seems to be internet/connection related
    final isConnectionError = message.toLowerCase().contains('socket') || 
                              message.toLowerCase().contains('connection') || 
                              message.toLowerCase().contains('network') ||
                              message.toLowerCase().contains('failed host') ||
                              message.toLowerCase().contains('clientexception');

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isConnectionError ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isConnectionError 
                  ? "Internet issue: Please check your connection and try again."
                  : message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: colors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    FocusScope.of(context).unfocus();

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final location = _autoCompleteCtrl.text.trim();

    try {
      // Check if phone number is already registered in the public.users table
      final existingUser = await supabase
          .from('users')
          .select('phone')
          .eq('phone', phone)
          .maybeSingle();

      if (existingUser != null) {
        _showErrorSnackbar('This phone number is already registered to another account.');
        setState(() => _isLoading = false);
        return;
      }

      // 1. Supabase Auth Sign Up
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'phone': phone,
          'location': location,
        },
      );

      final user = response.user;
      if (user != null) {
        if (!mounted) return;
        final provider = context.read<BookingProvider>();

        // 2. Save profile details locally and to the users table via ApiService.updateProfile
        await provider.saveUserData(
          name: name,
          phone: phone,
          location: location,
        );

        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BottomNavShell()),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      _showErrorSnackbar(e.message);
    } on SocketException catch (e) {
      _showErrorSnackbar(e.message);
    } catch (e) {
      _showErrorSnackbar(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: colors.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title ──────────────────────────────────────────────────
                  Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    'Join ServiceAI to book local services easily',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1, end: 0),

                  const SizedBox(height: 32),

                  // ── Name Field ─────────────────────────────────────────────
                  _buildLabel('Full Name', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Your Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),

                  const SizedBox(height: 16),

                  // ── WhatsApp Number Field ──────────────────────────────────
                  _buildLabel('WhatsApp Number', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: '+923123456789',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty || v.trim() == '+92') {
                        return 'Phone number is required';
                      }
                      if (!v.trim().startsWith('+92')) {
                        return 'Phone number must start with +92';
                      }
                      if (v.trim().length < 13) {
                        return 'Enter a valid WhatsApp number (e.g. +923123456789)';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ── Location Field ─────────────────────────────────────────
                  Container(
                    key: _locationKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Your Location', colors),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _autoCompleteCtrl,
                          focusNode: _locationFocusNode,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Location / Address',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Location is required'
                              : null,
                        ),
                        if (_locationFocusNode.hasFocus && _autoCompleteCtrl.text.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildSuggestionsList(colors),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Email Field ────────────────────────────────────────────
                  _buildLabel('Email Address', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Enter your email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Email is required';
                      }
                      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!emailRegex.hasMatch(v.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ── Password Field ─────────────────────────────────────────
                  _buildLabel('Password', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'Create a password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword 
                            ? Icons.visibility_off_outlined 
                            : Icons.visibility_outlined,
                          color: colors.onSurfaceVariant,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Password is required';
                      }
                      if (v.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // ── Confirm Password Field ──────────────────────────────────
                  _buildLabel('Confirm Password', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _confirmPasswordCtrl,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _isLoading ? null : _signUp(),
                    decoration: InputDecoration(
                      hintText: 'Confirm your password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword 
                            ? Icons.visibility_off_outlined 
                            : Icons.visibility_outlined,
                          color: colors.onSurfaceVariant,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (v != _passwordCtrl.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 36),

                  // ── Sign Up Button ─────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signUp,
                      style: _isLoading
                          ? ElevatedButton.styleFrom(
                              disabledBackgroundColor: colors.mutedFill,
                              elevation: 0,
                            )
                          : null,
                      child: _isLoading
                          ? ThreeDotsLoader(color: colors.primary, size: 12.0)
                          : const Text('Sign Up'),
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

  Widget _buildSuggestionsList(ColorScheme colors) {
    final query = _autoCompleteCtrl.text.toLowerCase();
    final suggestions = _allAreas
        .where((area) => area.toLowerCase().contains(query))
        .toList();

    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      constraints: const BoxConstraints(maxHeight: 180),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: suggestions.length,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            color: colors.border.withOpacity(0.3),
          ),
          itemBuilder: (context, index) {
            final option = suggestions[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              title: Text(
                option,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              leading: Icon(Icons.location_on, color: colors.primary, size: 16),
              onTap: () {
                setState(() {
                  _autoCompleteCtrl.text = option;
                  _locationFocusNode.unfocus();
                });
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ColorScheme colors) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
      );
}
