import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _inner = http.Client();
  GoogleAuthClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }
}

class DriveUtils {
  static final _scopes = [drive.DriveApi.driveFileScope];

  static Future<drive.DriveApi> signInToDrive() async {
    final googleSignIn = GoogleSignIn.standard(scopes: _scopes);
    final account = await googleSignIn.signIn();
    if (account == null) throw ('Sign-in aborted');
    final headers = await account.authHeaders;
    return drive.DriveApi(GoogleAuthClient(headers));
  }

  static Future<drive.File> uploadFile(drive.DriveApi api, File file, {String? parentId}) async {
    final driveFile = drive.File();
    driveFile.name = p.basename(file.path);
    if (parentId != null) driveFile.parents = [parentId];
    final media = drive.Media(file.openRead(), await file.length());
    return await api.files.create(driveFile, uploadMedia: media);
  }
}
