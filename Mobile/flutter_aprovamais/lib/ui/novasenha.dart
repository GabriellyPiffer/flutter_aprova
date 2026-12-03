import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../style/app_thema.dart';
import 'login.dart';

class RedefinirSenhaConfirmacaoPage extends StatefulWidget {
  final String? token;

  const RedefinirSenhaConfirmacaoPage({super.key, this.token});

  @override
  State<RedefinirSenhaConfirmacaoPage> createState() =>
      _RedefinirSenhaConfirmacaoPageState();
}

class _RedefinirSenhaConfirmacaoPageState
    extends State<RedefinirSenhaConfirmacaoPage> {
  final TextEditingController _novaSenhaController = TextEditingController();

  final TextEditingController _confirmaSenhaController =
      TextEditingController();

  bool _mostrarNovaSenha = false;
  bool _mostrarConfirmaSenha = false;
  bool _carregando = false;

  String _mensagem = '';
  Color _corMensagem = AppColors.textMedium;

  String? _token;

 final String baseUrl =
    dotenv.env['API_URL'] ?? 'http://192.168.0.133:3000';

  @override
  void initState() {
    super.initState();

    _token = widget.token;

    // No Flutter Web, também tenta obter o token pela URL.
    if (_token == null || _token!.isEmpty) {
      _token = Uri.base.queryParameters['token'];
    }

    if (_token == null || _token!.isEmpty) {
      _mensagem = 'Link de recuperação inválido ou incompleto.';
      _corMensagem = Colors.red;
    }
  }

  Future<void> _redefinirSenha() async {
    final novaSenha = _novaSenhaController.text;
    final confirmaSenha = _confirmaSenhaController.text;

    if (_token == null || _token!.isEmpty) {
      setState(() {
        _mensagem = 'Link de recuperação inválido ou incompleto.';
        _corMensagem = Colors.red;
      });
      return;
    }

    if (novaSenha.isEmpty || confirmaSenha.isEmpty) {
      setState(() {
        _mensagem = 'Preencha os dois campos de senha.';
        _corMensagem = Colors.red;
      });
      return;
    }

    if (novaSenha != confirmaSenha) {
      setState(() {
        _mensagem = 'As senhas não coincidem!';
        _corMensagem = Colors.red;
      });
      return;
    }

    if (novaSenha.length < 8) {
      setState(() {
        _mensagem = 'A senha deve ter pelo menos 8 caracteres.';
        _corMensagem = Colors.red;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagem = 'Atualizando senha...';
      _corMensagem = AppColors.textMedium;
    });

    try {
      final resposta = await http
          .post(
            Uri.parse('$baseUrl/auth/redefinir-senha'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'token': _token, 'novaSenha': novaSenha}),
          )
          .timeout(const Duration(seconds: 20));

      Map<String, dynamic> dados = {};

      try {
        final resultado = jsonDecode(resposta.body);

        if (resultado is Map<String, dynamic>) {
          dados = resultado;
        }
      } catch (_) {
        // Resposta sem JSON.
      }

      if (!mounted) return;

      if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
        setState(() {
          _mensagem = 'Senha alterada com sucesso! Redirecionando...';
          _corMensagem = Colors.green;
        });

        await Future.delayed(const Duration(seconds: 2));

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      } else {
        setState(() {
          _mensagem =
              dados['erro'] ?? dados['message'] ?? 'Erro ao redefinir a senha.';
          _corMensagem = Colors.red;
        });
      }
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _mensagem = 'Erro de conexão com o servidor.';
        _corMensagem = Colors.red;
      });

      debugPrint('Erro ao redefinir senha: $erro');
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _novaSenhaController.dispose();
    _confirmaSenhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokenInvalido = _token == null || _token!.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: 350,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_reset,
                  size: 64,
                  color: AppColors.primaryBlue,
                ),

                const SizedBox(height: 16),

                const Text(
                  'Criar nova senha',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Digite sua nova senha e confirme para atualizar o acesso à sua conta.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textMedium),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: _novaSenhaController,
                  obscureText: !_mostrarNovaSenha,
                  enabled: !_carregando && !tokenInvalido,
                  decoration: InputDecoration(
                    labelText: 'Nova senha',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.primaryBlue,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _mostrarNovaSenha
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.primaryBlue,
                      ),
                      onPressed: () {
                        setState(() {
                          _mostrarNovaSenha = !_mostrarNovaSenha;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _confirmaSenhaController,
                  obscureText: !_mostrarConfirmaSenha,
                  enabled: !_carregando && !tokenInvalido,
                  decoration: InputDecoration(
                    labelText: 'Confirmar nova senha',
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.primaryBlue,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _mostrarConfirmaSenha
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.primaryBlue,
                      ),
                      onPressed: () {
                        setState(() {
                          _mostrarConfirmaSenha = !_mostrarConfirmaSenha;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (_mensagem.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _mensagem,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _corMensagem,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _carregando || tokenInvalido
                        ? null
                        : _redefinirSenha,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _carregando
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Redefinir senha',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                TextButton(
                  onPressed: _carregando
                      ? null
                      : () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                  child: const Text(
                    '← Voltar para o login',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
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
