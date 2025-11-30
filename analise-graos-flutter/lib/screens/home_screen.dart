import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../models/classification.dart';
import '../models/analysis_result.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/classification_card.dart';
import 'results_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  final ApiService _apiService = ApiService();

  final List<Classification> _classifications = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadClassifications();
  }

  Future<void> _loadClassifications() async {
    setState(() {
      _isLoading = true;
    });

    final list = await _storageService.getClassifications();

    setState(() {
      _classifications
        ..clear()
        ..addAll(list);
      _isLoading = false;
    });
  }

  /// Pergunta ao usuário se quer usar câmera ou galeria
  Future<ImageSource?> _chooseImageSource() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Usar câmera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Escolher da galeria'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addNewClassification() async {
    final picker = ImagePicker();

    // 1) Escolhe câmera ou galeria
    final source = await _chooseImageSource();
    if (source == null) return;

    // 2) Captura ou escolhe a imagem
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image == null) {
      return;
    }

    // 3) Coleta dados do grão (nome, tipo, fazenda)
    final grainData = await _showGrainDialog();
    if (grainData == null) {
      return;
    }

    final String grainName = grainData['name']!;
    final String grainType = grainData['type']!;
    final String farmName = grainData['farmName']!;

    // 4) Cria classificação temporária
    final tempClassification = Classification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      grainName: grainName,
      grainType: grainType,
      imagePath: image.path,
      date: DateTime.now(),
      farmName: farmName,
      result: null,
    );

    setState(() {
      _classifications.insert(0, tempClassification);
    });

    try {
      // 5) Chama API para analisar imagem
      final AnalysisResult result = await _apiService.analyzeImage(
        File(image.path),
        grainType,
        grainName,
      );

      // 6) Monta classificação completa
      final completeClassification = Classification(
        id: tempClassification.id,
        grainName: grainName,
        grainType: grainType,
        imagePath: image.path,
        date: DateTime.now(),
        farmName: farmName,
        result: result,
      );

      await _storageService.saveClassification(completeClassification);

      setState(() {
        _classifications[0] = completeClassification;
      });

      // 7) Vai para tela de resultados
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            classification: completeClassification,
          ),
        ),
      );
    } catch (e) {
      // Em caso de erro na API, cria um resultado simulado
      final simulatedResult = AnalysisResult(
        purity: 100.0,
        impurities: 0.0,
        defects: 0.0,
        classification:
            'Não foi possível conectar ao servidor. Resultado simulado.',
        totalEstimated: 0, // ou qualquer valor padrão
      );

      final completeClassification = Classification(
        id: tempClassification.id,
        grainName: grainName,
        grainType: grainType,
        imagePath: image.path,
        date: DateTime.now(),
        farmName: farmName,
        result: simulatedResult,
      );

      await _storageService.saveClassification(completeClassification);

      setState(() {
        _classifications[0] = completeClassification;
      });

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            classification: completeClassification,
          ),
        ),
      );
    }
  }

  Future<Map<String, String>?> _showGrainDialog() async {
    String grainName = '';
    String farmName = '';
    String selectedType = 'Soja';
    final List<String> grainTypes = ['Soja', 'Milho', 'Arroz', 'Feijão'];

    return showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nova Classificação'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nome do Grão',
                  hintText: 'Ex: Soja Premium 2024',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => grainName = value,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Nome da Fazenda/Propriedade',
                  hintText: 'Ex: Fazenda São João',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => farmName = value,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Grão',
                  border: OutlineInputBorder(),
                ),
                items: grainTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    selectedType = value;
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (grainName.isNotEmpty && farmName.isNotEmpty) {
                Navigator.pop(context, {
                  'name': grainName,
                  'type': selectedType,
                  'farmName': farmName,
                });
              }
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barra de busca + botão de filtros
            Row(
              children: [
                // Campo de busca
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Botão de filtros
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.tune, color: Colors.green[700]),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Grid de categorias de grãos
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.8,
              children: [
                _buildGrainCategoryCard(
                  title: 'Classificação\nSoja',
                  assetPath: 'assets/images/soja.png',
                  onTap: _addNewClassification,
                ),
                _buildGrainCategoryCard(
                  title: 'Classificação\nMilho',
                  assetPath: 'assets/images/milho.png',
                  onTap: _addNewClassification,
                ),
                _buildGrainCategoryCard(
                  title: 'Classificação\nFeijão',
                  assetPath: 'assets/images/feijao.png',
                  onTap: _addNewClassification,
                ),
                _buildGrainCategoryCard(
                  title: 'Classificação\nArroz',
                  assetPath: 'assets/images/arroz.png',
                  onTap: _addNewClassification,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Título da seção de classificações
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Classificações recentes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // FUTURO: ver todas
                    },
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
            ),

            // Lista de classificações
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_classifications.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library,
                        size: 60, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    const Text(
                      'Nenhuma classificação',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Toque em "+" em uma categoria para começar',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _classifications.length,
                itemBuilder: (context, index) {
                  final classification = _classifications[index];
                  final bool isFirst = index == 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: isFirst
                        ? BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(16),
                          )
                        : null,
                    child: ClassificationCard(
                      classification: classification,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ResultsScreen(
                              classification: classification,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildGrainCategoryCard({
    required String title,
    required String assetPath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                assetPath,
                height: 60,
                width: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFE5F7E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                size: 16,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
