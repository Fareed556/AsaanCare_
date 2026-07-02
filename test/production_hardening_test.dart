import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asaancare/models/user_profile.dart';
import 'package:asaancare/repositories/local_health_repository.dart';
import 'package:asaancare/services/user_profile_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local health repository tolerates corrupt water and activity data',
      () async {
    final today = DateTime.now();
    final key =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    SharedPreferences.setMockInitialValues({
      'health_water_days': jsonEncode({
        key: {
          'date': 'not-a-date',
          'glassesConsumed': '3',
          'dailyGoalGlasses': 500,
        },
      }),
      'health_activity_entries': jsonEncode([
        {
          'id': 42,
          'date': key,
          'type': 'walk',
          'durationMinutes': '15',
        }
      ]),
    });

    final prefs = await SharedPreferences.getInstance();
    final repository = LocalHealthRepository(prefs: prefs);

    final water = await repository.getWaterForDate(today);
    expect(water.glassesConsumed, 3);
    expect(water.dailyGoalGlasses, 24);

    final score = await repository.calculateHealthScore(today);
    expect(score, inInclusiveRange(0, 100));
  });

  test('user profile store persists and notifies profile updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = UserProfileStore.instance;
    await store.load(prefs: prefs);
    await store.clearActiveProfile();

    final notifications = <UserProfile?>[];
    void listener() => notifications.add(store.profile.value);
    store.profile.addListener(listener);
    addTearDown(() => store.profile.removeListener(listener));

    await store.save(
      const UserProfile(
        id: 'user-1',
        name: 'Initial User',
        email: 'initial@example.com',
        phone: '3000000000',
        avatarUrl: 'https://example.com/avatar.jpg',
      ),
    );
    await store.updateProfile(
      name: 'Updated User',
      email: 'updated@example.com',
      phone: '3111111111',
    );

    expect(store.profile.value?.name, 'Updated User');
    expect(store.profile.value?.email, 'updated@example.com');
    expect(notifications.length, greaterThanOrEqualTo(2));
  });
}
