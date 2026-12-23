import 'dart:async';

import 'package:flutter/widgets.dart';

import '../features/household/domain/household.dart';

// P-EV-15.5: a received link is untrusted input, held in memory until explicit use.
class InvitationInbox extends ChangeNotifier {
  String? _link;
  String? get link => _link;
  int revision = 0;
  bool receive(Uri uri) {
    final token = InvitationLink.parse(uri.toString());
    if (token == null) return false;
    final next = InvitationLink.forToken(token);
    if (_link == next) return true;
    _link = next;
    revision++;
    notifyListeners();
    return true;
  }

  void clear() {
    if (_link == null) return;
    _link = null;
    notifyListeners();
  }

  void clearIfMatches(String link) {
    if (_link == link) clear();
  }
}

class InvitationLinkHost extends StatefulWidget {
  const InvitationLinkHost({
    super.key,
    required this.links,
    required this.builder,
  });
  final Stream<Uri> links;
  final Widget Function(InvitationInbox inbox) builder;
  @override
  State<InvitationLinkHost> createState() => _InvitationLinkHostState();
}

class _InvitationLinkHostState extends State<InvitationLinkHost> {
  final _inbox = InvitationInbox();
  StreamSubscription<Uri>? _subscription;
  @override
  void initState() {
    super.initState();
    _subscription = widget.links.listen(
      _inbox.receive,
      onError: (Object _) {}, // Never log a URI or capability-bearing error.
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(_inbox);
  @override
  void dispose() {
    _subscription?.cancel();
    _inbox.dispose();
    super.dispose();
  }
}
