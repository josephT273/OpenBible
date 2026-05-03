// Native-only imports

export 'package:openbible/utils/bible_helper_io.dart'
    if (dart.library.html) 'package:openbible/utils/bible_helper_web_stub.dart';
