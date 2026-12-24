import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum WorkArea { shared, personal }

class SwiftPalette {
  SwiftPalette(BuildContext context)
    : dark = Theme.of(context).brightness == Brightness.dark;
  final bool dark;
  Color get accent => dark ? const Color(0xffadc3ff) : const Color(0xff315cce);
  Color get background =>
      dark ? const Color(0xff141b29) : const Color(0xfff5f7fb);
  Color get card => dark ? const Color(0xff202b3c) : Colors.white;
  Color get soft => dark ? const Color(0xff263958) : const Color(0xffe9effc);
  Color get grouped => background;
  Color get groupedCard => card;
  Color get secondary =>
      dark ? const Color(0xffb2bfd2) : const Color(0xff58677d);
  Color get onAccent => dark ? const Color(0xff12264f) : Colors.white;
}

class AreaPicker extends StatelessWidget {
  const AreaPicker({super.key, required this.value, required this.onChanged});
  final WorkArea value;
  final ValueChanged<WorkArea> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: CupertinoSlidingSegmentedControl<WorkArea>(
      groupValue: value,
      backgroundColor: SwiftPalette(context).soft,
      thumbColor: SwiftPalette(context).card,
      padding: const EdgeInsets.all(4),
      children: const {
        WorkArea.shared: Padding(
          padding: EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Text('Evimiz'),
        ),
        WorkArea.personal: Padding(
          padding: EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Text('Bana özel'),
        ),
      },
      onValueChanged: (value) {
        if (value != null) onChanged(value);
      },
    ),
  );
}

class SharedAreaNotice extends StatelessWidget {
  const SharedAreaNotice({super.key, required this.onPersonal});
  final VoidCallback onPersonal;

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evine ait ortak alan',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            'Ortak listeleri kullanmak için giriş ve ev üyeliği gerekir. Kişisel kayıtların bu alanda paylaşılmaz.',
            style: TextStyle(
              fontSize: 15,
              color: palette.secondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ortak alan henüz kullanıma açık değil.',
            style: TextStyle(fontSize: 13, color: palette.secondary),
          ),
          CupertinoButton(
            padding: const EdgeInsets.only(top: 12),
            onPressed: onPersonal,
            child: const Text('Kişisel alanıma dön'),
          ),
        ],
      ),
    );
  }
}

Future<T?> showRecordEditor<T>(
  BuildContext context,
  Widget editor, {
  bool compact = false,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: compact,
  useSafeArea: true,
  clipBehavior: Clip.antiAlias,
  backgroundColor: SwiftPalette(context).grouped,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (context) {
    final media = MediaQuery.of(context);
    final available = media.size.height - media.padding.top - 12;
    final height = compact && media.viewInsets.bottom == 0
        ? (media.size.height * 0.5).clamp(360.0, available)
        : available;
    return SizedBox(height: height, child: editor);
  },
);

class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.secondary,
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.groupedCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: palette.secondary.withValues(alpha: 0.10),
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Divider(
                        height: 1,
                        thickness: 0.3,
                        color: palette.secondary.withValues(alpha: 0.3),
                      ),
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared form chrome, based on the running Swift iOS reference.
class RecordEditorHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const RecordEditorHeader({
    super.key,
    required this.title,
    required this.saveLabel,
    this.cancelLabel = 'Vazgeç',
    required this.onCancel,
    required this.onSave,
  });
  final String title;
  final String saveLabel;
  final String cancelLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onSave;

  @override
  Size get preferredSize => const Size.fromHeight(122);

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: palette.groupedCard,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: onCancel,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        cancelLabel,
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: onSave == null
                          ? palette.groupedCard
                          : palette.accent,
                      foregroundColor: palette.onAccent,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    onPressed: onSave,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        saveLabel,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: '.SF Pro Display',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Anchored record actions shared by tasks and shopping.
class RecordActions extends StatelessWidget {
  const RecordActions({
    super.key,
    required this.label,
    required this.icon,
    required this.onSelected,
    this.enabled = true,
    this.canEdit = true,
  });
  final String label;
  final Widget icon;
  final bool enabled;
  final bool canEdit;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    final foreground = palette.dark
        ? CupertinoColors.white
        : CupertinoColors.black;
    PopupMenuItem<String> action(
      String value,
      String title,
      IconData symbol,
      Color color,
    ) => PopupMenuItem<String>(
      value: value,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: '.SF Pro Text',
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: color,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(width: 32),
          Icon(symbol, size: 20, color: color),
        ],
      ),
    );
    return PopupMenuButton<String>(
      tooltip: label,
      enabled: enabled,
      icon: icon,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 230, maxWidth: 270),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      color: palette.groupedCard,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
      itemBuilder: (_) => [
        if (canEdit) ...[
          action('edit', 'Düzenle', CupertinoIcons.pencil, foreground),
          const PopupMenuDivider(height: 1),
        ],
        action(
          'delete',
          'Sil',
          CupertinoIcons.trash,
          CupertinoColors.systemRed.resolveFrom(context),
        ),
      ],
      onSelected: onSelected,
    );
  }
}
