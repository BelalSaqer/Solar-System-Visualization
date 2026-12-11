import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/utils/number_format.dart';

void main() {
  test('groups thousands and leaves out an empty fraction', () {
    expect(formatNumber(88.0), '88');
    expect(formatNumber(365.25), '365.25');
    expect(formatNumber(4879), '4,879');
    expect(formatNumber(139822), '139,822');
    expect(formatNumber(1234567.5), '1,234,567.5');
    expect(formatNumber(-1000), '-1,000');
  });
}
