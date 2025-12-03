import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'denuncias.dart';

class CadastroDenuncia extends StatefulWidget {
  final int usuarioId;

  const CadastroDenuncia({Key? key, required this.usuarioId}) : super(key: key);

  @override
  _CadastroDenunciaState createState() => _CadastroDenunciaState();
}

class _CadastroDenunciaState extends State<CadastroDenuncia> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();

  // Categorias
  List<Map<String, dynamic>> categorias = [];
  int? categoriaSelecionada;

  @override
  void initState() {
    super.initState();
    carregarCategorias();
  }

  Future<void> carregarCategorias() async {
    final db = DatabaseHelper.instance;
    final lista = await db.getCategorias();

    setState(() {
      categorias = lista;
    });
  }

  @override
  Widget build(BuildContext context) {
    print("✅Tela de Cadastro de Denuncias");

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportit'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40),
          child: categorias.isEmpty
              ? const CircularProgressIndicator()
              : Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Cadastro de Denúncias",
                        style: TextStyle(fontSize: 24),
                      ),

                      const SizedBox(height: 20),

                      // Botão de imagem (você vai adicionar depois)
                      ElevatedButton(
                        onPressed: () {
                          // TODO: Adicionar função de imagem
                        },
                        child: const Text("Selecione uma imagem"),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _tituloController,
                        decoration: const InputDecoration(
                          labelText: 'Título',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? "Digite um título" : null,
                      ),

                      const SizedBox(height: 20),

                      DropdownButtonFormField<int>(
                        value: categoriaSelecionada,
                        items: categorias.map((categoria) {
                          return DropdownMenuItem<int>(
                            value: categoria['id'],
                            child: Text(categoria['nome']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            categoriaSelecionada = value;
                          });
                        },
                        decoration: const InputDecoration(
                          labelText: 'Categoria',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _descricaoController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Descrição',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? "Digite uma descrição" : null,
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _enderecoController,
                        decoration: const InputDecoration(
                          labelText: 'Endereço',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value!.isEmpty ? "Digite o endereço" : null,
                      ),

                      const SizedBox(height: 5),

                      ElevatedButton(
                        onPressed: () {
                          // TODO: Adicionar função de imagem
                        },
                        child: const Text("Escolher no mapa"),
                      ),

                      const SizedBox(height: 30),

                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            print("✅Denuncia cadastrada");

                            DatabaseHelper.instance.cadastrarDenuncia({
                              'usuario_id': widget.usuarioId,
                              'categoria_id': categoriaSelecionada,
                              'titulo': _tituloController.text,
                              'endereco': _enderecoController.text,
                              'descricao': _descricaoController.text,
                              'latitude': 0.0,
                              'longitude': 0.0,
                              'foto': '',
                              'status': 'Pendente',
                              'criado_em': DateTime.now().toString(),
                              'atualizado_em': DateTime.now().toString(),
                            });

                            print("usuario_id: ${widget.usuarioId} \n categoria_id: $categoriaSelecionada \n titulo: ${_tituloController.text} \n endereco: ${_enderecoController.text} \n descricao: ${_descricaoController.text}");

                            Navigator.push(context, MaterialPageRoute(builder: (context) => Denuncias(usuarioId: widget.usuarioId)),);
                          }
                        },
                        child: const Text("Registrar Denúncia"),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
