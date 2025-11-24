import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:cashi_finance_app/data/models/user_model.dart';
import 'package:cashi_finance_app/data/repository/auth_repository.dart';
import '../mocks.dart';

class TestableAuthRepo extends AuthRepository {
  final MockCategoryApi mockCategoryApi;

  TestableAuthRepo({
    required super.api,
    required super.storage,
    required this.mockCategoryApi,
  });

  @override
  Future<UserModel> getUser() async {
    return MockUserModel();
  }

  @override
  Future<void> _fetchAndSaveCategories() async {
    // final categoriesJson = [
    //   {"id": 1, "name": "Food", "type": "expense"},
    // ];

    // when(
    //   () => mockCategoryApi.getAllCategory(),
    // ).thenAnswer((_) async => categoriesJson);

    // await storage.saveCategories([]);
  }
}

void main() {
  late MockAuthApi api;
  late MockStorage storage;
  late MockCategoryApi categoryApi;
  late AuthRepository repo;

  setUp(() {
    api = MockAuthApi();
    storage = MockStorage();
    categoryApi = MockCategoryApi();

    repo = TestableAuthRepo(
      api: api,
      storage: storage,
      mockCategoryApi: categoryApi,
    );
  });

  test("Login suskes harus mengembalikan UserModel", () async {
    when(
      () => api.login("test@example.com", "123456"),
    ).thenAnswer((_) async => {"access_token": "token_abc"});

    when(() => storage.saveToken("token_abc")).thenAnswer((_) async {});

    // when(() => storage.saveCategories(any())).thenAnswer((_) async {});

    final result = await repo.login("test@example.com", "123456");

    expect(result, isA<UserModel>());
    verify(() => api.login("test@example.com", "123456")).called(1);
    verify(() => storage.saveToken("token_abc")).called(1);
  });
}
