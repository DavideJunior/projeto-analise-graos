import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../models/classification.dart';
import '../models/analysis_result.dart';

class CaptureScreen extends StatefulWidget {
  final String grainType;
  final String grainName;
  final String farmName; // ✅ ADICIONADO: farmName como parâmetro
  
  CaptureScreen({
    required this.grainType, 
    required this.grainName,
    required this.farmName, // ✅ ADICIONADO
  });
  
  @override
  _CaptureScreenState createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final ImagePicker _picker = ImagePicker();
  final ApiService _apiService = ApiService();
  bool _isAnalyzing = false;
  
  Future<void> _captureImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    
    if (image != null) {
      setState(() => _isAnalyzing = true);
      
      try {
        final AnalysisResult result = await _apiService.analyzeImage(
          File(image.path),
          widget.grainType,
          widget.grainName,
        );
        
        setState(() => _isAnalyzing = false);
        
        // ✅ CORRIGIDO: Adicionado farmName
        final Classification newClassification = Classification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          grainName: widget.grainName,
          grainType: widget.grainType,
          imagePath: image.path,
          date: DateTime.now(),
          farmName: widget.farmName, // ✅ ADICIONADO
          result: result,
        );
        
        Navigator.pop(context, newClassification);
        
      } catch (e) {
        setState(() => _isAnalyzing = false);
        _showErrorDialog('Erro na análise: $e');
      }
    }
  }
  
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Erro'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Capturar ${widget.grainName}'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: _isAnalyzing 
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text('Analisando amostra...'),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    'Capture uma foto da amostra de ${widget.grainName}',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: Icon(Icons.camera_alt),
                        label: Text('Câmera'),
                        onPressed: () => _captureImage(ImageSource.camera),
                      ),
                      ElevatedButton.icon(
                        icon: Icon(Icons.photo_library),
                        label: Text('Galeria'),
                        onPressed: () => _captureImage(ImageSource.gallery),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}