import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/providers/language_provider.dart';

void main() {
  test('WorkshopConstants includes all 10 branches with translations', () async {
    SharedPreferences.setMockInitialValues({});
    final lang = LanguageProvider();

    expect(
      WorkshopConstants.branches,
      containsAll([
        'Inderlok',
        'Tri Nagar',
        'Ashok Vihar',
        'Lawrence Road',
        'Nehru Nagar',
        'Azad Colony',
        'Pitampura',
        'Shakurpur',
        'Rani Bagh',
        'Shalimar Bagh',
      ]),
    );
    expect(WorkshopConstants.branches.first, 'Shalimar Bagh');
    expect(WorkshopConstants.branches.length, 10);

    await lang.setLanguage('en');
    expect(lang.t('location'), 'Sant Nirankari Satsang Bhawan, Shalimar Bagh');
    for (final branch in WorkshopConstants.branches) {
      expect(lang.t('branch_$branch'), branch);
    }

    await lang.setLanguage('hi');
    expect(lang.t('location'), 'संत निरंकारी सत्संग भवन, शालीमार बाग');
    for (final branch in WorkshopConstants.branches) {
      final key = 'branch_$branch';
      expect(lang.t(key), isNot(key));
      expect(lang.t(key), isNot(branch));
    }
  });

  test('WorkshopConstants maps all 6 age groups (5-16)', () {
    expect(WorkshopConstants.minChildAge, 5);
    expect(WorkshopConstants.maxChildAge, 16);
    expect(WorkshopConstants.ageGroups.length, 6);

    expect(WorkshopConstants.ageGroupFor(5)?.label, '5–6');
    expect(WorkshopConstants.ageGroupFor(6)?.label, '5–6');
    expect(WorkshopConstants.ageGroupFor(7)?.label, '7–8');
    expect(WorkshopConstants.ageGroupFor(8)?.label, '7–8');
    expect(WorkshopConstants.ageGroupFor(9)?.label, '9–10');
    expect(WorkshopConstants.ageGroupFor(10)?.label, '9–10');
    expect(WorkshopConstants.ageGroupFor(11)?.label, '11–12');
    expect(WorkshopConstants.ageGroupFor(12)?.label, '11–12');
    expect(WorkshopConstants.ageGroupFor(13)?.label, '13–14');
    expect(WorkshopConstants.ageGroupFor(14)?.label, '13–14');
    expect(WorkshopConstants.ageGroupFor(15)?.label, '15–16');
    expect(WorkshopConstants.ageGroupFor(16)?.label, '15–16');

    expect(WorkshopConstants.ageGroupFor(4), isNull);
    expect(WorkshopConstants.ageGroupFor(17), isNull);
  });
}
