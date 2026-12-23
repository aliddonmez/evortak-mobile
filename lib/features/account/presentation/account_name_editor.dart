import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../application/account_view_model.dart';
import '../domain/account.dart';

// P-EV-25.2: form text belongs to exactly one authenticated user.
class AccountNameEditor extends StatefulWidget {
  const AccountNameEditor({super.key, required this.model});
  final AccountViewModel model;
  @override
  State<AccountNameEditor> createState() => _AccountNameEditorState();
}

class _AccountNameEditorState extends State<AccountNameEditor> {
  final _form = GlobalKey<FormState>();
  late final String? _ownerId = widget.model.account?.id;
  late final _name = TextEditingController(
    text: widget.model.account?.displayName ?? '',
  );
  bool _failed = false;
  bool get _sameUser =>
      _ownerId != null &&
      widget.model.ready &&
      widget.model.account?.id == _ownerId;
  Future<void> _save() async {
    if (!_sameUser || widget.model.busy || !_form.currentState!.validate()) {
      return;
    }
    setState(() => _failed = false);
    final saved = await widget.model.saveName(_name.text);
    if (!mounted || !_sameUser) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) => Scaffold(
      backgroundColor: SwiftPalette(context).grouped,
      appBar: RecordEditorHeader(
        title: 'Ad soyad',
        saveLabel: 'Kaydet',
        cancelLabel: widget.model.busy ? 'Kapat' : 'Vazgeç',
        onCancel: () => Navigator.pop(context, false),
        onSave: _sameUser && !widget.model.busy ? _save : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: !_sameUser
            ? const Text(
                'Oturum değişti. Formu kapatıp yeni hesabından yeniden aç.',
              )
            : Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GroupedSection(
                      children: [
                        TextFormField(
                          key: const ValueKey('account-full-name'),
                          controller: _name,
                          enabled: !widget.model.busy,
                          maxLength: 80,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _save(),
                          style: const TextStyle(fontSize: 17),
                          decoration: const InputDecoration(
                            labelText: 'Ad soyad',
                            hintText: 'Adın ve soyadın',
                            counterText: '',
                            contentPadding: EdgeInsets.all(16),
                          ),
                          validator: (value) {
                            try {
                              AccountRules.fullName(value ?? '');
                              return null;
                            } on AccountFailure catch (error) {
                              return error.message;
                            }
                          },
                        ),
                      ],
                    ),
                    if (widget.model.busy)
                      const Text(
                        'Kaydediliyor. Formu kapatmak başlayan işlemi iptal etmez.',
                      ),
                    if (_failed)
                      Text(
                        widget.model.message ??
                            'Ad soyad kaydedilemedi. Yeniden dene.',
                        style: const TextStyle(
                          color: CupertinoColors.systemRed,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    ),
  );
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}
