// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

String? kvRead(String key) => html.window.localStorage['caphe.$key'];

void kvWrite(String key, String value) {
  html.window.localStorage['caphe.$key'] = value;
}

void kvRemove(String key) {
  html.window.localStorage.remove('caphe.$key');
}
