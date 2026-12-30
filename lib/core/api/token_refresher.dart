import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:smartcare/core/token_storage.dart';

/// Single owner of token refresh: a timer renews the access token before it
/// expires, and again when the app returns to the foreground.
class TokenRefresher with WidgetsBindingObserver {
  TokenRefresher(this.dio, {required this.onExpired, this.onRefreshed}) {
    // Several Dio clients exist; only the first one runs the schedule.
    if (_timer != null) return;
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => refreshIfNeeded());
  }

  final Dio dio;
  final VoidCallback onExpired;
  final void Function(String token)? onRefreshed;
  final _storage = TokenStorage();
  static Timer? _timer;
  static Future<String?>? _inFlight;

  Future<void> refreshIfNeeded() async {
    if (await _storage.getRefreshToken() == null) return; // signed out
    if (await _storage.isAccessTokenExpired(buffer: const Duration(minutes: 2))) {
      await refresh();
    }
  }

  /// Concurrent callers share one request. Returns null on failure.
  Future<String?> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<String?> _refresh() async {
    final token = await _storage.getRefreshToken();
    if (token == null) return null;
    if (await _storage.isRefreshTokenExpired()) return _expire();
    try {
      final response = await dio.post('/api/auth/refresh-token', data: {
        'accessToken': await _storage.getAccessToken(),
        'refreshToken': token,
      });
      if (response.data['succeeded'] != true) return _expire();
      final data = response.data['data'];
      await _storage.saveTokens(
        access: data['accessToken'],
        refresh: data['refreshToken'],
        accessExpires: data['accessTokenExpiresAt'],
        refreshExpires: data['refreshTokenExpiresAt'],
      );
      onRefreshed?.call(data['accessToken']);
      return data['accessToken'];
    } on DioException catch (e) {
      // Offline or server error: keep the session and retry later.
      final code = e.response?.statusCode;
      return code == 400 || code == 401 ? _expire() : null;
    }
  }

  Future<String?> _expire() async {
    await _storage.clear();
    onExpired();
    return null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshIfNeeded();
  }
}
