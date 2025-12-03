import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'cadastro_denuncia.dart';
import 'editar_denuncia.dart';

class DenunciasAdmin extends StatelessWidget {
  final int usuarioId;

  const DenunciasAdmin({Key? key, required this.usuarioId}) : super(key: key);

  // Carrega categorias e retorna um mapa { id: nome }
  Future<Map<int, String>> getCategorias() async {
    final db = DatabaseHelper.instance;
    final categorias = await db.getCategorias();
    final categoriaMap = {
      for (var cat in categorias) cat['id'] as int: cat['nome'] as String
    };
    return categoriaMap;
  }

  @override
  Widget build(BuildContext context) {
    print("✅ Tela de Denúncias Admin - Usuário ID: $usuarioId");

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportit - Admin'),
      ),

      body: FutureBuilder(
        // Aguarda denúncias + categorias ao mesmo tempo
        future: Future.wait([
          DatabaseHelper.instance.getDenuncias(),
          getCategorias(),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Snapshot[0] → denuncias
          // Snapshot[1] → categorias
          final denuncias = snapshot.data![0] as List<Map<String, dynamic>>;
          final categorias = snapshot.data![1] as Map<int, String>;

          if (denuncias.isEmpty) {
            return const Center(child: Text('Nenhuma denúncia encontrada.'));
          }

          return ListView.builder(
            itemCount: denuncias.length,
            itemBuilder: (context, index) {
              final denuncia = denuncias[index];
              final titulo = denuncia['titulo'] ?? 'Sem título';
              final descricao = denuncia['descricao'] ?? 'Sem descrição';
              final categoriaId = denuncia['categoria_id'];
              final endereco = denuncia['endereco'] ?? 'Sem endereço';
              final status = denuncia['status'] ?? 'Sem status';

              final categoriaNome = categorias[categoriaId] ?? "Categoria desconhecida";

              return ListTile(
                title: Text("$titulo ($categoriaNome)"),
                subtitle: Text("$descricao \n$endereco \n$status"),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditarDenuncia(
                          usuarioId: usuarioId,
                          denunciaId: denuncia['id'],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CadastroDenuncia(usuarioId: usuarioId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
