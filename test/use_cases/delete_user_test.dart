import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/repository/user_repository.dart';
import 'package:usercreation_app/domain/uses_cases/delete_user.dart';

import 'delete_user_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late DeleteUser deleteUser;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    deleteUser = DeleteUser(mockRepository);
  });

  test('calls repository.deleteUser with correct userId', () async {
    when(mockRepository.deleteUser(any))
        .thenAnswer((_) async => {});

    await deleteUser.call('user123');

    verify(mockRepository.deleteUser('user123')).called(1);
  });

  test('throws exception when repository throws', () async {
    when(mockRepository.deleteUser(any))
        .thenThrow(Exception('Repository error'));

    expect(
      () => deleteUser.call('user123'),
      throwsA(isA<Exception>()),
    );
  });
}
