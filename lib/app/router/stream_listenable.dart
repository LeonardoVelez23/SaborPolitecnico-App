import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapta un `Stream` a `Listenable` para `GoRouter.refreshListenable`.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
