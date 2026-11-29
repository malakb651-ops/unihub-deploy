import 'dart:async';
import 'dart:io';

/// Monitors external network reachability for the Windows kiosk.
class ConnectivityMonitor {
  ConnectivityMonitor({
    this.host = 'example.com',
    this.interval = const Duration(seconds: 15),
  });

  final String host;
  final Duration interval;

  Timer? _timer;
  bool _isOnline = true;
  bool _disposed = false;

  bool get isOnline => _isOnline;

  Future<bool> checkNow() async {
    if (_disposed) return _isOnline;

    try {
      final result = await InternetAddress.lookup(host)
          .timeout(const Duration(seconds: 3));

      _isOnline = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      _isOnline = false;
    }

    return _isOnline;
  }

  /// Performs an initial check, then checks periodically.
  Future<void> start(void Function(bool isOnline) onChanged) async {
    _timer?.cancel();

    final online = await checkNow();
    if (_disposed) return;

    onChanged(online);

    _timer = Timer.periodic(interval, (_) async {
      if (_disposed) return;

      final current = await checkNow();
      if (_disposed) return;

      onChanged(current);
    });
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }
}
