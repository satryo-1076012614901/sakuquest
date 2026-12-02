import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/domain/use_cases/calculate_age.dart';

void main() {
  const calculateAge = CalculateAge();

  test('birthday already passed this year counts the full year', () {
    // Arrange
    final birthDate = DateTime(2000, 3, 10);
    final today = DateTime(2026, 12, 2);

    // Act
    final age = calculateAge(birthDate: birthDate, today: today);

    // Assert
    expect(age, 26);
  });

  test('birthday later this year is not counted yet', () {
    // Arrange
    final birthDate = DateTime(2000, 12, 20);
    final today = DateTime(2026, 12, 2);

    // Act
    final age = calculateAge(birthDate: birthDate, today: today);

    // Assert
    expect(age, 25);
  });

  test('birthday today counts the full year', () {
    // Arrange
    final birthDate = DateTime(2000, 12, 2);
    final today = DateTime(2026, 12, 2);

    // Act
    final age = calculateAge(birthDate: birthDate, today: today);

    // Assert
    expect(age, 26);
  });
}
