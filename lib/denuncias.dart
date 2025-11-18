import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'cadastro_denuncia.dart';

class Denuncias extends StatelessWidget {
  final int usuarioId;

  const Denuncias({Key? key, required this.usuarioId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print("✅Tela de Denuncias - Usuário ID: $usuarioId");
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportit'),
      ),
      body: Center(
        child: Text(
          'Denúncias',
          style: TextStyle(fontSize: 24),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => CadastroDenuncia(usuarioId: usuarioId)),);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}