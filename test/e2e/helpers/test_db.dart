import 'package:bovara_multiplatform/core/database/app_database.dart';
import 'package:drift/native.dart';

/// Creates an in-memory database for testing.
AppDatabase createTestDb() => AppDatabase.forTesting(NativeDatabase.memory());
