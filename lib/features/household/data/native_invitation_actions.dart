import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/household_repository.dart';

// P-EV-15.5: invoked only by an explicit user copy/share action.
class NativeInvitationActions implements InvitationActions {
  @override
  Future<void> copy(String link) =>
      Clipboard.setData(ClipboardData(text: link));
  @override
  Future<void> share(String link, ShareAnchor anchor) async {
    await SharePlus.instance.share(
      ShareParams(
        text: link,
        title: 'EvOrtak ev daveti',
        sharePositionOrigin: Rect.fromLTWH(
          anchor.x,
          anchor.y,
          anchor.width,
          anchor.height,
        ),
      ),
    );
  }
}
