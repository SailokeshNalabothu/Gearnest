// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<bool> requestWebNotificationPermission() async {
  try {
    if (!html.Notification.supported) {
      return false;
    }
    if (html.Notification.permission == 'granted') {
      return true;
    }
    if (html.Notification.permission == 'denied') {
      return false;
    }
    final res = await html.Notification.requestPermission()
        .timeout(const Duration(seconds: 2), onTimeout: () => 'default');
    return res == 'granted';
  } catch (_) {
    return false;
  }
}

void showWebNotification(String title, String body) {
  try {
    if (html.Notification.supported &&
        html.Notification.permission == 'granted') {
      html.Notification(
        title,
        body: body,
        icon: '/icons/Icon-192.png',
      );
    }
  } catch (_) {}
}
