import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:meu_app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SugestaoService {
  static final String baseUrl = ApiConfig.sugestaoUrl(); // apenas String, não Uri

  static Future<List<String>> buscarPratos() async {
    final prefs = await SharedPreferences.getInstance();
    final alergeno = prefs.getInt("alergeno"); // recupera do login salvo

    if (alergeno == null) {
      throw Exception("Alergeno não encontrado no SharedPreferences");
    }

    final response = await http.post(
      Uri.parse(baseUrl), // aqui sim você transforma em Uri
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"alergeno": alergeno}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data["erro"] == false) {
        List<dynamic> lista = data["pratos"];
        return lista.map((e) => e["nm_prato"].toString()).toList();
      } else {
        throw Exception(data["mensagem"]);
      }
    } else {
      throw Exception("Erro ao buscar sugestões");
    }
  }
}
