import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class NovaAtividadePage extends StatefulWidget {
  final String userName;
  final int userId;

  const NovaAtividadePage({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<NovaAtividadePage> createState() => _NovaAtividadePageState();
}

class _NovaAtividadePageState extends State<NovaAtividadePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();

  DateTime? dataSelecionada;

  bool salvando = false;

  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  @override
  void dispose() {
    tituloController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataSelecionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: 'Selecione a data da atividade',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );

    if (data != null && mounted) {
      setState(() {
        dataSelecionada = data;
      });
    }
  }

  Future<void> _salvarAtividade() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (dataSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data da atividade.')),
      );
      return;
    }

    setState(() {
      salvando = true;
    });

    try {
      final dataFormatada =
          '${dataSelecionada!.year}-'
          '${dataSelecionada!.month.toString().padLeft(2, '0')}-'
          '${dataSelecionada!.day.toString().padLeft(2, '0')}';

      final url = Uri.parse('$_baseUrl/agenda/adicionar');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'titulo': tituloController.text.trim(),
              'data': dataFormatada,
              'usuarioId': widget.userId,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Atividade cadastrada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        String mensagem = 'Não foi possível cadastrar a atividade.';

        try {
          final resposta = jsonDecode(response.body);

          mensagem =
              resposta['erro']?.toString() ??
              resposta['mensagem']?.toString() ??
              mensagem;
        } catch (_) {
          if (response.body.isNotEmpty) {
            mensagem = response.body;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao cadastrar atividade: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          salvando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const azul = Color(0xFF2457C5);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      appBar: AppBar(
        backgroundColor: azul,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Nova Atividade',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                'Adicionar atividade',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F55),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Preencha as informações da sua atividade.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 28),

              TextFormField(
                controller: tituloController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título da atividade',
                  hintText: 'Ex: Estudar Matemática',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFE7EDF3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: azul, width: 2),
                  ),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o título da atividade.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: descricaoController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Descreva o que você precisa estudar...',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFE7EDF3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: azul, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              OutlinedButton.icon(
                onPressed: salvando ? null : _selecionarData,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  dataSelecionada == null
                      ? 'Selecionar data'
                      : 'Data: '
                            '${dataSelecionada!.day.toString().padLeft(2, '0')}/'
                            '${dataSelecionada!.month.toString().padLeft(2, '0')}/'
                            '${dataSelecionada!.year}',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: azul,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                  side: const BorderSide(color: azul),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              ElevatedButton.icon(
                onPressed: salvando ? null : _salvarAtividade,
                icon: salvando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  salvando ? 'Salvando...' : 'Salvar atividade',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: azul,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
