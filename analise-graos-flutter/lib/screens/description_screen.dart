import 'package:flutter/material.dart';

class DescriptionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Descrição'),
      ),
      body: Center(
        child: Text('Tela de Descrição'),
      ),
    );
  }
}