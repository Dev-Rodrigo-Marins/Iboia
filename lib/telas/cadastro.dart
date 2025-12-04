import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:meu_app/telas/login.dart';
import 'package:meu_app/config/api_config.dart';

final TextEditingController nomeController = TextEditingController();
final TextEditingController cpfController = TextEditingController();
final TextEditingController emailController = TextEditingController();
final TextEditingController telefoneController = TextEditingController();
final TextEditingController senhaController = TextEditingController();
final TextEditingController confirmarSenhaController = TextEditingController();

// Modelo para alergeno
class Alergeno {
  final int id;
  final String nome;

  Alergeno({required this.id, required this.nome});

  factory Alergeno.fromJson(Map<String, dynamic> json) {
    return Alergeno(
      id: json['id_alergeno'],
      nome: json['nm_alergeno'],
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CadastroPage(),
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  List<Alergeno> alergenos = [];
  Alergeno? selectedAlergeno;
  bool carregandoAlergenos = true;

  @override
  void initState() {
    super.initState();
    carregarAlergenos();
  }

  Future<void> carregarAlergenos() async {
    try {
      final url = Uri.parse(ApiConfig.consultaAlergenosUrl());
      final response = await http.get(url);

      if (response.statusCode == 200) {
        try {
          final List<dynamic> data = json.decode(response.body);
          setState(() {
            alergenos = data.map((json) => Alergeno.fromJson(json)).toList();
            carregandoAlergenos = false;
          });
        } catch (e) {
          mostrarDialogo(context, "Erro ao interpretar os dados recebidos do servidor.");
        }
      } else {
        mostrarDialogo(context, "Erro ao carregar alergênicos (HTTP ${response.statusCode}).");
      }
    } catch (e) {
      mostrarDialogo(context, "Erro na conexão: $e");
    }
  }

  Future<void> realizarCadastro() async {
    final nome = nomeController.text.trim();
    final cpf = cpfController.text.trim();
    final email = emailController.text.trim();
    final telefone = telefoneController.text.trim();
    final senha = senhaController.text;
    final confirmarSenha = confirmarSenhaController.text;

    if (nome.isEmpty ||
        cpf.isEmpty ||
        email.isEmpty ||
        telefone.isEmpty ||
        senha.isEmpty ||
        confirmarSenha.isEmpty) {
      mostrarDialogo(context, "Preencha todos os campos.");
      return;
    }

    if (senha != confirmarSenha) {
      mostrarDialogo(context, "As senhas não coincidem.");
      return;
    }

    if (selectedAlergeno == null) {
      mostrarDialogo(context, "Selecione um alergeno.");
      return;
    }

    final url = Uri.parse(ApiConfig.cadastroUrl());

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nome": nome,
          "cpf": cpf,
          "telefone": telefone,
          "email": email,
          "senha": senha,
          "id_alergeno": selectedAlergeno!.id,
        }),
      );

      if (response.statusCode == 200) {
        try {
          final jsonResponse = json.decode(response.body);
          if (jsonResponse['erro'] == false) {
            mostrarDialogo(context, "Cadastro realizado com sucesso!", onOk: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            });
          } else {
            mostrarDialogo(context, jsonResponse['mensagem'] ?? "Erro no cadastro.");
          }
        } catch (e) {
          mostrarDialogo(context, "Resposta inesperada do servidor:\n${response.body}");
        }
      } else {
        mostrarDialogo(context, "Erro no servidor (HTTP ${response.statusCode}).");
      }
    } catch (e) {
      mostrarDialogo(context, "Erro na conexão: $e");
    }
  }

  void mostrarDialogo(BuildContext context, String mensagem, {VoidCallback? onOk}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Atenção"),
        content: Text(mensagem),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () {
              Navigator.pop(context); // Fecha o diálogo
              if (onOk != null) onOk(); // Executa ação adicional
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEBD6D6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDA080B),
        leading: const Icon(Icons.menu, color: Colors.white),
        title: Image.asset('assets/logo.png', height: 40),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const Text(
                "Cadastro",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
              ),
              const SizedBox(height: 40),

              // Campos
              buildCampo("Nome", nomeController),
              buildCampo("CPF", cpfController),
              buildCampo("Telefone", telefoneController),
              buildCampo("Email", emailController),
              buildCampo("Senha", senhaController, senha: true),
              buildCampo("Confirmar Senha", confirmarSenhaController, senha: true),

              const SizedBox(height: 20),

              carregandoAlergenos
                  ? const CircularProgressIndicator()
                  : DropdownButtonFormField<Alergeno>(
                      value: selectedAlergeno,
                      decoration: InputDecoration(
                        labelText: "Alergeno",
                        filled: true,
                        fillColor: Colors.grey[400],
                        border: InputBorder.none,
                      ),
                      items: alergenos.map((alergeno) {
                        return DropdownMenuItem<Alergeno>(
                          value: alergeno,
                          child: Text(alergeno.nome),
                        );
                      }).toList(),
                      onChanged: (alergeno) {
                        setState(() {
                          selectedAlergeno = alergeno;
                        });
                      },
                    ),
              const SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE27C73),
                  padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  shadowColor: Colors.black,
                  elevation: 6,
                ),
                onPressed: realizarCadastro,
                child: const Text(
                  "CADASTRAR",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCampo(String label, TextEditingController controller, {bool senha = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        obscureText: senha,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[400],
          border: InputBorder.none,
        ),
      ),
    );
  }
}
