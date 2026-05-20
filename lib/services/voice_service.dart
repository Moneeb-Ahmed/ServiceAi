import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  static final SpeechToText _speech = SpeechToText();
  static bool _isListening = false;
  static bool _initialized = false;

  // Active callbacks
  static Function(String text)? _activeOnResult;
  static Function()? _activeOnListeningStopped;
  static Function(String errorMessage)? _activeOnError;

  static Future<bool> initialize() async {
    final micPermission = await Permission.microphone.request();
    if (!micPermission.isGranted) return false;

    _initialized = await _speech.initialize(
      onError: (error) {
        print('Speech error: ${error.errorMsg}');
        _isListening = false;
        _activeOnError?.call(error.errorMsg);
      },
      onStatus: (status) {
        print('Speech status: $status');
        if (status == 'done' || status == 'notListening') {
          if (_isListening) {
            _isListening = false;
            _activeOnListeningStopped?.call();
          }
        }
      },
    );
    return _initialized;
  }

  static Future<void> startListening({
    required Function(String text) onResult,
    required Function() onListeningStarted,
    required Function() onListeningStopped,
    required Function(String errorMessage) onError,
  }) async {
    _activeOnResult = onResult;
    _activeOnListeningStopped = onListeningStopped;
    _activeOnError = onError;

    if (!_initialized) {
      _initialized = await initialize();
    }
    if (!_initialized) {
      onError('Speech initialization failed.');
      return;
    }

    final available = _speech.isAvailable;
    if (available) {
      _isListening = true;
      onListeningStarted();

      // Look for Urdu locale (ur_PK or ur-PK) to support extremely accurate voice recognition in Pakistan
      String? selectedLocaleId;
      try {
        final locales = await _speech.locales();
        for (var locale in locales) {
          final id = locale.localeId.toLowerCase().replaceAll('_', '-');
          if (id == 'ur-pk' || id == 'ur_pk') {
            selectedLocaleId = locale.localeId;
            break;
          }
        }
        if (selectedLocaleId == null) {
          for (var locale in locales) {
            if (locale.localeId.toLowerCase().contains('ur')) {
              selectedLocaleId = locale.localeId;
              break;
            }
          }
        }
      } catch (e) {
        print('Error fetching locales: $e');
      }

      await _speech.listen(
        onResult: (result) {
          String finalWords = result.recognizedWords;
          if (containsUrdu(finalWords)) {
            finalWords = transliterateUrduToRoman(finalWords);
          }

          if (result.finalResult) {
            _activeOnResult?.call(finalWords);
            _isListening = false;
            _activeOnListeningStopped?.call();
          } else {
            // Live partial result
            _activeOnResult?.call(finalWords);
          }
        },
        localeId: selectedLocaleId,
        listenMode: ListenMode.dictation,
        cancelOnError: false,
        partialResults: true,
      );
    } else {
      onError('Speech recognition is not available on this device.');
    }
  }

  static Future<void> stopListening() async {
    await _speech.stop();
    _isListening = false;
  }

  static bool get isListening => _isListening;
  static bool get isAvailable => _speech.isAvailable;

  // Urdu detection helper
  static bool containsUrdu(String text) {
    return RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]').hasMatch(text);
  }

  // Smart Transliteration function to turn recognized Urdu to clean Roman English
  static String transliterateUrduToRoman(String urduText) {
    String text = urduText.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return '';

    // Direct word map for common Urdu words to clean Roman English
    final wordMap = {
      'مجھے': 'mujhe',
      'پلمبر': 'plumber',
      'الیکٹریشن': 'electrician',
      'صفائی': 'safai',
      'چاہیے': 'chahiye',
      'کارپینٹر': 'carpenter',
      'مستری': 'mistri',
      'بجلی': 'bijli',
      'کام': 'kaam',
      'کلینر': 'cleaner',
      'سروس': 'service',
      'موبائل': 'mobile',
      'ٹیکنیشن': 'technician',
      'واشنگ': 'washing',
      'پینٹر': 'painter',
      'پائپ': 'pipe',
      'لیک': 'leak',
      'فکس': 'fix',
      'ٹوٹا': 'toota',
      'تھیک': 'theek',
      'ٹھیک': 'theek',
      'کرنا': 'karna',
      'ہے': 'hai',
      'ہوں': 'hoon',
      'کے': 'kay',
      'کی': 'ki',
      'کا': 'ka',
      'کو': 'ko',
      'میں': 'mein',
      'پر': 'par',
      'سے': 'say',
      'آج': 'aaj',
      'کل': 'kal',
      'ابھی': 'abhi',
      'جلدی': 'jaldi',
      'صبح': 'subah',
      'شام': 'shaam',
      'دوپہر': 'dopehar',
      'رات': 'raat',
      'ٹائم': 'time',
      'گھر': 'ghar',
      'آفیس': 'office',
      'آفس': 'office',
      'دکان': 'dukan',
      'گاڑی': 'gari',
      'موٹر': 'motor',
      'پانی': 'paani',
      'اے سی': 'ac',
      'پنکھا': 'fan',
      'فریج': 'fridge',
      'واشنگ مشین': 'washing machine',
      'استری': 'iron',
      'ٹی وی': 'tv',
      'کیبل': 'cable',
      'انٹرنیٹ': 'internet',
      'وائی فائی': 'wifi',
      'کیمرہ': 'camera',
      'گیٹ': 'gate',
      'تالا': 'lock',
      'چابی': 'chabi',
      'دیوار': 'wall',
      'فرش': 'floor',
      'چھت': 'roof',
      'باغ': 'garden',
      'پودے': 'plants',
      'گیراج': 'garage',
      'کچن': 'kitchen',
      'باتھ روم': 'bathroom',
      'کمرہ': 'kamra',
      'بلاک': 'block',
      'گلی': 'gali',
      'روڈ': 'road',
      'سیکٹر': 'sector',
      'اسلام آباد': 'islamabad',
      'راولپنڈی': 'rawalpindi',
      'لاہور': 'lahore',
      'کراچی': 'karachi',
      'فیصل آباد': 'faisalabad',
      'ملتان': 'multan',
      'پشاور': 'peshawar',
      'کوئٹہ': 'quetta',
      'والا': 'wala',
      'والی': 'wali',
      'والے': 'wale',
    };

    const Map<String, String> charMap = {
      'ا': 'a',
      'آ': 'aa',
      'ب': 'b',
      'پ': 'p',
      'ت': 't',
      'ٹ': 't',
      'ث': 's',
      'ج': 'j',
      'چ': 'ch',
      'ح': 'h',
      'خ': 'kh',
      'د': 'd',
      'ڈ': 'd',
      'ذ': 'z',
      'ر': 'r',
      'ڑ': 'r',
      'ز': 'z',
      'ژ': 'zh',
      'س': 's',
      'ش': 'sh',
      'ص': 's',
      'ض': 'z',
      'ط': 't',
      'ظ': 'z',
      'ع': 'a',
      'غ': 'gh',
      'ف': 'f',
      'ق': 'q',
      'ک': 'k',
      'گ': 'g',
      'ل': 'l',
      'م': 'm',
      'ن': 'n',
      'ں': 'n',
      'و': 'w',
      'ہ': 'h',
      'ھ': 'h',
      'ء': '',
      'ی': 'y',
      'ے': 'e',
      'ِ': 'i',
      'ُ': 'u',
      'َ': 'a',
    };

    List<String> words = text.split(' ');
    List<String> transliteratedWords = [];

    for (var word in words) {
      if (RegExp(r'^[a-zA-Z0-9\p{P}]+$', unicode: true).hasMatch(word)) {
        transliteratedWords.add(word);
        continue;
      }

      final matchedKey = wordMap.keys.firstWhere(
        (key) => key == word,
        orElse: () => '',
      );

      if (matchedKey.isNotEmpty) {
        transliteratedWords.add(wordMap[matchedKey]!);
        continue;
      }

      String romanWord = '';
      for (int i = 0; i < word.length; i++) {
        String char = word[i];
        romanWord += charMap[char] ?? '';
      }

      if (romanWord.isNotEmpty) {
        transliteratedWords.add(romanWord);
      } else {
        transliteratedWords.add(word);
      }
    }

    return transliteratedWords.join(' ');
  }
}
