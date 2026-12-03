import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../style/app_thema.dart';

class RedefinirSenhaPage extends StatefulWidget {
  const RedefinirSenhaPage({super.key});

  @override
  State<RedefinirSenhaPage> createState() => _RedefinirSenhaPageState();
}

class _RedefinirSenhaPageState extends State<RedefinirSenhaPage> {
  final TextEditingController _emailController = TextEditingController();

  bool _carregando = false;
  String _mensagem = '';
  Color _corMensagem = AppColors.textMedium;

  final String baseUrl = dotenv.env['API_URL'] ?? 'http://localhost:3000';

  Future<void> _enviarEmail() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _mensagem = 'Digite seu endereço de e-mail.';
        _corMensagem = Colors.red;
      });
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      setState(() {
        _mensagem = 'Digite um e-mail válido.';
        _corMensagem = Colors.red;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagem = 'Enviando e-mail de recuperação...';
      _corMensagem = AppColors.textMedium;
    });

    try {
      final resposta = await http
          .post(
            Uri.parse('$baseUrl/auth/esqueci-senha'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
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

      setState(() {
        if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
          _mensagem =
              dados['mensagem'] ??
              'Se o e-mail estiver cadastrado, você receberá as instruções.';
          _corMensagem = Colors.green;
        } else {
          _mensagem =
              dados['erro'] ??
              dados['message'] ??
              'Falha ao enviar o e-mail. Tente novamente.';
          _corMensagem = Colors.red;
        }
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _mensagem = 'Erro de conexão com o servidor.';
        _corMensagem = Colors.red;
      });

      debugPrint('Erro ao solicitar redefinição de senha: $erro');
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
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  Icons.email_outlined,
                  size: 64,
                  color: AppColors.primaryBlue,
                ),

                const SizedBox(height: 16),

                const Text(
                  'Redefinir senha',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Enviaremos um link para você redefinir sua senha.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.textMedium),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_carregando,
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    labelText: 'Endereço de email',
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: 'voce@exemplo.com',
                    hintStyle: const TextStyle(color: Colors.black54),
                    prefixIcon: const Icon(
                      Icons.mail_outline,
                      color: AppColors.primaryBlue,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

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
                    onPressed: _carregando ? null : _enviarEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      disabledBackgroundColor: AppColors.primaryBlue.withValues(
                        alpha: 0.6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _carregando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Enviar link de redefinição',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                TextButton(
                  onPressed: _carregando
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  child: const Text(
                    '← Voltar para a página de login',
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
