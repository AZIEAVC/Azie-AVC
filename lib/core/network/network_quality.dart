import 'package:connectivity_plus/connectivity_plus.dart';

/// Represents current connection quality levels for adaptive audiovisual fallback.
enum ConnectionQuality {
  optimal,
  constrained,
  offline,
}

extension ConnectionQualityLabel on ConnectionQuality {
  String get label {
    switch (this) {
      case ConnectionQuality.optimal:
        return 'Optimal (HD Audio/Video)';
      case ConnectionQuality.constrained:
        return 'Low Bandwidth (Audio-First Fallback)';
      case ConnectionQuality.offline:
        return 'Offline (Local Queue Active)';
    }
  }
}

/// Evaluates device connectivity and maps it to Azie-AVC quality tiers.
class NetworkQualityService {
  final Connectivity _connectivity;

  NetworkQualityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  Future<ConnectionQuality> checkQuality() async {
    final results = await _connectivity.checkConnectivity();
    return mapResultsToQuality(results);
  }

  Stream<ConnectionQuality> get onQualityChanged {
    return _connectivity.onConnectivityChanged.map(mapResultsToQuality);
  }

  ConnectionQuality mapResultsToQuality(List<ConnectivityResult> results) {
    if (results.isEmpty || results.contains(ConnectivityResult.none)) {
      return ConnectionQuality.offline;
    }
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return ConnectionQuality.optimal;
    }
    // Mobile data, VPN, or other variable links start in adaptive constrained mode.
    return ConnectionQuality.constrained;
  }
}
