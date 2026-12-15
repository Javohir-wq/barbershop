import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

class AppConnectivity {
  /// Checks the network interface and then a real DNS lookup.
  static Future<bool> hasInternet() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.isEmpty || results.contains(ConnectivityResult.none)) {
        return false;
      }
      final lookup = await InternetAddress.lookup('one.one.one.one')
          .timeout(const Duration(seconds: 3));
      return lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
