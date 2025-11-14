// File: lib/features/product/presentation/widgets/product_form.dart

import 'dart:convert';
import 'dart:html' as html; // Web-specific picker

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product_model.dart';
import '../blocs/product_bloc.dart';
import '../blocs/product_event.dart';

class ProductForm extends StatefulWidget {
  final ProductModel? product;
  const ProductForm({super.key, this.product});

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _thumbnailCtrl;

  String? _pickedImageBase64;

  @override
  void initState() {
    super.initState();

    _titleCtrl = TextEditingController(text: widget.product?.title ?? '');
    _categoryCtrl = TextEditingController(text: widget.product?.category ?? '');
    _priceCtrl = TextEditingController(
      text: widget.product?.price?.toString() ?? '',
    );
    _stockCtrl = TextEditingController(
      text: widget.product?.stockStatus ?? 'In Stock',
    );
    _thumbnailCtrl = TextEditingController(
      text: widget.product?.thumbnail ?? '',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _thumbnailCtrl.dispose();
    super.dispose();
  }

  /// Picks image using web FilePicker
  Future<void> _pickImage() async {
    try {
      final input = html.FileUploadInputElement()
        ..accept = 'image/*'
        ..multiple = false;

      input.click();
      await input.onChange.first;

      final file = input.files?.first;
      if (file == null) {
        _showMessage('No image selected');
        return;
      }

      final reader = html.FileReader()
        ..readAsArrayBuffer(file);

      await reader.onLoad.first;

      final bytes = reader.result as List<int>;
      final base64 = base64Encode(bytes);

      final extension = file.name.split('.').last.toLowerCase();
      final mime =
          (extension == 'png') ? 'image/png' : 'image/jpeg';

      final encoded = 'data:$mime;base64,$base64';

      setState(() {
        _pickedImageBase64 = encoded;
        _thumbnailCtrl.text = encoded;
      });

      _showMessage('Image selected successfully');
    } catch (e) {
      _showMessage('Error picking image: $e');
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final model = ProductModel(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch,
      title: _titleCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      price: double.parse(_priceCtrl.text),
      stockStatus: _stockCtrl.text.trim(),
      thumbnail: _pickedImageBase64?.isNotEmpty == true
          ? _pickedImageBase64!
          : _thumbnailCtrl.text.isNotEmpty
              ? _thumbnailCtrl.text
              : 'https://via.placeholder.com/150',
    );

    if (widget.product == null) {
      context.read<ProductBloc>().add(AddProduct(model));
    } else {
      context.read<ProductBloc>().add(UpdateProduct(model));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Product' : 'Add Product'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Price *'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  return double.tryParse(v) == null
                      ? 'Invalid number'
                      : null;
                },
              ),
              TextFormField(
                controller: _stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock Status *'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _thumbnailCtrl,
                decoration:
                    const InputDecoration(labelText: 'Thumbnail URL'),
                validator: (v) {
                  final isImageProvided =
                      _pickedImageBase64 != null ||
                      (v != null && v.isNotEmpty);

                  return isImageProvided
                      ? null
                      : 'Provide URL or pick image';
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Pick Image'),
              ),
              if (_pickedImageBase64 != null) ...[
                const SizedBox(height: 10),
                Image.memory(
                  base64Decode(
                    _pickedImageBase64!.split(',').last,
                  ),
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Text('Preview failed'),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}
