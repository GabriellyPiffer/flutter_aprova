import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../widgets//app_drawer.dart';

class RedacaoScreen extends StatefulWidget {
  final String userName;
  final int userId;

  const RedacaoScreen({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<RedacaoScreen> createState() => _RedacaoScreenState();
}

class _RedacaoScreenState extends State<RedacaoScreen> {
  final TextEditingController temaController = TextEditingController(
    text: 'Os desafios da saúde mental no Brasil',
  );

  final TextEditingController tituloController = TextEditingController();
  final TextEditingController redacaoController = TextEditingController();

  bool _carregando = false;

  Future<void> _enviarRedacao() async {
    final texto = redacaoController.text.trim();

    if (texto.length < 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A redação precisa ter pelo menos 100 caracteres.'),
        ),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      final baseUrl = dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000';

      final response = await http.post(
        Uri.parse('$baseUrl/redacao/corrigir'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tema': temaController.text,
          'titulo': tituloController.text,
          'texto': texto,
        }),
      );

      // Verifica se a tela continua ativa após a requisição.
      if (!mounted) return;

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body);

        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Correção concluída'),
            content: Text(
              'Nota total: ${dados['notaTotal']}\n\n'
              '${dados['comentarios']}',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao enviar redação (${response.statusCode})'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro de conexão com o servidor.')),
      );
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
    temaController.dispose();
    tituloController.dispose();
    redacaoController.dispose();
    super.dispose();
=======
import '../../widgets/app_drawer.dart';
import '../simulado.dart';

class SimuladoResultadoPage extends StatelessWidget {
  final String modo;
  final String materia;
  final bool usarCronometro;
  final List<Map<String, dynamic>> questoes;
  final List<String?> respostas;

  const SimuladoResultadoPage({
    super.key,
    required this.modo,
    required this.materia,
    required this.usarCronometro,
    required this.questoes,
    required this.respostas,
  });

  int get acertos {
    int total = 0;

    for (int i = 0; i < questoes.length; i++) {
      if (respostas[i] == questoes[i]['correta']) {
        total++;
      }
    }

    return total;
  }

  String get nomeModo {
    switch (modo) {
      case 'completo':
        return 'Simulado Completo';
      case 'materia':
        return 'Matéria: $materia';
      case 'personalizado':
        return 'Simulado Personalizado';
      default:
        return 'Simulado';
    }
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    const Color azul = Color(0xFF2457C5);
    const Color fundo = Color(0xFFF9FBFF);

    return Scaffold(
      backgroundColor: fundo,
      drawer: AppDrawer(
        selectedLabel: 'Redação',
        userName: widget.userName,
        userId: widget.userId,
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: azul,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text(
              'Redação',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
=======
    final percentual = questoes.isEmpty
        ? 0
        : (acertos / questoes.length * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFFEFF3F8),
      drawer: const AppDrawer(selectedLabel: 'Simulado'),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        title: const Text(
          'Resultado',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
<<<<<<< HEAD
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
=======
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
            ),
          ),
        ],
      ),
<<<<<<< HEAD
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ListView(
            children: [
              const Text(
                'Escreva, envie e receba correção por IA nas 5 competências',
                style: TextStyle(fontSize: 15, color: Colors.black),
              ),

              const SizedBox(height: 24),

              // Histórico de redações
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit, color: Colors.white),
                    label: const Text('Escrever redação'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azul,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.history, color: azul),
                    label: const Text(
                      'Histórico',
                      style: TextStyle(color: azul),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      side: const BorderSide(color: Color(0xFFE0E6ED)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Nova redação
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E6ED)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nova redação',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text('Tema', style: TextStyle(color: Colors.black)),

                    const SizedBox(height: 6),

                    TextField(
                      controller: temaController,
                      readOnly: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF5F8FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E6ED),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Título (opcional)',
                      style: TextStyle(color: Colors.black),
                    ),

                    const SizedBox(height: 6),

                    TextField(
                      controller: tituloController,
                      decoration: InputDecoration(
                        hintText: 'Dê um título à sua redação',
                        filled: true,
                        fillColor: const Color(0xFFF5F8FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E6ED),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Sua redação',
                      style: TextStyle(color: Colors.black),
                    ),

                    const SizedBox(height: 6),

                    TextField(
                      controller: redacaoController,
                      maxLines: 10,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText:
                            'Escreva sua redação dissertativa-argumentativa aqui...',
                        filled: true,
                        fillColor: const Color(0xFFF5F8FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E6ED),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: _carregando ? null : _enviarRedacao,
                      icon: const Icon(Icons.send, color: Color(0xFF2457C5)),
                      label: Text(
                        _carregando ? 'Enviando...' : 'Enviar para correção',
                        style: const TextStyle(color: Color(0xFF2457C5)),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: Color(0xFF2457C5)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Escreva pelo menos 100 caracteres para enviar.',
                      style: TextStyle(fontSize: 13, color: Colors.black),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // As 5 competências
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E6ED)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'As 5 competências',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _competenciaItem('1', 'Domínio da norma culta'),
                    _competenciaItem('2', 'Compreensão da proposta'),
                    _competenciaItem('3', 'Argumentação e repertório'),
                    _competenciaItem('4', 'Coesão e coerência'),
                    _competenciaItem('5', 'Proposta de intervenção'),

                    const SizedBox(height: 20),

                    const Text(
                      'Cada competência vale até 200 pontos. '
                      'A IA corrige sua redação e dá feedback detalhado.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black,
                        height: 1.4,
                      ),
                    ),
                  ],
=======
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF223A63), Color(0xFF3E6296)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 54,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Simulado finalizado!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  nomeModo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 22),
                Text(
                  '$percentual%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'de aproveitamento',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _resumoCard(
                  titulo: 'Acertos',
                  valor: '$acertos',
                  cor: Colors.green,
                  icone: Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _resumoCard(
                  titulo: 'Erros',
                  valor: '${questoes.length - acertos}',
                  cor: Colors.red,
                  icone: Icons.cancel_outlined,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                ),
              ),
            ],
          ),
<<<<<<< HEAD
        ),
=======
          const SizedBox(height: 24),
          const Text(
            'Correção das questões',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(questoes.length, (index) {
            final questao = questoes[index];
            final respostaCorreta = questao['correta'] as String;
            final respostaUsuario = respostas[index];
            final acertou = respostaUsuario == respostaCorreta;

            return Card(
              color: Colors.white,
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          acertou ? Icons.check_circle : Icons.cancel,
                          color: acertou ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Questão ${index + 1}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      questao['enunciado'] as String,
                      style: const TextStyle(
                        color: Color(0xFF102F55),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sua resposta: ${respostaUsuario ?? 'Não respondida'}',
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Resposta correta: $respostaCorreta',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF3F8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        questao['resolucao'] as String,
                        style: const TextStyle(
                          color: Color(0xFF102F55),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const SimuladoPage()),
                  (route) => route.isFirst,
                );
              },
              icon: const Icon(Icons.settings_outlined),
              label: const Text(
                'Voltar às configurações',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E6296),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ),
    );
  }

<<<<<<< HEAD
  Widget _competenciaItem(String numero, String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF2457C5),
            child: Text(
              numero,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
=======
  Widget _resumoCard({
    required String titulo,
    required String valor,
    required Color cor,
    required IconData icone,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icone, color: cor, size: 28),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              color: cor,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            titulo,
            style: const TextStyle(color: Color(0xFF5275A6), fontSize: 13),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
          ),
        ],
      ),
    );
  }
}
