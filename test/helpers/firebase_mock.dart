import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake Firebase platform for test environment.
/// Required because Firebase.initializeApp() needs platform support.
class FakeFirebasePlatform extends FirebasePlatform {
  static const _defaultOptions = FirebaseOptions(
    apiKey: 'test-api-key',
    appId: '1:000:web:aaaa',
    messagingSenderId: '000',
    projectId: 'test-project',
  );

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return _FakeFirebaseApp(name, _defaultOptions);
  }

  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return _FakeFirebaseApp(
      name ?? defaultFirebaseAppName,
      options ?? _defaultOptions,
    );
  }

  @override
  List<FirebaseAppPlatform> get apps => [app()];
}

class _FakeFirebaseApp extends FirebaseAppPlatform {
  _FakeFirebaseApp(super.name, super.options);

  @override
  bool get isAutomaticDataCollectionEnabled => true;

  @override
  Future<void> delete() async {}

  @override
  Future<void> setAutomaticDataCollectionEnabled(bool enabled) async {}

  @override
  Future<void> setAutomaticResourceManagementEnabled(bool enabled) async {}
}

/// Setup fake Firebase for testing.
Future<void> initFirebaseForTest() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  FirebasePlatform.instance = FakeFirebasePlatform();
  await Firebase.initializeApp();
}
