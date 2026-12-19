import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../models/grocery_item.dart';
import '../services/grocery_service.dart';
import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

// Rute transparan membuat form terlihat seperti lembar yang naik dari bawah.
Future<GroceryItem?> openGroceryForm(
  BuildContext context,
  GroceryService service, {
  DateTime? day,
  GroceryItem? item,
}) async {
  final result = await Navigator.push<GroceryItem>(
    context,
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => GroceryFormScreen(
        service: service,
        item: item,
        day: item?.shoppingDate ?? day ?? DateTime.now(),
      ),
      transitionsBuilder: (_, animation, _, child) => SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
        child: child,
      ),
    ),
  );
  if (result != null && context.mounted) {
    message(
      context,
      item == null
          ? 'Barang berhasil ditambahkan'
          : 'Barang berhasil diperbarui',
    );
  }
  return result;
}

// Pertahankan posisi kursor saat pemisah ribuan berubah.
class PriceFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll('.', '');
    if (raw.isEmpty) return TextEditingValue.empty;
    if (!RegExp(r'^\d{1,9}$').hasMatch(raw)) return oldValue;
    final formatted = thousands.format(int.parse(raw));
    final rest = newValue.text
        .substring(newValue.selection.end.clamp(0, newValue.text.length))
        .replaceAll('.', '')
        .length;
    int cursor = formatted.length;
    int digits = 0;
    while (cursor > 0 && digits < rest) {
      cursor--;
      if (formatted[cursor] != '.') digits++;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

class GroceryFormScreen extends StatefulWidget {
  final GroceryService service;
  final GroceryItem? item;
  final DateTime day;
  const GroceryFormScreen({
    required this.service,
    required this.day,
    this.item,
    super.key,
  });
  @override
  State<GroceryFormScreen> createState() => _GroceryFormScreenState();
}

class _GroceryFormScreenState extends State<GroceryFormScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.item?.name);
  late final quantity = TextEditingController(
    text: widget.item?.quantity.toString() ?? '1',
  );
  late final price = TextEditingController(
    text: widget.item == null ? '' : thousands.format(widget.item!.unitPrice),
  );
  late String category = widget.item?.category ?? categories.first;
  late String unit = widget.item?.unit ?? units.first;
  late DateTime date = DateUtils.dateOnly(widget.day);
  late bool done = widget.item?.isPurchased ?? false;
  bool busy = false;
  int get count => int.tryParse(quantity.text) ?? 0;
  String get digits => price.text.replaceAll('.', '');
  int get amount => int.tryParse(digits) ?? 0;

  @override
  void dispose() {
    name.dispose();
    quantity.dispose();
    price.dispose();
    super.dispose();
  }

  void step(int delta) => setState(
    () => quantity.text = (count + delta).clamp(1, 999999).toString(),
  );
  Future<void> pickDate() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked != null && mounted) setState(() => date = picked);
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    final item = GroceryItem(
      id: widget.item?.id ?? const Uuid().v4(),
      userId: widget.service.owner,
      name: name.text.trim(),
      category: category,
      quantity: count,
      unit: unit,
      unitPrice: amount,
      shoppingDate: date,
      createdAt: widget.item?.createdAt ?? DateTime.now(),
      isPurchased: done,
    );
    try {
      await widget.service.save(item);
      if (mounted) Navigator.pop(context, item);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        message(context, errorText(e));
      }
    }
  }

  Widget dropdown(
    List<String> options,
    String selected,
    ValueChanged<String> change,
  ) => DropdownButtonFormField<String>(
    initialValue: selected,
    isExpanded: true,
    items: [
      for (final value in options)
        DropdownMenuItem(
          value: value,
          child: Text(value, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (v) {
      if (v != null) change(v);
    },
  );

  @override
  Widget build(BuildContext context) {
    final edit = widget.item != null;
    final small =
        MediaQuery.sizeOf(context).width < 370 ||
        MediaQuery.textScalerOf(context).scale(14) > 16;
    final quantityField = Field(
      'Jumlah Barang',
      TextFormField(
        controller: quantity,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        validator: Validators.quantity,
        onChanged: (_) => setState(() {}),
        inputFormatters: [
          TextInputFormatter.withFunction(
            (old, next) =>
                RegExp(r'^\d{0,6}$').hasMatch(next.text) ? next : old,
          ),
        ],
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: IconButton(
            tooltip: 'Kurangi jumlah',
            icon: const Icon(Icons.remove),
            onPressed: count > 1 ? () => step(-1) : null,
          ),
          suffixIcon: IconButton(
            tooltip: 'Tambah jumlah',
            icon: const Icon(Icons.add),
            onPressed: count < 999999 ? () => step(1) : null,
          ),
        ),
      ),
    );
    final unitField = Field(
      'Satuan Barang',
      dropdown(units, unit, (v) => unit = v),
    );
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              margin: const EdgeInsets.only(top: 12),
              child: Material(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                    child: Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              width: 44,
                              height: 5,
                              decoration: panel(color: AppColors.line),
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  edit ? 'Edit Barang' : 'Tambah Barang',
                                  style: heading.copyWith(fontSize: 22),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Tutup',
                                onPressed: busy
                                    ? null
                                    : () => Navigator.pop(context),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Field(
                            'Nama Barang',
                            TextFormField(
                              controller: name,
                              validator: Validators.name,
                              textCapitalization: TextCapitalization.sentences,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'Contoh: Beras',
                              ),
                            ),
                          ),
                          Field(
                            'Kategori Barang',
                            dropdown(categories, category, (v) => category = v),
                          ),
                          if (small) ...[
                            quantityField,
                            unitField,
                          ] else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: quantityField),
                                const SizedBox(width: 12),
                                Expanded(flex: 5, child: unitField),
                              ],
                            ),
                          Field(
                            'Perkiraan Harga Satuan',
                            TextFormField(
                              controller: price,
                              validator: (_) => Validators.price(digits),
                              keyboardType: TextInputType.number,
                              inputFormatters: [PriceFormatter()],
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                prefixIcon: Center(
                                  widthFactor: 1,
                                  child: Text('Rp', style: strong),
                                ),
                                hintText: '0',
                              ),
                            ),
                          ),
                          Field(
                            'Tanggal Belanja',
                            InkWell(
                              onTap: pickDate,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  suffixIcon: Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                ),
                                child: Text(dateText(date)),
                              ),
                            ),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Sudah Dibeli', style: subtitle),
                            value: done,
                            onChanged: (v) => setState(() => done = v),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: panel(
                              color: AppColors.light,
                              radius: 16,
                            ),
                            child: Row(
                              children: [
                                const Text('Subtotal', style: strong),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: Text(
                                          rupiah(count * amount),
                                          key: ValueKey(count * amount),
                                          style: subtitle.copyWith(
                                            color: AppColors.dark,
                                            fontSize: 19,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          ActionButton(
                            edit ? 'Simpan Perubahan' : 'Simpan Barang',
                            save,
                            busy: busy,
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text('Batal'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
