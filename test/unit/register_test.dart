import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cashi_finance_app/data/repository/auth_repository.dart';
import '../mocks.dart';

void main() {
  late MockAuthApi api;
  late MockStorage storage;
  late AuthRepository repo;

  setUp(() {
    api = MockAuthApi();
    storage = MockStorage();
    repo = AuthRepository(api: api, storage: storage);
  });

  test("Register berhasil mengembalikan pesan success", () async {
    when(
      () => api.register("Pace", "Pace@example.com", "123456"),
    ).thenAnswer((_) async => {"message": "Registrasi berhasil"});

    final message = await repo.register("Pace", "Pace@example.com", "123456");

    expect(message, "Registrasi berhasil");
    verify(() => api.register("Pace", "Pace@example.com", "123456")).called(1);
  });
}
