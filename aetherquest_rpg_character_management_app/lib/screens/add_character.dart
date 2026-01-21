import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCharacter extends StatefulWidget {
  const AddCharacter({super.key});

  @override
  State<AddCharacter> createState() => _AddCharacterState();
}

class _AddCharacterState extends State<AddCharacter> with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _levelController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  bool isLoading = false;
  html.File? selectedFile;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void pickImage() {
    final uploadInput = html.FileUploadInputElement()..accept = 'image/*';
    uploadInput.click();
    uploadInput.onChange.listen((_) {
      final file = uploadInput.files?.first;
      if (file != null) setState(() => selectedFile = file);
    });
  }

  Future<String?> uploadImage(String fileName) async {
    if (selectedFile == null) return null;

    final reader = html.FileReader();
    reader.readAsArrayBuffer(selectedFile!);
    await reader.onLoad.first;

    Uint8List data;
    if (reader.result is ByteBuffer) {
      data = (reader.result as ByteBuffer).asUint8List();
    } else if (reader.result is Uint8List) {
      data = reader.result as Uint8List;
    } else {
      throw Exception("Unsupported file type");
    }

    try {
      await _supabase.storage.from('character_images').uploadBinary(
            'images/$fileName',
            data,
            fileOptions: FileOptions(cacheControl: '3600', upsert: true),
          );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      return null;
    }

    return _supabase.storage.from('character_images').getPublicUrl('images/$fileName');
  }

  Future<void> saveCharacter() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      String? imageUrl;
      if (selectedFile != null) {
        imageUrl = await uploadImage(DateTime.now().millisecondsSinceEpoch.toString());
      }

      await _supabase.from('characters').insert({
        'name': _nameController.text.trim(),
        'level': int.parse(_levelController.text),
        'user_id': user.id,
        'image_url': imageUrl,
      });

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error saving character: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Add Character"),
        backgroundColor: Colors.pink[200],
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
                decoration: InputDecoration(
                  labelText: "Name",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _levelController,
                keyboardType: TextInputType.number,
                validator: (v) => int.tryParse(v ?? "") == null ? "Enter number" : null,
                decoration: InputDecoration(
                  labelText: "Level",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTapDown: (_) => _controller.forward(),
                onTapUp: (_) => _controller.reverse(),
                onTapCancel: () => _controller.reverse(),
                onTap: pickImage,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1 - _controller.value,
                      child: child,
                    );
                  },
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[200],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: pickImage,
                    child: Text(selectedFile == null ? "Pick Image" : "Image Selected"),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink[300],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                ),
                onPressed: isLoading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) saveCharacter();
                      },
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
