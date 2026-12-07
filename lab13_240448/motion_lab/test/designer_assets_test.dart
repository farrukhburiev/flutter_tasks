import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

/// Checks that the Lottie file parses, without rendering it (no phone).
/// (Rive cannot be checked here: its importer needs the native runtime.)
void main() {
  test('Lottie like.json parses; duration = (op - ip) / fr', () async {
    final bytes = File('assets/lottie/like.json').readAsBytesSync();
    final composition = await LottieComposition.fromBytes(bytes);
    // fr = 25, ip = 0, op = 77  ->  3.08 s
    expect(composition.duration.inMilliseconds, 3080);
  });
}
