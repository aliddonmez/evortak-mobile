import 'package:flutter/material.dart';

/// Presentation of startup state. The SDK dependency is provided at composition.
class FirebaseStartup extends StatefulWidget {
  const FirebaseStartup({
    super.key,
    required this.initialize,
    this.child,
    this.builder,
  });
  final Future<void> Function() initialize;
  final Widget? child;
  final Widget Function(bool firebaseAvailable)? builder;

  @override
  State<FirebaseStartup> createState() => _FirebaseStartupState();
}

class _FirebaseStartupState extends State<FirebaseStartup> {
  bool _ready = false;
  bool _firebaseAvailable = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _failed = false);
    try {
      await widget.initialize();
      if (mounted) {
        setState(() {
          _firebaseAvailable = true;
          _ready = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return widget.builder?.call(_firebaseAvailable) ?? widget.child!;
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.light, useMaterial3: false),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: false),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _failed
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Hesap hizmeti başlatılamadı.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kişisel kayıtların bu cihazda korunuyor. Yeniden deneyebilir veya kişisel listelerine devam edebilirsin.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: _start,
                          child: const Text('Yeniden dene'),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _ready = true),
                          child: const Text('Kişisel listelerle devam et'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Uygulama hazırlanıyor',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
