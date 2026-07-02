import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/dev_auth_credentials.dart';
import '../constants/app_image_assets.dart';
import '../models/user_profile.dart';
import 'auth_service.dart';

class UserProfileStore {
  UserProfileStore._();

  static final UserProfileStore instance = UserProfileStore._();

  static const _kActiveProfile = 'active_user_profile';

  final ValueNotifier<UserProfile?> profile = ValueNotifier<UserProfile?>(null);

  SharedPreferences? _prefs;

  Future<void> load({SharedPreferences? prefs}) async {
    _prefs = prefs ?? _prefs ?? await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kActiveProfile);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        profile.value = UserProfile.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      await _prefs!.remove(_kActiveProfile);
      profile.value = null;
    }
  }

  Future<void> save(UserProfile next) async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    profile.value = next;
    await prefs.setString(_kActiveProfile, jsonEncode(next.toJson()));
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? avatarUrl,
    String? gender,
    DateTime? dateOfBirth,
  }) async {
    final current = profile.value;
    final next = (current ??
            UserProfile(
              id: UserProfile.idFor(email: email, phone: phone),
              name: name,
              email: email,
              phone: phone,
              avatarUrl: avatarUrl ?? AppImageAssets.patientAvatarFor(name),
            ))
        .copyWith(
      id: UserProfile.idFor(email: email, phone: phone),
      name: name,
      email: email,
      phone: phone,
      avatarUrl: avatarUrl ??
          current?.avatarUrl ??
          AppImageAssets.patientAvatarFor(name),
      gender: gender,
      dateOfBirth: dateOfBirth,
    );
    await save(next);
  }

  Future<void> seedFromRegistration(AuthService auth) async {
    final email = auth.registeredEmail ?? '';
    final phone = auth.registeredPhone ?? '';
    await save(
      UserProfile(
        id: UserProfile.idFor(email: email, phone: phone),
        name: auth.registeredName ?? 'Patient',
        email: email,
        phone: phone,
        avatarUrl: AppImageAssets.patientAvatarFor(
          auth.registeredName ?? 'Patient',
        ),
        gender: auth.registeredGender,
        dateOfBirth: auth.registeredDateOfBirth,
      ),
    );
  }

  Future<void> ensureProfileForLogin(String identifier) async {
    final auth = AuthService.instance;
    final normalized = identifier.trim().toLowerCase();
    final current = profile.value;
    if (current != null &&
        (current.email.toLowerCase() == normalized ||
            current.phone == identifier.trim())) {
      return;
    }

    if (auth.registeredEmail?.toLowerCase() == normalized ||
        auth.registeredPhone == identifier.trim()) {
      await seedFromRegistration(auth);
      return;
    }

    if (normalized == DevAuthCredentials.testEmail) {
      await save(
        UserProfile(
          id: UserProfile.idFor(email: DevAuthCredentials.testEmail, phone: ''),
          name: 'Fareed Ahmed',
          email: DevAuthCredentials.testEmail,
          phone: '+92 3001234567',
          avatarUrl: AppImageAssets.patientAvatarFor('Fareed Ahmed'),
        ),
      );
    }
  }

  Future<void> clearActiveProfile() async {
    profile.value = null;
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.remove(_kActiveProfile);
  }
}
