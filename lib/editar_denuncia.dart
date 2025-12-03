import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'denuncias.dart';
import 'denuncias_admin.dart';

class EditarDenuncia extends StatefulWidget {
  final int denunciaId;
  final int usuarioId;

  const EditarDenuncia({Key? key, required this.denunciaId, required this.usuarioId}) : super(key: key);

  @override
  _EditarDenunciaState createState() => _EditarDenunciaState();
}

class _EditarDenunciaState extends State<EditarDenuncia> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();

  int? _categoriaSelecionada;
  String _statusSelecionado = "aberta";

  bool carregando = true;
  late Map<String, dynamic> denuncia;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final db = DatabaseHelper.instance;

    denuncia = (await db.getDenuncia(widget.denunciaId)).first;
    final categorias = await db.getCategorias();

    setState(() {
      _tituloController.text = denuncia["titulo"];
      _enderecoController.text = denuncia["endereco"] ?? "";
      _descricaoController.text = denuncia["descricao"] ?? "";

      _categoriaSelecionada = denuncia["categoria_id"];

      _statusSelecionado = denuncia["status"];
      _statusController.text = _statusSelecionado;

      carregando = false;
    });
  }

  Future<void> deletar() async {
    final db = DatabaseHelper.instance;
    await db.deletarDenuncia(widget.denunciaId);

      Navigator.push(context, MaterialPageRoute(
        builder: (context) => DenunciasAdmin(usuarioId: widget.usuarioId),
      ));
      return;
    
  }

  Future<void> salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final db = DatabaseHelper.instance;

    final dados = {
      "titulo": _tituloController.text,
      "endereco": _enderecoController.text,
      "descricao": _descricaoController.text,
      "categoria_id": _categoriaSelecionada,
      "status": _statusSelecionado,
      "atualizado_em": DateTime.now().toString(),
    };

    await db.atualizarDenuncia(widget.denunciaId, dados);

    // se for admin, volta para DenunciasAdmin
    if (widget.usuarioId == 1) {
      Navigator.push(context, MaterialPageRoute(
        builder: (context) => DenunciasAdmin(usuarioId: widget.usuarioId),
      ));
      return;
    }

    Navigator.push(context, MaterialPageRoute(
      builder: (context) => Denuncias(usuarioId: widget.usuarioId),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Editar Denúncia")),
      body: FutureBuilder(
        future: DatabaseHelper.instance.getCategorias(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final categorias = snapshot.data as List<Map<String, dynamic>>;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _tituloController,
                    decoration: const InputDecoration(labelText: "Título"),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Digite um título" : null,
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _enderecoController,
                    decoration: const InputDecoration(labelText: "Endereço"),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _descricaoController,
                    decoration: const InputDecoration(labelText: "Descrição"),
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<int>(
                    value: _categoriaSelecionada,
                    decoration: const InputDecoration(labelText: "Categoria"),
                    items: categorias.map((categoria) {
                      return DropdownMenuItem<int>(
                        value: categoria['id'],
                        child: Text(categoria['nome']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _categoriaSelecionada = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _statusSelecionado,
                    decoration: const InputDecoration(labelText: "Status"),
                    items: const [
                      DropdownMenuItem(
                          value: "pendente", child: Text("Pendente")),
                      DropdownMenuItem(
                          value: "em analise",
                          child: Text("Em analise")),
                      DropdownMenuItem(
                          value: "resolvido", child: Text("Resolvido")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _statusSelecionado = value!;
                        _statusController.text = value;
                      });
                    },
                  ),

                  const SizedBox(height: 32),

                  ElevatedButton(
                    onPressed: salvar,
                    child: const Text("Salvar alterações"),
                  ),

                  const SizedBox(height: 190),

                  ElevatedButton(
                    onPressed: deletar,
                    child: const Text("Deletar denúncia"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 202, 13, 0),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
