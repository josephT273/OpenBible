import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:openbible/utils/bible_versions.dart';

// Native-only imports
import 'package:openbible/utils/bible_helper_io.dart'
    if (dart.library.html) 'package:openbible/utils/bible_helper_web_stub.dart';

export 'package:openbible/utils/bible_helper_io.dart'
    if (dart.library.html) 'package:openbible/utils/bible_helper_web_stub.dart';
