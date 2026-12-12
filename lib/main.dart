import 'dart:io';
import 'package:gal/gal.dart';
import 'package:flutter/material.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'homepage.dart';
import 'package:flutter/services.dart';

const channel = MethodChannel('downloader_bridge');

Future<String?> saveVideo(String tempPath, {String? webName}) async {
  final file = File(tempPath);

  if (Platform.isAndroid || Platform.isIOS) {
    if (!await Gal.hasAccess(toAlbum: true)) {
      await Gal.requestAccess(toAlbum: true);
    }
    await Gal.putVideo(tempPath, album: 'SocialDownloader');
    await file.delete();
    return 'Saved to Gallery';
  }
  
  return 'Saved to $tempPath';
}

Future<String?> saveAudio(String tempPath) async {
  final file = File(tempPath);

  if (Platform.isAndroid) {
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = 'SocialDownloader';
    await MediaStore().saveFile(
      tempFilePath: tempPath,
      dirType: DirType.audio,
      dirName: DirName.music,
    );
    if (await file.exists()) {
      await file.delete();
    }
    return 'Saved to Music/SocialDownloader';
  }
  if (Platform.isIOS) {
    final docs = await getApplicationDocumentsDirectory();
    final dest = p.join(docs.path, p.basename(tempPath));
    await file.copy(dest);
    await file.delete();
    return 'Saved. Open Files > On My iPhone > SocialDownloader';
  }
  return 'Saved to $tempPath';
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Downloader',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}