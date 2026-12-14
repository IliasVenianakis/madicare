import 'package:connectivity_plus/connectivity_plus.dart';

/// Returns true when the device has a network interface that can reach
/// the internet (mobile, wifi, ethernet or vpn).
Future<bool> isOnline() async {
  try {
    final result = await Connectivity().checkConnectivity();
    return result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet ||
        result == ConnectivityResult.vpn;
  } catch (_) {
    return false;
  }
}
