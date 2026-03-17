import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Wraps the root widget and listens for incoming deep links.
///
/// Kite Connect OAuth redirects to:
///   kiteportfolio://callback?request_token=XXXX&action=login&status=success
///
/// This widget catches that URI on both cold-start and warm-start
/// and forwards it to /auth/callback so [AuthCallbackScreen] can
/// exchange the request_token for an access_token.
class AppLinksHandler extends StatefulWidget {
  final Widget child;
  const AppLinksHandler({super.key, required this.child});

  @override
  State<AppLinksHandler> createState() => _AppLinksHandlerState();
}

class _AppLinksHandlerState extends State<AppLinksHandler> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _sub;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _init();
  }

  Future<void> _init() async {
    // Cold-start: app launched via deep link
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) _handleUri(initialUri);
    } catch (_) {}

    // Warm-start: app already running, new deep link arrives
    _sub = _appLinks.uriLinkStream.listen(
      _handleUri,
      onError: (_) {},
    );
  }

  void _handleUri(Uri uri) {
    if (uri.scheme == 'kiteportfolio' && uri.host == 'callback') {
      final requestToken = uri.queryParameters['request_token'];
      final status       = uri.queryParameters['status'];
      if (requestToken != null && status == 'success') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go('/auth/callback?request_token=$requestToken');
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
