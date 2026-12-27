import 'package:dropp/utils/telephone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('operateurProbable', () {
    test('préfixes MTN', () {
      for (final n in [
        '+237670000001',
        '+237650000001',
        '+237654000001',
        '+237680000001',
        '+237684000001',
      ]) {
        expect(operateurProbable(n), 'mtn', reason: n);
      }
    });

    test('préfixes Orange', () {
      for (final n in [
        '+237690000001',
        '+237655000001',
        '+237659000001',
        '+237686000001',
        '+237689000001',
      ]) {
        expect(operateurProbable(n), 'orange', reason: n);
      }
    });

    test('inconnu : fixe, 685 ou numéro étranger', () {
      expect(operateurProbable('+237233000001'), isNull);
      expect(operateurProbable('+237685000001'), isNull);
      expect(operateurProbable('+33655570576'), isNull);
    });
  });
}
