import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite_flutter_crud/SQLite/sqlite.dart';
import 'package:sqlite_flutter_crud/JsonModels/users.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  Uint8List? _photoBytes;
  String? _photoBase64;
  Users? _currentUser;
  final db = DatabaseHelper();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final session = prefs.getString('session_user');
    if (session == null) return;
    final user = await db.getUserByName(session);
    if (user == null) return;
    setState(() {
      _currentUser = user;
      username.text = user.usrName;
      password.text = user.usrPassword;
      if (user.photo != null) {
        _photoBase64 = user.photo;
        _photoBytes = base64Decode(user.photo!);
      }
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _photoBytes = bytes;
      _photoBase64 = base64Encode(bytes);
    });
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    if (_currentUser == null) return;
    final newName = username.text;
    final newPass = password.text;
    if (newName != _currentUser!.usrName) {
      final exists = await db.usernameExists(newName);
      if (exists) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Le nom d'utilisateur existe déjà")),
        );
        return;
      }
    }
    final updated = Users(
      usrId: _currentUser!.usrId,
      usrName: newName,
      usrPassword: newPass,
      photo: _photoBase64,
    );
    await db.updateUser(updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_user', newName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil mis à jour')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: _photoBytes != null ? MemoryImage(_photoBytes!) : null,
                  child: _photoBytes == null ? const Icon(Icons.person, size: 40) : null,
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text('Changer la photo'),
                )
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: username,
              validator: (v) => v == null || v.isEmpty ? 'username is required' : null,
              decoration: const InputDecoration(
                icon: Icon(Icons.person),
                labelText: 'Username',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: password,
              validator: (v) => v == null || v.isEmpty ? 'password is required' : null,
              obscureText: true,
              decoration: const InputDecoration(
                icon: Icon(Icons.lock),
                labelText: 'Password',
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Enregistrer'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
