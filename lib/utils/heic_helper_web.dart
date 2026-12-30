import 'dart:js_interop';
import 'dart:typed_data';

@JS('kovaConvertHeicToJpeg')
external JSPromise<JSUint8Array> _kovaConvertHeicToJpeg(JSUint8Array bytes);

Future<Uint8List?> convertHeicToJpegWeb(Uint8List bytes) async {
  try {
    final jsRes = await _kovaConvertHeicToJpeg(bytes.toJS).toDart;
    return jsRes.toDart;
  } catch (_) {
    return null;
  }
}
