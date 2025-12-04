import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:meu_app/telas/perfil.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/menu_bar.dart';
import 'principal.dart';

// Controllers globais (você pode mover para dentro da classe se quiser)
final TextEditingController ruaController = TextEditingController();
final TextEditingController numeroController = TextEditingController();
final TextEditingController cidadeController = TextEditingController();
final TextEditingController cepController = TextEditingController();
final TextEditingController complementoController = TextEditingController();

// Função para recuperar CPF salvo no login
Future<String?> getCPF() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString("cpf");
}

class EnderecoPage extends StatefulWidget {
  const EnderecoPage({super.key});

  @override
  State<EnderecoPage> createState() => _EnderecoPageState();
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color.fromARGB(255, 219, 215, 215),

    // ---------------- MENU LATERAL ----------------
    drawer: Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFFDA080B)),
            child: Text(
              "Menu",
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Meu Perfil"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.map),
            title: const Text("Perfil"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PerfilPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.map),
            title: const Text("Endereço"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EnderecoPage()),
              );
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text("Logout"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, "/login");
            },
          ),
        ],
      ),
    ),
  );
}

class _EnderecoPageState extends State<EnderecoPage> {
  int _currentIndex = 0;

  // Controle do menu inferior
  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    // Navegação entre telas

    if (index == 3) {
      // PERFIL
      Navigator.push(context, MaterialPageRoute(builder: (_) => PerfilPage()));
    }

    if (index == 2) {
      // PEDIDOS
    }

    if (index == 1) {
      // BUSCAR
    }

    if (index == 0) {
      // HOME (já está na home)
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HomeUserPage()),
      );
    }
  }

  // ---------------------------------------------------------
  //                SALVAR ENDEREÇO (CORRIGIDO)
  // ---------------------------------------------------------
  Future<void> salvarEndereco() async {
    final rua = ruaController.text.trim();
    final numero = numeroController.text.trim();
    final cidade = cidadeController.text.trim();
    final cep = cepController.text.trim();
    final complemento = complementoController.text.trim();

    if (rua.isEmpty || numero.isEmpty || cidade.isEmpty || cep.isEmpty) {
      mostrarDialogo(context, "Preencha todos os campos.");
      return;
    }

    final cpf = await getCPF();
    if (cpf == null) {
      mostrarDialogo(context, "Usuário não está logado.");
      return;
    }

    final url = Uri.parse("http://204.216.132.130/endereco.php");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cpf": cpf,
          "rua": rua,
          "numero": numero,
          "cidade": cidade,
          "cep": cep,
          "complemento": complemento,
        }),
      );

      final jsonResponse = json.decode(response.body);

      if (response.statusCode == 200 && jsonResponse['erro'] == false) {
        mostrarDialogo(context, "Endereço salvo com sucesso!");

        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context); // VOLTA PARA O MENU PRINCIPAL
        });
      } else {
        mostrarDialogo(context, jsonResponse['mensagem']);
      }
    } catch (e) {
      mostrarDialogo(context, "Erro na conexão: $e");
    }
  }

  // ---------------------------------------------------------
  //                    MOSTRAR DIÁLOGO
  // ---------------------------------------------------------
  void mostrarDialogo(BuildContext context, String mensagem) {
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

  // ---------------------------------------------------------
  //                      TELA PRINCIPAL
  // ---------------------------------------------------------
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
                "Endereço",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: ruaController,
                decoration: InputDecoration(
                  labelText: "Rua",
                  filled: true,
                  fillColor: Colors.grey[400],
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: numeroController,
                decoration: InputDecoration(
                  labelText: "Número",
                  filled: true,
                  fillColor: Colors.grey[400],
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: cidadeController,
                decoration: InputDecoration(
                  labelText: "Cidade",
                  filled: true,
                  fillColor: Colors.grey[400],
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: cepController,
                decoration: InputDecoration(
                  labelText: "CEP",
                  filled: true,
                  fillColor: Colors.grey[400],
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: complementoController,
                decoration: InputDecoration(
                  labelText: "Complemento",
                  filled: true,
                  fillColor: Colors.grey[400],
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 40),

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
                  elevation: 6,
                ),
                onPressed: salvarEndereco, // <--- CORRIGIDO
                child: const Text(
                  "Atualizar Endereço",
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

      bottomNavigationBar: BottomMenuBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
