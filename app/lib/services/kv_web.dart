import 'dart:html' as html;

String? kvRead(String key) => html.window.localStorage['caphe.$key'];

void kvWrite(String key, String value) {
  html.window.localStorage['caphe.$key'] = value;
}

void kvRemove(String key) {
  html.window.localStorage.remove('caphe.$key');
}
