import 'package:flutter/material.dart';
import 'package:aplikasi_kasir/database/database_helper.dart';
import 'package:aplikasi_kasir/models/user_model.dart';

class UpsertUserPage extends StatefulWidget {
  final UserModel? user;

  const UpsertUserPage({super.key, this.user});

  @override
  State<UpsertUserPage> createState() => _UpsertUserPageState();
}

class _UpsertUserPageState extends State<UpsertUserPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'Kasir';
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _namaController.text = widget.user!.namaUser ?? '';
      _usernameController.text = widget.user!.username ?? '';
      _passwordController.text = widget.user!.password ?? '';
      _selectedRole = widget.user!.role ?? 'Kasir';
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final user = UserModel(
        idUser: widget.user?.idUser,
        namaUser: _namaController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        role: _selectedRole,
      );

      if (widget.user == null) {
        // Insert
        await DatabaseHelper.instance.insert('USER', user.toMap());
      } else {
        // Update
        await DatabaseHelper.instance.update(
          'USER',
          'id_user',
          widget.user!.idUser!,
          user.toMap(),
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.user == null
                ? 'Pengguna baru berhasil ditambahkan'
                : 'Data pengguna berhasil diperbarui'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Pengguna' : 'Tambah Pengguna'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Username tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Password tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Peran (Role)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                items: ['Admin', 'Kasir']
                    .map((role) => DropdownMenuItem(
                          value: role,
                          child: Text(role),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedRole = value!),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEdit ? 'PERBARUI DATA' : 'SIMPAN PENGGUNA'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
