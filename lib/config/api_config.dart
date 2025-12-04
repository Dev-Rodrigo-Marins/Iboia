class ApiConfig {
  // Ative/desative conforme ambiente
  static const bool isProd = true; // false = dev, true = produção

  static const String _devUrl = "http://192.168.0.103"; // ip local
  static const String _prodUrl = "http://204.216.132.130"; // ip de produção Oracle Octos


  static String get baseUrl => isProd ? _prodUrl : _devUrl;

  static String loginUrl() => "$baseUrl/login.php";
  static String cadastroUrl() => "$baseUrl/cadastro.php";
  static String sugestaoUrl() => "$baseUrl/sugestao.php";
  static String consultaAlergenosUrl() => "$baseUrl/consulta.php";
  static String esqueciSenhaUrl() => "$baseUrl/esqueceu_senha.php";
  static String atualizarCadastroUrl() => "$baseUrl/atualizar_cadastro.php";
  
  
}
