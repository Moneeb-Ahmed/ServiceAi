import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../config/api_config.dart';
import '../providers/booking_provider.dart';
import '../widgets/bottom_nav_shell.dart';
import '../widgets/three_dots_loader.dart';

class ReportIssueScreen extends StatefulWidget {
  final String? bookingId;
  final String? providerName;

  const ReportIssueScreen({
    super.key,
    this.bookingId,
    this.providerName,
  });

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  String _issueType = 'Select issue type';
  final _detailsCtrl = TextEditingController();
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;

  static const List<String> _issueOptions = [
    'Select issue type',
    'App bug / Technical issue',
    'Payment or billing issue',
    'Account or profile issue',
    'Provider did not show up (No Show)',
    'Late arrival / Delay',
    'Poor service quality',
    'Overcharging / Price dispute',
    'Unprofessional behavior',
    'General feedback / Suggestion',
    'Other issue',
  ];

  @override
  void dispose() {
    _detailsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final colors = Theme.of(context).colorScheme;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library, color: colors.primary),
                title: Text('Choose from Gallery',
                    style: TextStyle(color: colors.onSurface)),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(Icons.photo_camera, color: colors.primary),
                title: Text('Take a Photo',
                    style: TextStyle(color: colors.onSurface)),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );

    if (source != null) {
      try {
        final XFile? pickedFile = await _picker.pickImage(
          source: source,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          setState(() {
            _imageFile = pickedFile;
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _submitIssue() async {
    FocusScope.of(context).unfocus();
    if (_issueType == 'Select issue type') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the type of issue.')),
      );
      return;
    }

    final details = _detailsCtrl.text.trim();
    if (details.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write details about the issue.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bp = context.read<BookingProvider>();
      final userName = bp.userName;
      final userPhone = bp.userPhone;
      final bookingId = widget.bookingId ?? 
          ((widget.providerName == null) ? '' : (bp.currentBooking?.bookingId ?? ''));

      // Prepare image base64 data:
      String? imageBase64;
      if (_imageFile != null) {
        try {
          final bytes = await File(_imageFile!.path).readAsBytes();
          imageBase64 = base64Encode(bytes);
        } catch (e) {
          debugPrint('Error encoding image: $e');
        }
      }

      final response = await http.post(
        Uri.parse(ApiConfig.reportIssue),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'userName': userName,
          'userPhone': userPhone,
          'bookingId': bookingId,
          'issueType': _issueType,
          'details': details,
          'imageBase64': imageBase64,
        }),
      );

      final result = jsonDecode(response.body);

      if (mounted) {
        setState(() => _isLoading = false);

        if (response.statusCode == 200 && result['success'] == true) {
          final colors = Theme.of(context).colorScheme;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (c) => AlertDialog(
              backgroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(
                'Issue Submitted',
                style: TextStyle(
                    color: colors.onSurface, fontWeight: FontWeight.bold),
              ),
              content: Text(
                'Our AI assistant has received your report (ID: ${result['issueId']}). We will review the details, contact the provider if necessary, and get back to you shortly.',
                style: TextStyle(color: colors.onSurface, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const BottomNavShell()),
                      (route) => false,
                    );
                  },
                  child: const Text('OK'),
                )
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(result['message'] ??
                    'Failed to submit report. Please try again.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'Report an Issue',
            style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
          iconTheme: IconThemeData(color: colors.onSurface),
        ),
        body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.providerName != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.report_problem, color: colors.error, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.providerName!,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: colors.onSurface),
                          ),
                          if (widget.bookingId != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Booking ID: ${widget.bookingId}',
                              style: TextStyle(
                                  fontSize: 12, color: colors.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Text(
              'What was the issue?',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: colors.onSurface),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _issueType,
                  dropdownColor: colors.surface,
                  style: TextStyle(
                    color: _issueType == 'Select issue type'
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  items: _issueOptions
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _issueType = v!),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Write Details',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: colors.onSurface),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _detailsCtrl,
              maxLines: 5,
              style: TextStyle(color: colors.onSurface),
              decoration:
                  const InputDecoration(hintText: 'Tell us what happened...'),
            ),
            const SizedBox(height: 24),

            // Image Picker Section
            if (_imageFile == null)
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _pickImage,
                icon: Icon(Icons.add_a_photo, color: colors.primary),
                label: Text('Add Photo (Optional)',
                    style: TextStyle(color: colors.primary)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colors.primary),
                  minimumSize: const Size.fromHeight(48),
                ),
              )
            else
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                      image: DecorationImage(
                        image: FileImage(File(_imageFile!.path)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _imageFile = null),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: _isLoading
                    ? ElevatedButton.styleFrom(
                        disabledBackgroundColor: colors.mutedFill,
                        elevation: 0,
                      )
                    : ElevatedButton.styleFrom(
                        backgroundColor: colors.error,
                        foregroundColor: colors.onError,
                      ),
                onPressed: _isLoading ? null : _submitIssue,
                child: _isLoading
                    ? ThreeDotsLoader(color: colors.primary, size: 12.0)
                    : const Text('Submit Issue'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
