import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import 'data/auth_repository.dart';

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => LocalAuthRepository(ref.watch(sharedPrefsProvider)));
