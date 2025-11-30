import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/classification.dart';

class StorageService {
  static const String _classificationsKey = 'classifications';

  Future<List<Classification>> getClassifications() async {
    final prefs = await SharedPreferences.getInstance();
    final classificationsJson = prefs.getStringList(_classificationsKey) ?? [];
    
    return classificationsJson.map((jsonString) {
      final jsonMap = json.decode(jsonString);
      return Classification.fromJson(jsonMap);
    }).toList();
  }

  Future<void> saveClassification(Classification classification) async {
    final prefs = await SharedPreferences.getInstance();
    final classifications = await getClassifications();
    
    classifications.insert(0, classification);
    
    final classificationsJson = classifications.map((c) => json.encode(c.toJson())).toList();
    await prefs.setStringList(_classificationsKey, classificationsJson);
  }

  Future<void> clearClassifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_classificationsKey);
  }
}