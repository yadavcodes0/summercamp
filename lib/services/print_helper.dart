import 'print_helper_stub.dart'
    if (dart.library.html) 'print_helper_web.dart'
    if (dart.library.io) 'print_helper_io.dart';

abstract class PrintHelper {
  static Future<void> printHtml(String fileName, String htmlContent) {
    return printHtmlImpl(fileName, htmlContent);
  }
}
