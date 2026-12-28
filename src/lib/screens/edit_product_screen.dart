import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/product_store.dart';
import '../models/product.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';

/// UI-17 Add / Edit Product
class EditProductScreen extends StatefulWidget {
  final ProductStore store;
  final Product? product;

  const EditProductScreen({super.key, required this.store, this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2),
  );
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late String _category = widget.product?.category ?? categories.first;
  late bool _isAvailable = widget.product?.isAvailable ?? true;
  late Product _preview =
      widget.product ?? const Product(id: '', name: '', price: 0);

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _preview = Product(id: '', name: '', price: 0, imageBytes: bytes);
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open that photo')),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.save(
      Product(
        id:
            widget.product?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        price: double.parse(_price.text.trim()),
        isAvailable: _isAvailable,
        category: _category,
        description: _description.text.trim(),
        imageAsset: _preview.imageAsset,
        imageUrl: _preview.imageUrl,
        imageBytes: _preview.imageBytes,
      ),
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Product saved')));
    Navigator.pop(context);
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );

  String? _required(String? value, String message) =>
      (value ?? '').trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: widget.product == null ? 'Add Product' : 'Edit Product',
      showBack: true,
      action: PrimaryButton('Save Product', onPressed: _save),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ProductImage(product: _preview, width: 84, height: 75),
                  const SizedBox(width: 10),
                  TextButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload, size: 18),
                    label: const Text('Upload / replace image'),
                  ),
                ],
              ),
              _label('Product name *'),
              TextFormField(
                controller: _name,
                decoration: fieldStyle('Strawberry Cloud Cake'),
                validator: (v) => _required(v, 'Enter a product name'),
              ),
              _label('Description *'),
              TextFormField(
                controller: _description,
                maxLines: 2,
                decoration: fieldStyle('What is in it?'),
                validator: (v) => _required(v, 'Enter a description'),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Price (RM) *'),
                        TextFormField(
                          controller: _price,
                          decoration: fieldStyle('68.00'),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            final price = double.tryParse((value ?? '').trim());
                            if (price == null ||
                                !price.isFinite ||
                                price <= 0) {
                              return 'Must be above 0';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Category *'),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: fieldStyle(''),
                          items: [
                            for (final c in categories)
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (c) => _category = c ?? _category,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: line),
                  borderRadius: BorderRadius.circular(18),
                ),
                activeTrackColor: green,
                title: const Text('Daily availability'),
                subtitle: const Text('Available for today’s catalogue'),
                value: _isAvailable,
                onChanged: (value) => setState(() => _isAvailable = value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
