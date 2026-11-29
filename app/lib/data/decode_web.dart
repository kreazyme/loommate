import 'dart:js_interop';

@JS('loomDecodePhoto')
external JSPromise<JSString?> _decode(JSString path);
Future<String?> decodePhoto(String path) async =>
    (await _decode(path.toJS).toDart)?.toDart;
