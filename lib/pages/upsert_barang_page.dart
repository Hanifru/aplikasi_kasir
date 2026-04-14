import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/models/barang_model.dart';

class UpsertBarangPage extends StatefulWidget {
  final BarangModel? barang;

  const UpsertBarangPage({super.key, this.barang});

  @override
  State<UpsertBarangPage> createState() => _UpsertBarangPageState();
}

class _UpsertBarangPageState extends State<UpsertBarangPage> {
  final _formKey = GlobalKey<FormState>();
  final _barcodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _hargaBeliController = TextEditingController();
  final _hargaJualController = TextEditingController();
  final _stokController = TextEditingController();
  final _kategoriController = TextEditingController();

  File? _imageFile;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.barang != null) {
      _barcodeController.text = widget.barang!.kodeBarcode ?? '';
      _namaController.text = widget.barang!.namaBarang ?? '';
      _hargaBeliController.text = widget.barang!.hargaBeli?.toString() ?? '';
      _hargaJualController.text = widget.barang!.hargaJual?.toString() ?? '';
      _stokController.text = widget.barang!.stok?.toString() ?? '';
      _kategoriController.text = widget.barang!.kategori ?? '';
      if (widget.barang!.foto != null) {
        _imageFile = File(widget.barang!.foto!);
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = path.basename(pickedFile.path);
      final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');
      setState(() {
        _imageFile = savedImage;
      });
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                _pickImage(ImageSource.gallery);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () {
                _pickImage(ImageSource.camera);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final barang = BarangModel(
        idBarang: widget.barang?.idBarang,
        kodeBarcode: _barcodeController.text,
        namaBarang: _namaController.text,
        hargaBeli: int.tryParse(_hargaBeliController.text),
        hargaJual: int.tryParse(_hargaJualController.text),
        stok: int.tryParse(_stokController.text),
        foto: _imageFile?.path,
        kategori: _kategoriController.text,
      );

      if (widget.barang == null) {
        await DatabaseHelper.instance.insert('BARANG', barang.toMap());
      } else {
        await DatabaseHelper.instance.update('BARANG', 'id_barang', barang.idBarang!, barang.toMap());
      }
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.barang == null ? 'Tambah Barang' : 'Edit Barang'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showPickerOptions,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                decoration: const InputDecoration(labelText: 'Kode Barcode'),
                validator: (value) => value!.isEmpty ? 'Gak boleh kosong' : null,
              ),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Barang'),
                validator: (value) => value!.isEmpty ? 'Gak boleh kosong' : null,
              ),
              TextFormField(
                controller: _hargaBeliController,
                decoration: const InputDecoration(labelText: 'Harga Beli'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Gak boleh kosong' : null,
              ),
              TextFormField(
                controller: _hargaJualController,
                decoration: const InputDecoration(labelText: 'Harga Jual'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Gak boleh kosong' : null,
              ),
              TextFormField(
                controller: _stokController,
                decoration: const InputDecoration(labelText: 'Stok'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Gak boleh kosong' : null,
              ),
              TextFormField(
                controller: _kategoriController,
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
