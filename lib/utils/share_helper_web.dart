import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject? get _navigator;

Future<bool> shareLinkNative({
  required String title,
  required String text,
  required String url,
}) async {
  try {
    final nav = _navigator;
    if (nav == null || !nav.has('share')) return false;
    final data = JSObject()
      ..['title'] = title.toJS
      ..['text'] = text.toJS
      ..['url'] = url.toJS;
    final promise = nav.callMethod<JSPromise<JSAny?>>('share'.toJS, data);
    await promise.toDart;
    return true;
  } catch (e) {
    if (e.toString().contains('AbortError')) {
      return true;
    }
    return false;
  }
}
