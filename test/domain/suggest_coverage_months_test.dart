import 'package:flutter_test/flutter_test.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/suggest_coverage_months.dart';

void main() {
  const suggest = SuggestCoverageMonths();

  group('age bonus: +2 months for every full 5 years above 25', () {
    test('no bonus up to 29 years', () {
      expect(suggest.ageBonus(19), 0);
      expect(suggest.ageBonus(25), 0);
      expect(suggest.ageBonus(29), 0);
    });

    test('bonus grows every 5 years', () {
      expect(suggest.ageBonus(30), 2);
      expect(suggest.ageBonus(34), 2);
      expect(suggest.ageBonus(35), 4);
      expect(suggest.ageBonus(40), 6);
    });
  });

  test('suggestion = OJK minimum of the conditions + age bonus', () {
    // Arrange
    final conditions = {ProfileCondition.singleFixedIncome};

    // Act
    final suggestion = suggest(conditions: conditions, age: 31);

    // Assert
    expect(suggestion!.minimum, 3);
    expect(suggestion.ageBonus, 2);
    expect(suggestion.suggested, 5);
  });

  test('no condition selected gives no suggestion', () {
    expect(suggest(conditions: <ProfileCondition>{}, age: 40), isNull);
  });

  test('unknown age gives no bonus', () {
    final suggestion = suggest(conditions: {ProfileCondition.freelancer});
    expect(suggestion!.suggested, 6);
  });
}
