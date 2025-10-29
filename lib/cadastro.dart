import 'package:flutter/material.dart';
import 'package:reportit/login.dart';
import 'database_helper.dart';

class Cadastro extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmarSenhaController = TextEditingController();
  final TextEditingController _cidadeController = TextEditingController();
  final TextEditingController _bairroController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    print("✅Tela de Cadastro");
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportit'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(50),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text("Cadastro", style: TextStyle(fontSize: 24),),
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _nomeController,
                  decoration: InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira seu nome';
                    }
                    return null;
                  },
                ), 
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira seu email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _senhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, insira sua senha';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _confirmarSenhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirmar Senha',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, confirme sua senha';
                    }
                    if (value != _senhaController.text) {
                      return 'As senhas não coincidem';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _cidadeController,
                  decoration: InputDecoration(
                    labelText: 'Cidade',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16.0,),
                TextFormField(
                  controller: _bairroController,
                  decoration: InputDecoration(
                    labelText: 'Bairro',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16.0,),
                ElevatedButton(onPressed: (){
                  if(_formKey.currentState!.validate()){
                    DatabaseHelper.instance.cadastrarUsuario({
                      'nome': _nomeController.text,
                      'email': _emailController.text,
                      'senha': _senhaController.text,
                      'cidade': _cidadeController.text,
                      'bairro': _bairroController.text,
                      'criado_em': DateTime.now().toIso8601String(),
                      'admin': 0
                    });
                    showDialog(context: context, builder: (context) {
                      print("✅Aviso de Cadastro realizado com sucesso!");
                      return AlertDialog(
                        title: Text("Cadastro realizado com sucesso!"),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Login()));
                            },
                            child: Text("OK"),
                          ),
                        ],
                      );
                    });
                  }
                }, child: Text("Cadastrar"))
              ],
            ) 
          ),
        ),
      ),
    );
  } 
}