import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../widgets/bottom_nav_shell.dart';
import '../widgets/three_dots_loader.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  late final TextEditingController _autoCompleteCtrl;
  late final FocusNode _locationFocusNode;
  late final ScrollController _scrollCtrl;
  bool _isSaving = false;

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
  }

  void _onTextChanged() {
    setState(() {});
    if (_locationFocusNode.hasFocus && _autoCompleteCtrl.text.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }


  static const List<String> _allAreas = [
    'G-13, Islamabad', 'F-10, Islamabad', 'G-11, Islamabad', 'I-8, Islamabad', 'F-7, Islamabad', 'F-8, Islamabad', 'E-11, Islamabad', 'G-10, Islamabad', 'G-9, Islamabad', 'I-10, Islamabad',
    'Gulberg, Lahore', 'DHA, Lahore', 'Model Town, Lahore', 'Johar Town, Lahore', 'Bahria Town, Lahore',
    'Clifton, Karachi', 'DHA, Karachi', 'Gulshan-e-Iqbal, Karachi', 'PECHS, Karachi', 'North Nazimabad, Karachi',
    'Cantt, Multan', 'Gulgasht, Multan', 'Bosan Road, Multan', 'New Multan',
    'D Ground, Faisalabad', 'Peoples Colony, Faisalabad', 'Madina Town, Faisalabad', 'Gulberg, Faisalabad',
    'Saddar, Rawalpindi', 'Bahria Town, Rawalpindi', 'DHA, Rawalpindi', 'Satellite Town, Rawalpindi',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locationFocusNode.removeListener(_onFocusChange);
    _locationFocusNode.dispose();
    _autoCompleteCtrl.removeListener(_onTextChanged);
    _autoCompleteCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await context.read<BookingProvider>().saveUserData(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          location: _autoCompleteCtrl.text.trim(),
        );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BottomNavShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // ── Header ──────────────────────────────────────────────────
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: isDark
                                ? []
                                : [
                                    BoxShadow(
                                      color: colors.primary.withOpacity(0.15),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              'assets/icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Welcome to ServiceAI',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please enter your details to continue',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  // ── Fields ───────────────────────────────────────────────────
                  _buildLabel('Your Name', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Your Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),

                  const SizedBox(height: 16),
                  _buildLabel('WhatsApp Number', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '+923123456789',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty || v.trim() == '+92') {
                        return 'Phone number is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),
                  _buildLabel('Your Location', colors),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _autoCompleteCtrl,
                    focusNode: _locationFocusNode,
                    decoration: const InputDecoration(
                      hintText: 'Location',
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


                  const SizedBox(height: 36),

                  // ── CTA ──────────────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _submit,
                      style: _isSaving
                          ? ElevatedButton.styleFrom(
                              disabledBackgroundColor: colors.mutedFill,
                              elevation: 0,
                            )
                          : null,
                      child: _isSaving
                          ? ThreeDotsLoader(color: colors.primary, size: 12.0)
                          : const Text('Get Started'),
                    ),
                  ),

                  const SizedBox(height: 24),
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
