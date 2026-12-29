import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'owner_store.dart';
import 'owner_ui.dart';

import '../services/firestore_product_repository.dart';

const _categories = ['Cakes', 'Cupcakes', 'Macarons', 'Others'];
const _label = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);

/// Add or Edit Product. Fields marked * are required.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    required this.store,
    this.product,
    this.productRepository,
  });

  final OwnerStore store;
  final Product? product;
  final ProductRepository? productRepository;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late Product? _product = widget.product;
  late final _name = TextEditingController(text: widget.product?.name);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _price = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2),
  );
  late final _stock = TextEditingController(
    text: '${widget.product?.stock ?? 1}',
  );
  late String? _category = widget.product?.category;
  late bool _available = widget.product?.isAvailable ?? true;
  late Uint8List? _image = widget.product?.image;
  late String? _imageAsset = widget.product?.imageAsset;
  late String? _imageName = widget.product?.imageName;
  String? _saved;
  bool _imageMissing = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 70,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();

    if (!mounted) return;

    // Reject images larger than 450 KB.
    if (bytes.lengthInBytes > maxProductImageBytes) {
      final sizeInKb = (bytes.lengthInBytes / 1024).ceil();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Image is too large ($sizeInKb KB). '
            'Please choose an image smaller than 450 KB.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _image = bytes;
      _imageAsset = null;
      _imageName = file.name;
      _imageMissing = false;
      _saved = null;
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final valid = _form.currentState!.validate();

    // A new product needs a picture.
    final noImage = _product == null && _image == null;

    setState(() {
      _imageMissing = noImage;
      _saved = null;
    });

    if (!valid || noImage) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final existing = _product;
      final name = _name.text.trim();
      final price = double.parse(_price.text);
      final stock = int.parse(_stock.text);

      // Prepare the product without changing the local catalogue yet.
      final product = Product(
        name,
        price,
        id: existing?.id,
        category: _category!,
        description: _description.text.trim(),
        stock: stock,
        isAvailable: _available && stock > 0,
        image: _image ?? existing?.image,
        imageAsset: _imageAsset,
        imageName: _imageName ?? existing?.imageName,
      );

      // Save to Firestore first, when a repository is provided.
      final repository = widget.productRepository;

      if (repository != null) {
        await repository.saveProduct(product);
      }

      if (!mounted) return;

      // Update the local catalogue only after successful saving.
      final updatedCatalogue = [
        for (final item in widget.store.catalogue)
          if (item.id != product.id) item,
        product,
      ];

      widget.store.replaceCatalogue(updatedCatalogue);

      setState(() {
        _product = product;
        _saved = 'Product saved. $name is ${money(price)} in the catalogue.';
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to save product. Please check your connection and try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final imageAsset = _imageAsset;
    final saved = _saved;
    return OwnerPage(
      title: _product == null ? 'Add Product' : 'Edit Product',
      bottom: primaryButton(
        _isSaving ? 'Saving...' : 'Save Product',
        _isSaving ? null : _save,
      ),
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: image != null
                        ? Image.memory(
                            image,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          )
                        : imageAsset != null
                        ? Image.asset(
                            imageAsset,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 70,
                            height: 70,
                            color: blush,
                            child: const Icon(Icons.cake, color: rose),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Product image *', style: _label),
                        Text(
                          _imageName ?? 'No image chosen',
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                        TextButton(
                          onPressed: _pickImage,
                          child: const Text('↑ Upload / replace image'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_imageMissing)
                const Text(
                  'Please add a product image.',
                  style: TextStyle(color: rose, fontSize: 11),
                ),
              const SizedBox(height: 10),
              const Text('Product name *', style: _label),
              TextFormField(controller: _name, validator: _required),
              const SizedBox(height: 10),
              const Text('Description *', style: _label),
              TextFormField(
                controller: _description,
                validator: _required,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Price (RM) *', style: _label),
                        TextFormField(
                          controller: _price,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            final price = double.tryParse(value ?? '');
                            return price == null || price <= 0
                                ? 'Enter a price'
                                : null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Category *', style: _label),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          validator: _required,
                          items: [
                            for (final c in _categories)
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (value) => _category = value,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Stock available *', style: _label),
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'e.g. 8',
                  helperText: 'How many units can customers order today?',
                ),
                validator: (value) {
                  final stock = int.tryParse(value ?? '');
                  return stock == null || stock < 0
                      ? 'Enter a whole number (0 or more)'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              SoftCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily availability', style: _label),
                  subtitle: const Text(
                    'Shown as available only when stock is above zero',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                  value: _available,
                  activeThumbColor: mint,
                  onChanged: (value) => setState(() => _available = value),
                ),
              ),
              if (saved != null)
                SoftCard(
                  color: mintLight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Save success', style: _label),
                            Text(saved),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
