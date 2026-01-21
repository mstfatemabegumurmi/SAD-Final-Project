import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aetherquest_rpg_character_management_app/models/character.dart';

class EditCharacter extends StatefulWidget {
  final Character character;
  const EditCharacter({super.key, required this.character});

  @override
  State<EditCharacter> createState() => _EditCharacterState();
}

class _EditCharacterState extends State<EditCharacter> with SingleTickerProviderStateMixin {
  late TextEditingController _nameController;
  late TextEditingController _levelController;
  final _supabase = Supabase.instance.client;
  bool isLoading = false;
  html.File? selectedFile;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.character.name);
    _levelController = TextEditingController(text: widget.character.level.toString());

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
    if (selectedFile == null) return widget.character.imageUrl;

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

  Future<void> updateCharacter() async {
    setState(() => isLoading = true);

    try {
      String? imageUrl = widget.character.imageUrl;
      if (selectedFile != null) {
        imageUrl = await uploadImage(DateTime.now().millisecondsSinceEpoch.toString());
      }

      await _supabase.from('characters').update({
        'name': _nameController.text.trim(),
        'level': int.parse(_levelController.text),
        'image_url': imageUrl,
      }).eq('id', widget.character.id);

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error updating character: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Edit Character"),
        backgroundColor: Colors.pink[200],
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Name",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _levelController,
              keyboardType: TextInputType.number,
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
                  return Transform.scale(scale: 1 - _controller.value, child: child);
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
              onPressed: isLoading ? null : updateCharacter,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Update", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
