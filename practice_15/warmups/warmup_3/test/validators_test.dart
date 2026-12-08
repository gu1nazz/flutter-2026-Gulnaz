import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_3/validators.dart';

void main() {
  test('email: empty, invalid and valid', () {
    expect(validateEmail(''), 'Enter your email');
    expect(validateEmail('gulnaz@'), 'Not a valid email');
    expect(validateEmail('gulnaz@kbtu.kz'), isNull);
  });

  test('name: too short is an error, two letters is fine', () {
    expect(validateName(' a '), 'At least 2 characters');
    expect(validateName('Gu'), isNull);
  });
}
