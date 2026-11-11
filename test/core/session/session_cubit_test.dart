import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/core/session/session_cubit.dart';
import 'package:sabor_politecnico/core/session/token_storage.dart';

import '../../helpers/fake_token_storage.dart';

class _BrokenTokenStorage implements TokenStorage {
  @override
  Future<String?> read() => throw Exception('almacenamiento corrupto');

  @override
  Future<void> save(String token) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  test('empieza en unknown', () {
    expect(SessionCubit(FakeTokenStorage()).state, SessionStatus.unknown);
  });

  blocTest<SessionCubit, SessionStatus>(
    'restore sin token emite unauthenticated',
    build: () => SessionCubit(FakeTokenStorage()),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.unauthenticated],
  );

  blocTest<SessionCubit, SessionStatus>(
    'restore con token emite authenticated',
    build: () => SessionCubit(FakeTokenStorage('jwt')),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.authenticated],
  );

  blocTest<SessionCubit, SessionStatus>(
    'restore con almacenamiento roto emite unauthenticated',
    build: () => SessionCubit(_BrokenTokenStorage()),
    act: (cubit) => cubit.restore(),
    expect: () => [SessionStatus.unauthenticated],
  );

  final storage = FakeTokenStorage();
  blocTest<SessionCubit, SessionStatus>(
    'start guarda el token y end lo borra',
    build: () => SessionCubit(storage),
    act: (cubit) async {
      await cubit.start('jwt');
      expect(storage.token, 'jwt');
      await cubit.end();
    },
    expect: () => [SessionStatus.authenticated, SessionStatus.unauthenticated],
    verify: (_) => expect(storage.token, isNull),
  );
}
