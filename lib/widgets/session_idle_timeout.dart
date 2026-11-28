import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SessionIdleTimeout extends StatefulWidget {
  const SessionIdleTimeout({
    super.key,
    required this.child,
    required this.onExpired,
  });

  final Widget child;
  final VoidCallback onExpired;

  @override
  State<SessionIdleTimeout> createState() => _SessionIdleTimeoutState();
}

class _SessionIdleTimeoutState extends State<SessionIdleTimeout>
    with WidgetsBindingObserver {
  static const _limit = Duration(minutes: 5);
  static const _warningBefore = Duration(minutes: 1);

  late final StreamSubscription<User?> _authSubscription;
  Timer? _timer;
  String? _uid;
  DateTime? _deadline;
  DateTime? _retryAfter;

  bool _signingOut = false;
  bool _showWarning = false;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted || user?.uid == _uid) return;

      _timer?.cancel();
      _uid = user?.uid;
      _retryAfter = null;
      _deadline = _uid == null ? null : DateTime.now().add(_limit);

      if (_showWarning) {
        setState(() {
          _showWarning = false;
          _remainingSeconds = 0;
        });
      }

      if (_uid != null) {
        _timer = Timer.periodic(
          const Duration(seconds: 1),
          (_) => _checkClock(),
        );
        _checkClock();
      }
    });
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      _onActivity();
    }
    return false;
  }

  void _onActivity() {
    final deadline = _deadline;

    if (deadline == null || _uid == null || _signingOut) {
      return;
    }

    // Una sesión cuyo plazo ya venció no se reactiva.
    if (!DateTime.now().isBefore(deadline)) {
      _checkClock();
      return;
    }

    _deadline = DateTime.now().add(_limit);
    _retryAfter = null;

    if (_showWarning) {
      setState(() {
        _showWarning = false;
        _remainingSeconds = 0;
      });
    }
  }

  void _checkClock() {
    final deadline = _deadline;

    if (!mounted || deadline == null || _uid == null) {
      return;
    }

    final remaining = deadline.difference(DateTime.now());

    if (remaining <= Duration.zero) {
      if (!_showWarning || _remainingSeconds != 0) {
        setState(() {
          _showWarning = true;
          _remainingSeconds = 0;
        });
      }

      unawaited(_expire());
      return;
    }

    if (remaining <= _warningBefore) {
      final seconds = (remaining.inMilliseconds + 999) ~/ 1000;

      if (!_showWarning || seconds != _remainingSeconds) {
        setState(() {
          _showWarning = true;
          _remainingSeconds = seconds;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkClock();
    }
  }

  Future<void> _expire() async {
    final uid = _uid;

    if (uid == null ||
        _signingOut ||
        FirebaseAuth.instance.currentUser?.uid != uid) {
      return;
    }

    if (_retryAfter != null && DateTime.now().isBefore(_retryAfter!)) {
      return;
    }

    _signingOut = true;

    try {
      await FirebaseAuth.instance.signOut();

      if (mounted && FirebaseAuth.instance.currentUser == null) {
        widget.onExpired();
      }
    } catch (error) {
      debugPrint(
        'Error al cerrar la sesión por inactividad: $error',
      );

      if (mounted && FirebaseAuth.instance.currentUser?.uid == uid) {
        _retryAfter = DateTime.now().add(
          const Duration(seconds: 5),
        );
      }
    } finally {
      _signingOut = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_authSubscription.cancel());
    HardwareKeyboard.instance.removeHandler(_onKey);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _warning() => SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Material(
                elevation: 8,
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE3AE42),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Color(0xFF005A91),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  liveRegion: true,
                                  child: const Text(
                                    'Tu sesión está por vencer',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _remainingSeconds > 0
                                      ? 'Se cerrará por inactividad en '
                                          '$_remainingSeconds segundos. '
                                          'Tocá la pantalla o realizá una '
                                          'acción para continuar.'
                                      : 'Cerrando la sesión por inactividad…',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _remainingSeconds > 0 ? _onActivity : null,
                          child: const Text('Continuar sesión'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _onActivity(),
        onPointerMove: (_) => _onActivity(),
        onPointerSignal: (_) => _onActivity(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_showWarning) _warning(),
          ],
        ),
      );
}
