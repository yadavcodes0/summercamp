import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> printHtmlImpl(String fileName, String htmlContent) async {
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$fileName');
  await file.writeAsString(htmlContent);
  await Share.shareXFiles([XFile(file.path)], text: 'Kids Workshop Report');
}
