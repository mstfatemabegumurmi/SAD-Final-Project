import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'add_character.dart';
import 'edit_character.dart';
import 'package:aetherquest_rpg_character_management_app/models/character.dart';
import 'package:aetherquest_rpg_character_management_app/services/auth_service.dart';
import 'aether_lore_page.dart';
import 'dart:math'; // <-- Added for min()

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _supabase = Supabase.instance.client;
  final AuthService _authService = AuthService();

  List<Character> characters = [];
  bool isLoading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchCharacters();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchCharacters() async {
    setState(() => isLoading = true);
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final data = await _supabase.from('characters').select().eq('user_id', user.id);
      setState(() {
        characters = (data as List)
            .map((c) => Character.fromMap(c as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching characters: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteCharacter(String id) async {
    setState(() => isLoading = true);
    try {
      await _supabase.from('characters').delete().eq('id', id);
      await fetchCharacters();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting character: $e')),
      );
      setState(() => isLoading = false);
    }
  }

  double _calculateCardScale(int index) {
    if (!_scrollController.hasClients) return 1.0;
    final offset = _scrollController.offset;
    final cardPosition = index * 100.0;
    final diff = (offset - cardPosition).abs();
    return 1 - min(diff / 1000, 0.05); // <-- fixed red error (imported dart:math)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "AetherQuest Dashboard",
        style:TextStyle(
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 62, 66, 67),
        ),
      ),
        backgroundColor: Colors.pink[200],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AetherLorePage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: Colors.white,
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel")),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Logout")),
                  ],
                ),
              );

              if (confirm == true) {
                await _authService.logout();
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink[200],
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const AddCharacter()));
          if (result == true) fetchCharacters();
        },
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : characters.isEmpty
              ? const Center(
                  child: Text("No characters yet.", style: TextStyle(fontSize: 18)))
              : ListView.builder(
                  controller: _scrollController,
                  itemCount: characters.length,
                  itemBuilder: (context, index) {
                    final character = characters[index];
                    final scale = _calculateCardScale(index);

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      transform: Matrix4.identity()..scale(1.0, scale),
                      child: GestureDetector(
                        onTapDown: (_) => setState(() {}),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          color: Colors.white,
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: character.imageUrl != null &&
                                      character.imageUrl!.isNotEmpty
                                  ? Image.network(
                                      character.imageUrl!,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.person,
                                            size: 50, color: Colors.grey);
                                      },
                                    )
                                  : const Icon(Icons.person, size: 50, color: Colors.grey),
                            ),
                            title: Text(character.name,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("Level: ${character.level}"),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.pink),
                                  onPressed: () async {
                                    final updated = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              EditCharacter(character: character)),
                                    );
                                    if (updated == true) fetchCharacters();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.grey),
                                  onPressed: () => deleteCharacter(character.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
