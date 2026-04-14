import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/models/toko_model.dart';
import 'dart:io';

class PengaturanTokoPage extends StatefulWidget {
  const PengaturanTokoPage({super.key});

  @override
  State<PengaturanTokoPage> createState() => _PengaturanTokoPageState();
}

class _PengaturanTokoPageState extends State<PengaturanTokoPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _teleponController = TextEditingController();
  final _sloganController = TextEditingController();
  final _tiktokController = TextEditingController();
  final _instagramController = TextEditingController();
  final _facebookController = TextEditingController();
  final _webController = TextEditingController();
  final _telegramTokenController = TextEditingController();
  final _telegramChatIdController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;
  int? _tokoId;

  @override
  void initState() {
    super.initState();
    _loadTokoData();
  }

  Future<void> _loadTokoData() async {
    final data = await DatabaseHelper.instance.queryAll('TOKO');
    if (data.isNotEmpty) {
      final toko = TokoModel.fromMap(data.first);
      setState(() {
        _tokoId = toko.idToko;
        _namaController.text = toko.namaToko ?? '';
        _alamatController.text = toko.alamat ?? '';
        _teleponController.text = toko.telepon ?? '';
        _sloganController.text = toko.slogan ?? '';
        _tiktokController.text = toko.tiktok ?? '';
        _instagramController.text = toko.instagram ?? '';
        _facebookController.text = toko.facebook ?? '';
        _webController.text = toko.web ?? '';
        _telegramTokenController.text = toko.telegramToken ?? '';
        _telegramChatIdController.text = toko.telegramChatId ?? '';
        if (toko.logo != null) {
          _imageFile = File(toko.logo!);
        }
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? selectedImage = await _picker.pickImage(source: source);
    if (selectedImage != null) {
      setState(() {
        _imageFile = File(selectedImage.path);
      });
    }
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.green),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final toko = TokoModel(
        idToko: _tokoId,
        namaToko: _namaController.text,
        alamat: _alamatController.text,
        telepon: _teleponController.text,
        slogan: _sloganController.text,
        logo: _imageFile?.path,
        tiktok: _tiktokController.text,
        instagram: _instagramController.text,
        facebook: _facebookController.text,
        web: _webController.text,
        telegramToken: _telegramTokenController.text,
        telegramChatId: _telegramChatIdController.text,
      );

      if (_tokoId == null) {
        await DatabaseHelper.instance.insert('TOKO', toko.toMap());
      } else {
        await DatabaseHelper.instance.update('TOKO', 'id_toko', _tokoId!, toko.toMap());
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengaturan toko berhasil disimpan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Toko'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.blue, width: 2),
                            ),
                            child: _imageFile != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: Image.file(_imageFile!, fit: BoxFit.cover),
                                  )
                                : const Icon(Icons.store, size: 60, color: Colors.grey),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _showImagePicker(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Informasi Dasar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const Divider(),
                    _buildTextField(_namaController, 'Nama Toko', Icons.store, required: true),
                    _buildTextField(_alamatController, 'Alamat Lengkap', Icons.location_on, maxLines: 2),
                    _buildTextField(_teleponController, 'Nomor Telepon', Icons.phone, keyboardType: TextInputType.phone),
                    _buildTextField(_sloganController, 'Slogan Toko', Icons.auto_awesome),
                    const SizedBox(height: 16),
                    const Text('Media Sosial & Web', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const Divider(),
                    _buildTextField(_tiktokController, 'TikTok', Icons.music_note),
                    _buildTextField(_instagramController, 'Instagram', Icons.camera_alt_outlined),
                    _buildTextField(_facebookController, 'Facebook', Icons.facebook),
                    _buildTextField(_webController, 'Website', Icons.language),
                    const SizedBox(height: 16),
                    const Text('Notifikasi Telegram', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const Divider(),
                    _buildTextField(_telegramTokenController, 'Bot Token', Icons.key),
                    _buildTextField(_telegramChatIdController, 'Chat ID', Icons.chat),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('SIMPAN PERUBAHAN'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {bool required = false, int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: required ? (value) => value!.isEmpty ? '$label tidak boleh kosong' : null : null,
      ),
    );
  }
}
