import 'package:flutter/material.dart';

class Field extends StatelessWidget {
  final String label;
  final Widget child;
  const Field(this.label, this.child, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 7),
        child,
      ],
    ),
  );
}

class AccountInput extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final FormFieldValidator<String> validator;
  final bool secret, email;
  const AccountInput(
    this.controller,
    this.label,
    this.hint,
    this.icon,
    this.validator, {
    this.secret = false,
    this.email = false,
    super.key,
  });
  @override
  State<AccountInput> createState() => _AccountInputState();
}

class _AccountInputState extends State<AccountInput> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => Field(
    widget.label,
    TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: widget.secret && hidden,
      autocorrect: false,
      enableSuggestions: !widget.secret,
      keyboardType: widget.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon, size: 21),
        suffixIcon: widget.secret
            ? IconButton(
                tooltip: hidden
                    ? 'Tampilkan kata sandi'
                    : 'Sembunyikan kata sandi',
                onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 21,
                ),
              )
            : null,
      ),
    ),
  );
}
