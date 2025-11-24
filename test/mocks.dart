import 'package:mocktail/mocktail.dart';
import 'package:cashi_finance_app/data/api/auth.dart';
import 'package:cashi_finance_app/core/services/storage.service.dart';
import 'package:cashi_finance_app/data/api/category.dart';
import 'package:cashi_finance_app/data/models/user_model.dart';
import 'package:cashi_finance_app/core/services/network_client.dart';

class MockAuthApi extends Mock implements AuthApi {}

class MockStorage extends Mock implements StorageService {}

class MockCategoryApi extends Mock implements CategoryApi {}

class MockNetworkClient extends Mock implements NetworkClient {}

class MockUserModel extends Mock implements UserModel {}
