import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// On-device spoken summary used when the AI service cannot be reached.
///
/// It reads the same screen data the AI service would receive and speaks a
/// short sentence in English, Hindi or Marathi with the phone's own
/// text-to-speech, so it needs no internet and no API key. Only screens whose
/// data is real are supported (the wallet screen still shows placeholder
/// numbers, so it is deliberately not spoken).
class LocalVoiceSummary {
  LocalVoiceSummary._();
  static final LocalVoiceSummary instance = LocalVoiceSummary._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  /// Called when speech finishes or is stopped.
  VoidCallback? onDone;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(false);
    _tts.setCompletionHandler(() => onDone?.call());
    _tts.setCancelHandler(() => onDone?.call());
    _tts.setErrorHandler((_) => onDone?.call());
    _ready = true;
  }

  static String _locale(String lang) =>
      lang == 'hi' ? 'hi-IN' : (lang == 'mr' ? 'mr-IN' : 'en-IN');

  /// Speaks the summary. Returns false when this screen has no local summary or
  /// the phone cannot speak.
  Future<bool> speak({
    required String screenName,
    required Map<String, dynamic> data,
    required String lang,
  }) async {
    final text = buildText(screenName, data, lang);
    if (text == null) return false;
    try {
      await _init();
      var locale = _locale(lang);
      final ok = await _tts.isLanguageAvailable(locale);
      if (ok != true) {
        // Marathi voice missing -> Hindi reads Devanagari; otherwise English.
        locale = lang == 'mr' ? 'hi-IN' : 'en-IN';
        if (await _tts.isLanguageAvailable(locale) != true) locale = 'en-US';
      }
      await _tts.setLanguage(locale);
      final r = await _tts.speak(text);
      return r == 1;
    } catch (e) {
      debugPrint('[LocalVoiceSummary] failed: $e');
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  static int _n(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

  @visibleForTesting
  static String? buildText(String screen, Map<String, dynamic> d, String lang) {
    final hi = lang == 'hi';
    final mr = lang == 'mr';
    switch (screen) {
      case 'dashboard':
        final name = '${d['worker_name'] ?? ''}'.trim();
        final avail = d['is_available'] == true;
        final jobs = _n(d['available_jobs']);
        final rec = _n(d['recommended_jobs']);
        final apps = _n(d['active_applications']);
        if (hi) {
          return 'नमस्ते $name। आप काम के लिए ${avail ? 'उपलब्ध हैं' : 'उपलब्ध नहीं हैं'}। '
              'आपके पास $jobs काम हैं, जिनमें से $rec आपके लिए सही हैं। आपकी $apps अर्ज़ियाँ हैं।';
        }
        if (mr) {
          return 'नमस्कार $name. तुम्ही कामासाठी ${avail ? 'उपलब्ध आहात' : 'उपलब्ध नाही'}. '
              'तुमच्याजवळ $jobs कामे आहेत, त्यापैकी $rec तुमच्यासाठी योग्य आहेत. तुमचे $apps अर्ज आहेत.';
        }
        return 'Hello $name. You are ${avail ? 'available' : 'not available'} for jobs. '
            'There are $jobs jobs near you, and $rec are recommended for you. '
            'You have $apps applications.';
      case 'marketplace':
        final total = _n(d['total_open_jobs']);
        final rec = _n(d['recommended_count']);
        if (hi) return 'अभी $total काम खुले हैं। इनमें से $rec आपके लिए सही हैं।';
        if (mr) return 'सध्या $total कामे खुली आहेत. त्यापैकी $rec तुमच्यासाठी योग्य आहेत.';
        return 'There are $total open jobs. $rec of them are recommended for you.';
      case 'my_jobs':
        final active = _n(d['active_jobs']);
        final waiting = _n(d['pending_confirmation']);
        final done = _n(d['completed_jobs']);
        if (hi) return 'आपके $active काम चालू हैं, $waiting पक्के होने का इंतज़ार कर रहे हैं, और $done पूरे हो चुके हैं।';
        if (mr) return 'तुमची $active कामे सुरू आहेत, $waiting पक्की होण्याची वाट पाहत आहेत, आणि $done पूर्ण झाली आहेत.';
        return 'You have $active active jobs, $waiting waiting for confirmation, and $done completed.';
      case 'booking_detail':
        final service = '${d['service'] ?? ''}'.trim();
        final price = _n(d['estimated_price']);
        final time = '${d['scheduled_time'] ?? ''}'.trim();
        final km = d['distance_km'];
        final kmText = km == null ? '' : ' $km';
        if (hi) {
          return 'यह $service का काम है। कीमत $price रुपये है।'
              '${time.isEmpty ? '' : ' समय $time है।'}'
              '${km == null ? '' : ' ग्राहक$kmText किलोमीटर दूर है।'}';
        }
        if (mr) {
          return 'हे $service चे काम आहे. किंमत $price रुपये आहे.'
              '${time.isEmpty ? '' : ' वेळ $time आहे.'}'
              '${km == null ? '' : ' ग्राहक$kmText किलोमीटर दूर आहे.'}';
        }
        return 'This is a $service job. The price is $price rupees.'
            '${time.isEmpty ? '' : ' Time is $time.'}'
            '${km == null ? '' : ' The customer is$kmText kilometres away.'}';
    }
    return null;
  }
}
