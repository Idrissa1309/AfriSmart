import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/core/utils/validators.dart';

void main() {
  group('Validators.identifier', () {
    test('accepte un email valide', () {
      expect(Validators.identifier('fatou@example.sn'), isNull);
    });

    test('accepte un téléphone avec indicatif', () {
      expect(Validators.identifier('+221 77 123 45 67'), isNull);
    });

    test('rejette une entrée vide', () {
      expect(Validators.identifier(''), isNotNull);
      expect(Validators.identifier('   '), isNotNull);
    });

    test('rejette un email mal formé', () {
      expect(Validators.identifier('fatou@exemple'), isNotNull);
    });

    test('rejette un téléphone trop court', () {
      expect(Validators.identifier('12345'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('accepte 8 caractères ou plus', () {
      expect(Validators.password('motdepasse'), isNull);
    });

    test('rejette moins de 8 caractères', () {
      expect(Validators.password('court12'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });
  });

  group('Validators.fullName', () {
    test('accepte un nom de 2 caractères ou plus', () {
      expect(Validators.fullName('Fatou Ndiaye'), isNull);
    });

    test('rejette un nom trop court', () {
      expect(Validators.fullName('F'), isNotNull);
    });
  });
}
