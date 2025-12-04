import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:meu_app/config/api_config.dart';
import 'package:meu_app/telas/login.dart';


// Controllers
final TextEditingController nomeController = TextEditingController();
final TextEditingController emailController = TextEditingController();
final TextEditingController telefoneController = TextEditingController();

// Modelo Alergeno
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

class EditarPerfil extends StatefulWidget {
  const EditarPerfil({super.key});

  @override
  State<EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends State<EditarPerfil> {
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
        final List data = json.decode(response.body);
        setState(() {
          alergenos = data.map((json) => Alergeno.fromJson(json)).toList();
          carregandoAlergenos = false;
        });
      } else {
        mostrarDialogo("Erro ao carregar alergênicos (HTTP ${response.statusCode}).");
      }
    } catch (e) {
      mostrarDialogo("Erro na conexão: $e");
    }
  }

  Future<void> atualizarCadastro() async {
    final nome = nomeController.text.trim();
    final email = emailController.text.trim();
    final telefone = telefoneController.text.trim();

    if (nome.isEmpty ||
        email.isEmpty ||
        telefone.isEmpty ) {
      mostrarDialogo("Preencha todos os campos.");
      return;
    }

    if (selectedAlergeno == null) {
      mostrarDialogo("Selecione um alergeno.");
      return;
    }

      // 🔥 Recuperar CPF do SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final cpf = prefs.getString("cpf") ?? "";

  if (cpf.isEmpty) {
    mostrarDialogo("Erro: CPF não encontrado no dispositivo.");
    return;
  }

    final url = Uri.parse(ApiConfig.atualizarCadastroUrl());

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cpf": cpf,
          "nome": nome,
          "telefone": telefone,
          "email": email,
          "id_alergeno": selectedAlergeno!.id,
        }),
      );

      final jsonResponse = json.decode(response.body);

      if (jsonResponse['erro'] == false) {
        mostrarDialogo("Cadastro atualizado com sucesso!", onOk: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        });
      } else {
        mostrarDialogo(jsonResponse['mensagem'] ?? "Erro no cadastro.");
      }
    } catch (e) {
      mostrarDialogo("Erro ao enviar dados: $e");
    }
  }

  void mostrarDialogo(String mensagem, {VoidCallback? onOk}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Atenção"),
        content: Text(mensagem),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () {
              Navigator.pop(context);
              if (onOk != null) onOk();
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
        title: const Text("Editar Perfil", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const Text(
                "Dados do Perfil",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
              ),
              const SizedBox(height: 30),

              buildCampo("Nome", nomeController),
              buildCampo("Telefone", telefoneController),
              buildCampo("Email", emailController),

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
                      items: alergenos.map((a) {
                        return DropdownMenuItem(value: a, child: Text(a.nome));
                      }).toList(),
                      onChanged: (a) => setState(() => selectedAlergeno = a),
                    ),

              const SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE27C73),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: atualizarCadastro,
                child: const Text(
                  "SALVAR",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
