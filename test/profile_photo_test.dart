import 'dart:async';
import 'dart:io';

import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/get_profile_picture_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/reset_password_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/upload_profile_usecases.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/profile_view.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/citizenship_stub.dart';

class _Repository implements IAuthRepository {
  // Lazy so it is created inside the widget test's fake-async zone.
  late Completer<Either<Failure, bool>> pending = Completer();
  final paths = <String>[];
  String? savedUrl;
  Either<Failure, bool> resetResult = const Right(true);

  @override
  Future<Either<Failure, String?>> getProfilePicture() async => Right(savedUrl);

  @override
  Future<Either<Failure, bool>> resetPassword({
    required String currentPassword,
    required String password,
  }) async => resetResult;

  @override
  Future<Either<Failure, bool>> uploadProfilePicture({
    required String profileUrl,
  }) {
    paths.add(profileUrl);
    return pending.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends ImagePicker {
  XFile? file;
  bool fail = false;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    if (fail) throw Exception('denied');
    return file;
  }
}

void main() {
  late _Picker picker;
  late _Repository repository;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'user_name': 'Employee'});
    final prefs = await SharedPreferences.getInstance();
    repository = _Repository();
    picker = _Picker();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        getCitizenshipUsecaseProvider.overrideWithValue(
          StubGetCitizenshipUsecase(),
        ),
        getProfilePictureUsecaseProvider.overrideWithValue(
          GetProfilePictureUsecase(authRepository: repository),
        ),
        resetPasswordUserUseCaseProvider.overrideWithValue(
          ResetPasswordUsecase(authRepository: repository),
        ),
        imagePickerProvider.overrideWithValue(picker),
        uploadProfilePictureUsecaseProvider.overrideWithValue(
          UploadProfilePictureUsecase(authRepository: repository),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(authSessionProvider.notifier).markLoggedIn();
  });

  test('cancelling the picker uploads nothing', () async {
    await container
        .read(authViewModelProvider.notifier)
        .pickProfilePicture(ImageSource.gallery);
    expect(repository.paths, isEmpty);
    expect(container.read(authViewModelProvider).errorMessage, isNull);
  });

  test('reports a picker failure without uploading', () async {
    picker.fail = true;
    await container
        .read(authViewModelProvider.notifier)
        .pickProfilePicture(ImageSource.camera);
    expect(repository.paths, isEmpty);
    expect(
      container.read(authViewModelProvider).errorMessage,
      'Could not access the photo. Check permissions.',
    );
  });

  test('keeps the photo after a successful upload', () async {
    final viewModel = container.read(authViewModelProvider.notifier);
    final upload = viewModel.uploadProfilePicture('photo.jpg');
    expect(container.read(authViewModelProvider).isUploadingPhoto, isTrue);
    await viewModel.uploadProfilePicture('second.jpg');

    repository.pending.complete(const Right(true));
    await upload;
    expect(repository.paths, ['photo.jpg']);
    final state = container.read(authViewModelProvider);
    expect(state.isUploadingPhoto, isFalse);
    expect(state.profilePhotoPath, 'photo.jpg');
  });

  test('a session that expires mid-upload does not keep the photo', () async {
    final upload = container
        .read(authViewModelProvider.notifier)
        .uploadProfilePicture('photo.jpg');
    container.invalidate(authViewModelProvider);
    container.read(authViewModelProvider);
    repository.pending.complete(const Right(true));
    await upload;
    expect(container.read(authViewModelProvider).profilePhotoPath, isNull);
  });

  Future<void> pumpProfile(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: ProfileView())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('profile shows the photo saved on the server', (tester) async {
    repository.savedUrl = 'https://example.com/photo.jpg';
    await pumpProfile(tester);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(
      (avatar.foregroundImage! as NetworkImage).url,
      'https://example.com/photo.jpg',
    );
    expect(find.text('Change photo'), findsOneWidget);
    // Test HTTP requests fail, so this also covers an unreachable photo.
    expect(find.text('E'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('change password reports success only when it succeeds', (
    tester,
  ) async {
    repository.resetResult = const Left(
      ServerFailure(message: 'Current password is incorrect'),
    );
    await pumpProfile(tester);
    await tester.ensureVisible(find.text('Change password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'wrong123');
    await tester.enterText(fields.at(1), 'newpass123');
    await tester.enterText(fields.at(2), 'newpass123');
    await tester.ensureVisible(find.text('Update password'));
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();
    expect(find.text('Current password is incorrect'), findsOneWidget);
    expect(find.text('Password changed successfully.'), findsNothing);

    repository.resetResult = const Right(true);
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();
    expect(find.text('Update password'), findsNothing);
    expect(find.text('Password changed successfully.'), findsOneWidget);
  });

  testWidgets('profile shows progress, then the error or the photo', (
    tester,
  ) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: ProfileView())),
      ),
    );
    await tester.pump();
    final viewModel = container.read(authViewModelProvider.notifier);

    final failed = viewModel.uploadProfilePicture('photo.jpg');
    await tester.pump();
    expect(find.text('Uploading...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.pending.complete(
      const Left(ServerFailure(message: 'File too large (max 2 MB)')),
    );
    await failed;
    await tester.pump();
    expect(find.text('File too large (max 2 MB)'), findsOneWidget);
    expect(find.text('Add photo'), findsOneWidget);

    repository.pending = Completer()..complete(const Right(true));
    final path = File('assets/images/app_logo.png').absolute.path;
    picker.file = XFile(path);
    await tester.tap(find.text('Add photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    expect(repository.paths.last, path);
    expect(find.text('Profile photo updated.'), findsOneWidget);
    expect(find.text('Change photo'), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect((avatar.foregroundImage! as FileImage).file.path, path);
  });
}
