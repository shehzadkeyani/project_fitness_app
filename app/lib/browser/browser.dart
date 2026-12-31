/// What only the browser version needs. Ask `kIsWeb` before using any of it.
library;

export 'browser_none.dart' if (dart.library.js_interop) 'browser_web.dart';
