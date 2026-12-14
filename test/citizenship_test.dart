import 'dart:async';
import 'dart:io';
import 'dart:ui' show instantiateImageCodec;

import 'package:attendance_flutter/core/api/api_client.dart';
import 'package:attendance_flutter/core/api/api_endpoints.dart';
import 'package:attendance_flutter/core/api/api_exception.dart';
import 'package:attendance_flutter/core/dependency_injection/dependency_injection.dart';
import 'package:attendance_flutter/core/error/failure.dart';
import 'package:attendance_flutter/features/auth/data/data_source/auth_data_source.dart';
import 'package:attendance_flutter/features/auth/domain/repository/auth_repository.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/get_profile_picture_usecase.dart';
import 'package:attendance_flutter/features/auth/domain/usecase/upload_profile_usecases.dart';
import 'package:attendance_flutter/features/dashboard/presentation/view/profile_view.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _url = 'https://example.com/private.jpg?signature=abc';
const _jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];

class _Repository implements IAuthRepository {
  int loads = 0;
  final uploads = <String>[];
  final deleted = <String>[];
  Either<Failure, String?> loadResult = const Right(null);
  Either<Failure, String?> uploadResult = const Right(_url);
  Completer<void>? pendingUpload;

  @override
  Future<Either<Failure, String?>> getProfilePicture() async =>
      const Right(null);

  @override
  Future<Either<Failure, String?>> getCitizenship() async {
    loads++;
    return loadResult;
  }

  @override
  Future<Either<Failure, String?>> uploadCitizenship({
    required String filePath,
  }) async {
    uploads.add(filePath);
    await pendingUpload?.future;
    return uploadResult;
  }

  @override
  Future<void> deleteCitizenshipPhoto(String filePath) async =>
      deleted.add(filePath);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends ImagePicker {
  String path = 'first.jpg';
  Object? error;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    if (error != null) throw error!;
    return XFile(path);
  }
}

void main() {
  late _Repository repository;
  late _Picker picker;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'user_name': 'Employee'});
    final prefs = await SharedPreferences.getInstance();
    repository = _Repository();
    picker = _Picker();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        imagePickerProvider.overrideWithValue(picker),
        getProfilePictureUsecaseProvider.overrideWithValue(
          GetProfilePictureUsecase(authRepository: repository),
        ),
        getCitizenshipUsecaseProvider.overrideWithValue(
          GetCitizenshipUsecase(authRepository: repository),
        ),
        uploadCitizenshipUsecaseProvider.overrideWithValue(
          UploadCitizenshipUsecase(authRepository: repository),
        ),
        deleteCitizenshipPhotoUsecaseProvider.overrideWithValue(
          DeleteCitizenshipPhotoUsecase(authRepository: repository),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(authSessionProvider.notifier).markLoggedIn();
  });

  Future<void> pumpProfile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: ProfileView())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choosePhoto(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
  }

  group('data source', () {
    late ApiClient api;
    late AuthDataSource dataSource;
    late Directory folder;
    RequestOptions? request;
    late Response<dynamic> Function(RequestOptions) respond;

    setUp(() {
      request = null;
      folder = Directory.systemTemp.createTempSync('citizenship_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      api = ApiClient();
      addTearDown(() => api.dio.close(force: true));
      api.dio.interceptors.clear();
      api.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            final response = respond(options);
            if (response.statusCode == 200) {
              handler.resolve(response);
            } else {
              handler.reject(
                DioException.badResponse(
                  statusCode: response.statusCode!,
                  requestOptions: options,
                  response: response,
                ),
              );
            }
          },
        ),
      );
      dataSource = AuthDataSource(apiClient: api);
    });

    File photo(String name, List<int> bytes) =>
        File('${folder.path}/$name')..writeAsBytesSync(bytes);

    Response<dynamic> success(RequestOptions options, String? url) => Response(
      requestOptions: options,
      statusCode: 200,
      data: <String, dynamic>{
        'success': true,
        'data': {'id': '7', 'citizenship_url': url},
      },
    );

    test('loads the link, or null without a document', () async {
      respond = (options) => success(options, _url);
      expect(await dataSource.getCitizenship(), _url);
      expect(request!.method, 'GET');
      expect(request!.path, '${ApiEndpoints.baseUrl}/users/citizenship');
      respond = (options) => success(options, null);
      expect(await dataSource.getCitizenship(), isNull);
    });

    test('uploads one file with the expected field and type', () async {
      respond = (options) => success(options, _url);
      // The compressed copy of a HEIC photo is a JPEG that keeps its old name.
      final file = photo('scaled_photo.heic', _jpeg);
      expect(await dataSource.uploadCitizenship(filePath: file.path), _url);
      expect(request!.method, 'POST');
      final form = request!.data as FormData;
      expect(form.fields, isEmpty);
      expect(form.files.single.key, 'citizenship');
      expect(form.files.single.value.filename, 'citizenship.jpg');
      expect(form.files.single.value.contentType.toString(), 'image/jpeg');
    });

    test('rejects unsupported and oversized images before sending', () async {
      respond = (options) => success(options, _url);
      final text = photo('notes.jpg', [1, 2, 3]);
      final large = photo('large.jpg', [
        ..._jpeg,
        ...List.filled(5 * 1024 * 1024, 0),
      ]);
      for (final file in [text, large]) {
        await expectLater(
          dataSource.uploadCitizenship(filePath: file.path),
          throwsA(isA<ApiException>()),
        );
      }
      expect(request, isNull);
    });

    test('server errors without a success flag keep their message', () async {
      respond = (options) => Response(
        requestOptions: options,
        statusCode: 413,
        data: <String, dynamic>{'message': 'File too large (max 5 MB)'},
      );
      final file = photo('photo.jpg', _jpeg);
      await expectLater(
        dataSource.uploadCitizenship(filePath: file.path),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'File too large (max 5 MB)')
              .having((e) => e.statusCode, 'statusCode', 413),
        ),
      );
    });

    test('deletes the compressed photo and the cached original', () async {
      final scaled = photo('scaled_id.jpg', _jpeg);
      final cache = Directory('${folder.path}/uuid')..createSync();
      final original = File('${cache.path}/id.jpg')..writeAsBytesSync(_jpeg);
      final other = File('${cache.path}/other.jpg')..writeAsBytesSync(_jpeg);
      await dataSource.deleteCitizenshipPhoto(scaled.path);
      expect(scaled.existsSync(), isFalse);
      expect(original.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
      await dataSource.deleteCitizenshipPhoto(scaled.path);
    });
  });

  testWidgets('shows a message when nothing is uploaded', (tester) async {
    await pumpProfile(tester);
    expect(find.text('Not uploaded yet'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Upload citizenship'), findsNothing);
  });

  testWidgets('an unavailable document gets a new link to try again', (
    tester,
  ) async {
    repository.loadResult = const Right(_url);
    await pumpProfile(tester);
    // Test HTTP requests fail, like an expired link.
    expect(find.text('The document could not be displayed.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repository.loads, 2);
  });

  testWidgets('a small thumbnail opens the document full screen', (
    tester,
  ) async {
    repository.loadResult = const Right(_url);
    await tester.runAsync(() async {
      final bytes = await File('assets/images/app_logo.png').readAsBytes();
      final codec = await instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      // Stands in for a download.
      imageCache.putIfAbsent(
        const NetworkImage(_url),
        () => OneFrameImageStreamCompleter(
          Future.value(ImageInfo(image: frame.image)),
        ),
      );
    });
    await pumpProfile(tester);
    final document = find.byWidgetPredicate(
      (w) => w is Image && w.image == const NetworkImage(_url),
    );
    expect(tester.getSize(document), const Size(72, 56));
    expect(find.text('Uploaded'), findsOneWidget);
    expect(find.text('Replace'), findsOneWidget);

    await tester.tap(document);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(tester.getSize(document).width, 400);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('Uploaded'), findsOneWidget);
    expect(repository.loads, 1);
  });

  testWidgets('a failed upload shows the server message and can be retried', (
    tester,
  ) async {
    await pumpProfile(tester);
    await choosePhoto(tester, 'Add');
    picker.path = 'second.jpg';
    await choosePhoto(tester, 'Change');
    expect(repository.deleted, ['first.jpg']);

    repository.uploadResult = const Left(
      ServerFailure(message: 'File too large (max 5 MB)'),
    );
    await tester.tap(find.text('Upload citizenship'));
    await tester.pumpAndSettle();
    expect(find.text('File too large (max 5 MB)'), findsOneWidget);
    expect(container.read(authViewModelProvider).citizenshipPath, 'second.jpg');

    repository.uploadResult = const Right(_url);
    repository.pendingUpload = Completer();
    await tester.tap(find.text('Upload citizenship'));
    await tester.pump();
    expect(find.text('Uploading...'), findsOneWidget);
    await container.read(authViewModelProvider.notifier).uploadCitizenship();
    expect(repository.uploads, ['second.jpg', 'second.jpg']);

    repository.pendingUpload!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Citizenship uploaded.'), findsOneWidget);
    expect(find.text('Replace'), findsOneWidget);
    expect(repository.deleted, ['first.jpg', 'second.jpg']);
  });

  testWidgets('explains a denied camera permission', (tester) async {
    await pumpProfile(tester);
    picker.error = PlatformException(code: 'camera_access_denied');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(
      find.text('Allow camera access in your device settings, then try again.'),
      findsOneWidget,
    );
  });

  testWidgets('leaving the page forgets the link and deletes the photo', (
    tester,
  ) async {
    repository.loadResult = const Right(_url);
    await pumpProfile(tester);
    await choosePhoto(tester, 'Replace');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    final state = container.read(authViewModelProvider);
    expect(state.citizenshipUrl, isNull);
    expect(state.citizenshipPath, isNull);
    expect(repository.deleted, ['first.jpg']);
  });
}
