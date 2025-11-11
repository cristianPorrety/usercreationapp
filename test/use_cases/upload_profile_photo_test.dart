import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:usercreation_app/domain/repository/user_repository.dart';
import 'package:usercreation_app/domain/uses_cases/upload_profile_photo.dart';

import 'upload_profile_photo_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  late UploadProfilePhoto uploadProfilePhoto;
  late MockUserRepository mockRepository;

  setUp(() {
    mockRepository = MockUserRepository();
    uploadProfilePhoto = UploadProfilePhoto(mockRepository);
  });

  test('calls repository.uploadProfilePhoto with correct parameters', () async {
    const userId = 'user123';
    const filePath = '/path/to/photo.jpg';
    const photoUrl = 'https://example.com/photo.jpg';

    when(mockRepository.uploadProfilePhoto(userId, filePath))
        .thenAnswer((_) async => photoUrl);

    final result = await uploadProfilePhoto.call(userId, filePath);

    expect(result, photoUrl);
    verify(mockRepository.uploadProfilePhoto(userId, filePath))
        .called(1);
  });

  test('returns null when repository returns null', () async {
    when(mockRepository.uploadProfilePhoto(any, any))
        .thenAnswer((_) async => null);

    final result = await uploadProfilePhoto.call('user123', '/path/to/photo.jpg');

    expect(result, isNull);
  });

  test('throws exception when repository throws', () async {
    when(mockRepository.uploadProfilePhoto(any, any))
        .thenThrow(Exception('Repository error'));

    expect(
      () => uploadProfilePhoto.call('user123', '/path/to/photo.jpg'),
      throwsA(isA<Exception>()),
    );
  });
}
