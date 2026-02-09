import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  static Future<bool> requestSms() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }
}
