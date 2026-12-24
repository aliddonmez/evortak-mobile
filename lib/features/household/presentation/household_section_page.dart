import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';

// P-EV-43.1/2: a presentation subsection of Evim, bound to its original scope.
class HouseholdSectionPage extends StatefulWidget {
  const HouseholdSectionPage({
    super.key,
    required this.title,
    required this.updates,
    required this.current,
    required this.content,
  });
  final String title;
  final Listenable updates;
  final bool Function() current;
  final List<Widget> Function() content;

  @override
  State<HouseholdSectionPage> createState() => _HouseholdSectionPageState();
}

class _HouseholdSectionPageState extends State<HouseholdSectionPage> {
  bool _leaving = false;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.updates,
    builder: (context, _) {
      final current = widget.current();
      if (!current && !_leaving) {
        _leaving = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context);
          }
        });
      }
      return Scaffold(
        backgroundColor: SwiftPalette(context).background,
        appBar: AppBar(title: Text(widget.title)),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: !current
                  ? const Center(child: Text('Ev erişimi değişti.'))
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        24 + MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      children: widget.content(),
                    ),
            ),
          ),
        ),
      );
    },
  );
}
