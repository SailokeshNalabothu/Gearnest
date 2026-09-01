// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<bool> requestWebNotificationPermission() async {
  try {
    if (html.Notification.permission != 'granted') {
      final res = await html.Notification.requestPermission();
      return res == 'granted';
    }
    return true;
  } catch (_) {
    return false;
  }
}

void showWebNotification(String title, String body) {
  try {
    if (html.Notification.permission == 'granted') {
      html.Notification(
        title,
        body: body,
        icon: '/icons/Icon-192.png',
      );
    }
  } catch (_) {}
}
