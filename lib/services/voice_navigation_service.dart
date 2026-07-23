import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceNavigationService {
  final FlutterTts _tts;
  final Set<String> _spokenInstructions = {};
  String? _lastInstruction;
  bool _isMuted = false;
  double _volume = 1.0;
  double _speechRate = 0.45;

  VoiceNavigationService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  Future<void> initialize({
    String language = 'id-ID',
    double volume = 1.0,
    double pitch = 1.0,
    double speechRate = 0.45,
  }) async {
    _volume = volume;
    _speechRate = speechRate;
    await _tts.setLanguage(language);
    await _tts.setVolume(volume);
    await _tts.setPitch(pitch);
    await _tts.setSpeechRate(speechRate);
    _tts.setCompletionHandler(() {});
  }

  void setMuted(bool muted) => _isMuted = muted;
  bool get isMuted => _isMuted;

  Future<void> announceInstruction({
    required String instruction,
    required double distance,
    bool force = false,
  }) async {
    if (_isMuted) return;
    if (!force && instruction == _lastInstruction) return;
    final norm = instruction.toLowerCase().trim();
    if (!force && _spokenInstructions.contains(norm)) return;
    _lastInstruction = instruction;
    _spokenInstructions.add(norm);
    if (_spokenInstructions.length > 50) _spokenInstructions.clear();
    await _playBeep();
    await Future.delayed(const Duration(milliseconds: 200));
    await _speak(instruction);
  }

  Future<void> speakSimple(String text) async {
    if (_isMuted) return;
    await _speak(text);
  }

  Future<void> announceArrival(String name) async {
    if (_isMuted) return;
    await _playBeep();
    await Future.delayed(const Duration(milliseconds: 300));
    await _speak('Anda telah sampai di $name');
  }

  Future<void> announceMeetingPoint(String name) async {
    if (_isMuted) return;
    await _speak('Meeting Point berada di sebelah $name');
  }

  Future<void> announceOffRoute() async {
    if (_isMuted) return;
    await _playBeep();
    await _speak('Rute dihitung ulang');
  }

  Future<void> announceEtaUpdate(String eta, String dist) async {
    if (_isMuted) return;
    await _speak('Estimasi tiba $eta, jarak $dist');
  }

  Future<void> announceAllSteps(List<Map<String, dynamic>> steps) async {
    if (_isMuted || steps.isEmpty) return;
    final maxAnn = steps.length > 5 ? 3 : steps.length;
    await _speak('Mulai navigasi');
    for (int i = 0; i < maxAnn; i++) {
      final inst = steps[i]['instruction'] as String? ?? '';
      final dist = (steps[i]['distance'] as num?)?.toDouble() ?? 0;
      if (inst.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 1500));
        await announceInstruction(
          instruction: inst,
          distance: dist,
          force: true,
        );
      }
    }
  }

  void resetCache() {
    _spokenInstructions.clear();
    _lastInstruction = null;
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  Future<void> pause() async {
    await _tts.pause();
  }

  Future<void> dispose() async {
    await stop();
  }

  Future<void> _speak(String text) async {
    if (_isMuted || text.isEmpty) return;
    try {
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> _playBeep() async {
    try {
      await _tts.setVolume(_volume * 0.6);
      await _tts.setSpeechRate(0.0);
      await _tts.speak('.');
      await Future.delayed(const Duration(milliseconds: 100));
      await _tts.setVolume(_volume);
      await _tts.setSpeechRate(_speechRate);
    } catch (_) {}
  }
}
