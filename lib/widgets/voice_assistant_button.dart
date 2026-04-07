import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../providers/app_state.dart';
import '../services/nlp_service.dart';
import '../services/tts_service.dart';

class VoiceAssistantButton extends StatefulWidget {
  const VoiceAssistantButton({super.key});

  @override
  State<VoiceAssistantButton> createState() => _VoiceAssistantButtonState();
}

class _VoiceAssistantButtonState extends State<VoiceAssistantButton> with SingleTickerProviderStateMixin {
  late stt.SpeechToText _speech;
  late AnimationController _animationController;
  late Animation<double> _curvedAnimation;
  late TTSService _tts;
  bool _isListening = false;
  bool _isProcessing = false;
  bool _isStoppedManually = false; // Guard against race conditions
  String _text = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = TTSService();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _curvedAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _startAnimation() {
    _animationController.repeat(reverse: true);
  }

  void _stopAnimation() {
    _animationController.stop();
    _animationController.reset();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _listen() async {
    if (_isProcessing) return; // Block taps while processing

    if (!_isListening) {
      // --- START LISTENING ---
      _isStoppedManually = false;
      
      try {
        bool available = await _speech.initialize(
          onStatus: (status) {
            print('VoiceAssistant: Status -> $status');
            // Only auto-process if speech stopped on its own (not manually)
            if (status == 'notListening' && _isListening && !_isProcessing && !_isStoppedManually) {
              // Small delay to let final results come through
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted && !_isProcessing) {
                  setState(() => _isListening = false);
                  _stopAnimation();
                  _processCommand();
                }
              });
            }
          },
          onError: (error) {
            print('VoiceAssistant: Speech error -> $error');
            if (mounted) {
              _stopAnimation();
              setState(() {
                _isListening = false;
                _isProcessing = false;
              });
              _showError('Speech error: ${error.errorMsg}');
            }
          },
        );

        if (!available) {
          _showError(kIsWeb 
              ? 'Speech recognition may require a native app. Try on Android.' 
              : 'Speech recognition is not available on this device.');
          return;
        }

        if (!mounted) return;
        setState(() {
          _isListening = true;
          _isProcessing = false;
          _text = '';
        });
        _startAnimation();

        _speech.listen(
          onResult: (val) {
            if (mounted) {
              setState(() {
                _text = val.recognizedWords;
              });
            }
          },
          listenFor: const Duration(seconds: 120),
          pauseFor: const Duration(seconds: 10),
          partialResults: true,
          localeId: Provider.of<AppState>(context, listen: false).isHindi ? 'hi-IN' : 'en-US',
        );
      } catch (e) {
        print('VoiceAssistant: Init failed -> $e');
        _stopAnimation();
        if (mounted) {
          setState(() {
            _isListening = false;
            _isProcessing = false;
          });
          _showError('Could not start voice recognition: $e');
        }
      }
    } else {
      // --- STOP LISTENING (manual) ---
      _isStoppedManually = true;
      _stopAnimation();
      setState(() => _isListening = false);
      _speech.stop();
      _processCommand();
    }
  }

  void _processCommand() async {
    if (_text.trim().isEmpty || _text.trim().length < 3) {
      // Too short, likely a false trigger
      print('VoiceAssistant: Text too short to process: "$_text"');
      return;
    }

    print('VoiceAssistant: Processing command -> "$_text"');

    if (mounted) setState(() => _isProcessing = true);
    _stopAnimation();

    final appState = Provider.of<AppState>(context, listen: false);
    final apiKey = appState.geminiApiKey;
    
    Map<String, dynamic>? result;

    // 1. Prioritize LLM if key is available
    if (apiKey != null && apiKey.isNotEmpty) {
      try {
        final llmNLP = LLMNLPService(apiKey);
        result = await llmNLP.parse(_text, isHindi: appState.isHindi);
      } catch (e) {
        print('VoiceAssistant: Gemini failed. Error: $e');
      }
    }

    // 2. Fallback to Local Parser if LLM failed or no key
    if (result == null) {
      try {
        final localNLP = LocalNLPService();
        result = await localNLP.parse(_text, isHindi: appState.isHindi);
      } catch (e) {
        print('VoiceAssistant: Local Parse failed. Error: $e');
      }
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (result != null) {
      final confirmation = result['response'] ?? (appState.isHindi ? 'कार्य पूरा हुआ' : 'Task completed');
      try {
        appState.processVoiceCommand(result);
        _tts.speak(confirmation, appState.isHindi);
        
        final isAI = result.containsKey('isAI') && result['isAI'] == true;
        
        if (mounted) {
          _showStatusCard(
            confirmation, 
            isError: false, 
            isAI: isAI
          );
        }
      } catch (e) {
        if (mounted) _showStatusCard('System Error: $e', isError: true);
      }
    } else {
      final errorMsg = appState.isHindi 
          ? 'माफ़ कीजिये, मैं समझ नहीं पाया' 
          : "Sorry, I didn't catch that";
      _tts.speak(errorMsg, appState.isHindi);
      if (mounted) {
        _showStatusCard(errorMsg, isError: true);
      }
    }
  }

  void _showStatusCard(String message, {bool isError = false, bool isAI = false}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.translate(
          offset: Offset(0, 100 * (1 - anim1.value)),
          child: Opacity(
            opacity: anim1.value,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 50, left: 20, right: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isError ? Colors.red : Colors.green).withOpacity(0.3), 
                      blurRadius: 20, 
                      spreadRadius: 5
                    )
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isAI)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.auto_awesome, color: Colors.purple, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                "Gemini AI",
                                style: TextStyle(color: Colors.purple.shade700, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          Icon(
                            isError ? Icons.error_outline : Icons.check_circle, 
                            color: isError ? Colors.red : Colors.green, 
                            size: 30
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              message,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    // Auto-close after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).maybePop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (_isProcessing)
          const Positioned(
            bottom: 80,
            child: CircularProgressIndicator(),
          ),
        if (_isListening && _text.isNotEmpty)
          Positioned(
            bottom: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _text,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        AnimatedBuilder(
          animation: _curvedAnimation,
          builder: (context, child) {
            final scale = _isListening ? (1.0 + (_curvedAnimation.value * 0.15)) : 1.0;
            return Transform.scale(
              scale: scale,
              child: FloatingActionButton(
                heroTag: 'voice_assistant_fab',
                onPressed: _isProcessing ? null : _listen,
                backgroundColor: _isProcessing 
                    ? Colors.grey 
                    : (_isListening ? Colors.red : Colors.blue),
                child: _isProcessing 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Icon(_isListening ? Icons.mic : Icons.mic_none, size: 30),
              ),
            );
          },
        ),
      ],
    );
  }
}
