import 'package:flutter/material.dart';
import 'package:meu_app/telas/principal.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool isValidEmail(String email) {
    // RegExp simples para validar formato básico de e-mail
    final regex = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    return regex.hasMatch(email);
  }

  bool carregando = false;

  Future<void> salvarUsuarioLocal(Map<String, dynamic> usuario) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("nome", usuario["nome"].trim());
    await prefs.setString("cpf", usuario["cpf"]);
    await prefs.setString("email", usuario["email"]);
    await prefs.setInt("alergeno", usuario["alergeno"]);
    await prefs.setString("endereco", jsonEncode(usuario["endereco"]));
  }

  Future<void> realizarLogin() async {
    final email = emailController.text.trim();
    final senha = senhaController.text.trim();

    // valida o formulário (inclui validação de e-mail e senha)
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => carregando = true);

    final url = Uri.parse(ApiConfig.loginUrl());

    print("🔍 Enviando --> email: '$email' | senha: '$senha'");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "senha": senha}),
      );

      print("🔍 Resposta da API: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse["erro"] == false) {
          await salvarUsuarioLocal(jsonResponse["usuario"]);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeUserPage()),
          );
        } else {
          _mostrarDialogo(jsonResponse["mensagem"]);
        }
      } else {
        _mostrarDialogo("Erro no servidor (${response.statusCode})");
      }
    } catch (e) {
      _mostrarDialogo("Erro na conexão: $e");
    } finally {
      setState(() => carregando = false);
    }
  }

  Future<void> chamarEsqueceuSenha() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _mostrarDialogo("Digite o email primeiro!");
      return;
    }

    if (!isValidEmail(email)) {
      _mostrarDialogo("Email inválido!");
      return;
    }

    final url = Uri.parse(ApiConfig.esqueciSenhaUrl());

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      final jsonResponse = jsonDecode(response.body);
      _mostrarDialogo(jsonResponse['message'] ?? "Solicitação enviada!");
    } catch (e) {
      _mostrarDialogo("Erro ao conectar: $e");
    }
  }

  void _mostrarDialogo(String mensagem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Atenção"),
        content: Text(mensagem),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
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
        title: Image.asset("assets/logo.png", height: 40),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  "Login",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
                ),
                const SizedBox(height: 40),

                // EMAIL
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: "Email:",
                    filled: true,
                    fillColor: Colors.grey[400],
                    border: InputBorder.none,
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Digite o email';
                    if (!isValidEmail(v)) return 'Email inválido';
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // SENHA
                TextFormField(
                  controller: senhaController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: "Senha:",
                    filled: true,
                    fillColor: Colors.grey[400],
                    border: InputBorder.none,
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Digite a senha';
                    return null;
                  },
                ),

                const SizedBox(height: 40),

                // BOTÃO ENTRAR
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE27C73),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    shadowColor: Colors.black,
                    elevation: 6,
                  ),
                  onPressed: carregando ? null : realizarLogin,
                  child: carregando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "ENTRAR",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            letterSpacing: 2,
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // ESQUECEU A SENHA
                GestureDetector(
                  onTap: chamarEsqueceuSenha,
                  child: const Text(
                    "Recuperar senha?",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
