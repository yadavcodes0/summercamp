// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:convert';

Future<void> printHtmlImpl(String fileName, String htmlContent) async {
  final bytes = utf8.encode(htmlContent);
  final blob = html.Blob([bytes], 'text/html');
  final url = html.Url.createObjectUrlFromBlob(blob);

  final opened = html.window.open(url, '_blank');
  // Fallback to download if browser popup blocker blocks opening a new tab.
  if (opened == null) {
    html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
  }
}
