export 'mermaid_view_stub.dart'
    if (dart.library.html) 'mermaid_view_web.dart'
    if (dart.library.io) 'mermaid_view_mobile.dart';
