import 'dart:async';
import 'package:flutter/material.dart';
import '../services/voice_service.dart';

enum VoiceButtonState { idle, listening, done }

class VoiceInputButton extends StatefulWidget {
  final Function(String text) onResult;
  final VoidCallback? onListeningStarted;
  final VoidCallback? onListeningStopped;

  const VoiceInputButton({
    super.key,
    required this.onResult,
    this.onListeningStarted,
    this.onListeningStopped,
  });

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton>
    with SingleTickerProviderStateMixin {
  VoiceButtonState _state = VoiceButtonState.idle;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  bool _voiceAvailable = true;
  Timer? _safetyTimer;
  bool _receivedResult = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _pulseController.reverse();
        } else if (status == AnimationStatus.dismissed &&
            _state == VoiceButtonState.listening) {
          _pulseController.forward();
        }
      });
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    final ok = await VoiceService.initialize();
    if (mounted) setState(() => _voiceAvailable = ok);
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_state == VoiceButtonState.listening) {
      _safetyTimer?.cancel();
      await VoiceService.stopListening();
      _pulseController.stop();
      if (mounted) setState(() => _state = VoiceButtonState.idle);
      widget.onListeningStopped?.call();
      return;
    }

    if (!_voiceAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone access is required to use voice search.'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    _receivedResult = false;
    _safetyTimer?.cancel();

    // Start safety timer: if no result within 10 seconds, stop listening
    _safetyTimer = Timer(const Duration(seconds: 10), () {
      if (mounted && _state == VoiceButtonState.listening && !_receivedResult) {
        VoiceService.stopListening();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No speech detected. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
        _pulseController.stop();
        setState(() => _state = VoiceButtonState.idle);
        widget.onListeningStopped?.call();
      }
    });

    await VoiceService.startListening(
      onListeningStarted: () {
        if (mounted) {
          setState(() => _state = VoiceButtonState.listening);
          _pulseController.forward();
          widget.onListeningStarted?.call();
        }
      },
      onListeningStopped: () {
        _safetyTimer?.cancel();
        if (mounted) {
          _pulseController.stop();
          widget.onListeningStopped?.call();
          // Short delay before showing the green tick — feels more natural
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) setState(() => _state = VoiceButtonState.done);
          });
          // Reset back to idle 2s after the tick appears (2500ms total)
          Future.delayed(const Duration(milliseconds: 2500), () {
            if (mounted) setState(() => _state = VoiceButtonState.idle);
          });
        }
      },
      onResult: (text) {
        _receivedResult = true;
        _safetyTimer?.cancel();
        if (text.isNotEmpty) widget.onResult(text);
      },
      onError: (errorMsg) {
        _safetyTimer?.cancel();
        if (mounted) {
          _pulseController.stop();
          setState(() => _state = VoiceButtonState.idle);
          widget.onListeningStopped?.call();

          // User friendly error mappings for standard speech errors
          String userFriendlyMsg = 'Speech recognition error.';
          if (errorMsg.contains('error_no_match')) {
            userFriendlyMsg = 'No speech recognized. Please speak clearly.';
          } else if (errorMsg.contains('error_speech_timeout')) {
            userFriendlyMsg = 'Speech timed out. Please try again.';
          } else if (errorMsg.contains('error_busy') || errorMsg.contains('error_recognizer_busy')) {
            userFriendlyMsg = 'Speech recognizer is busy. Please try again in a moment.';
          } else if (errorMsg.contains('error_network')) {
            userFriendlyMsg = 'Internet connection required for voice recognition.';
          } else if (errorMsg.contains('error_permission')) {
            userFriendlyMsg = 'Microphone permission is required.';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userFriendlyMsg),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color bgColor;
    IconData icon;

    switch (_state) {
      case VoiceButtonState.idle:
        bgColor = colors.primary;
        icon = Icons.mic;
        break;
      case VoiceButtonState.listening:
        bgColor = Colors.red.shade600;
        icon = Icons.mic;
        break;
      case VoiceButtonState.done:
        bgColor = Colors.green.shade600;
        icon = Icons.check;
        break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _handleTap,
          onLongPress: () async {
            if (_state == VoiceButtonState.listening) {
              _safetyTimer?.cancel();
              await VoiceService.stopListening();
              _pulseController.stop();
              if (mounted) setState(() => _state = VoiceButtonState.idle);
              widget.onListeningStopped?.call();
            }
          },
          child: ScaleTransition(
            scale: _state == VoiceButtonState.listening
                ? _pulseAnim
                : const AlwaysStoppedAnimation(1.0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                boxShadow: _state == VoiceButtonState.listening
                    ? [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 4,
                        ),
                      ]
                    : [],
              ),
              child: Icon(icon,
                  color: colors.brightness == Brightness.dark
                      ? colors.onPrimary
                      : Colors.white,
                  size: 22),
            ),
          ),
        ),
        if (_state == VoiceButtonState.listening)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Listening...',
              style: TextStyle(
                fontSize: 10,
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
