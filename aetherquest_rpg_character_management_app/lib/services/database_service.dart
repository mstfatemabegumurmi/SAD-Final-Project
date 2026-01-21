import 'package:aetherquest_rpg_character_management_app/models/character.dart';


class DatabaseService {
  static final List<Character> _characters = [];

  void addCharacter(Character character) {
    _characters.add(character);
  }

  List<Character> getCharacters() {
    return _characters;
  }

  void updateCharacter(int index, Character character) {
    _characters[index] = character;
  }

  void deleteCharacter(int index) {
    _characters.removeAt(index);
  }
}
