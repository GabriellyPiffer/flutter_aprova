import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/app_drawer.dart';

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
  static const Color azul = Color(0xFF2457C5);
  static const Color fundo = Color(0xFFF9FBFF);
  static const Color texto = Colors.black;
  static const Color borda = Color(0xFFE0E6ED);

  // URL do backend hospedado na Vercel.
  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  // Cabeçalhos com autenticação.
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // TEMAS DAS REDAÇÕES
  final List<String> _temas = [
    'Os desafios da saúde mental no Brasil',
    'Os impactos da inteligência artificial na sociedade',
    'A importância da educação ambiental no Brasil',
    'Os desafios do combate à desigualdade social',
    'A influência das redes sociais na sociedade',
    'A valorização da cultura brasileira',
    'Os desafios da inclusão digital no Brasil',
    'A importância da preservação do meio ambiente',
    'O combate à violência contra a mulher',
    'Os desafios da educação pública brasileira',
  ];

  int _indiceTema = 0;

  late final TextEditingController temaController;

  final TextEditingController tituloController = TextEditingController();

  final TextEditingController redacaoController = TextEditingController();

  bool _carregando = false;
  bool _mostrarHistorico = false;
  bool _dadosCarregados = false;

  // HISTÓRICO
  final List<Map<String, dynamic>> _historico = [];

  // INICIALIZAÇÃO
  @override
  void initState() {
    super.initState();

    temaController = TextEditingController(text: _temas[0]);

    _carregarDados();
  }

  // CARREGAR HISTÓRICO E TEMA SALVOS
  Future<void> _carregarDados() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final historicoSalvo = prefs.getString(
        'historico_redacao_${widget.userId}',
      );

      final indiceSalvo = prefs.getInt('indice_tema_${widget.userId}') ?? 0;

      final List<Map<String, dynamic>> historicoCarregado = [];

      if (historicoSalvo != null) {
        final List<dynamic> dados = jsonDecode(historicoSalvo);

        historicoCarregado.addAll(
          dados.map((item) {
            final redacao = Map<String, dynamic>.from(item);

            redacao['data'] = DateTime.parse(redacao['data'].toString());

            return redacao;
          }),
        );
      }

      if (!mounted) return;

      setState(() {
        _indiceTema = indiceSalvo % _temas.length;

        temaController.text = _temas[_indiceTema];

        _historico
          ..clear()
          ..addAll(historicoCarregado);

        _dadosCarregados = true;
      });
    } catch (e) {
      debugPrint('Erro ao carregar histórico de redações: $e');

      if (!mounted) return;

      setState(() {
        _dadosCarregados = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível carregar o histórico de redações.'),
        ),
      );
    }
  }

  // SALVAR HISTÓRICO NO DISPOSITIVO
  Future<void> _salvarHistorico() async {
    final prefs = await SharedPreferences.getInstance();

    final dados = _historico.map((redacao) {
      return {
        ...redacao,
        'data': (redacao['data'] as DateTime).toIso8601String(),
      };
    }).toList();

    await prefs.setString(
      'historico_redacao_${widget.userId}',
      jsonEncode(dados),
    );
  }

  // MUDAR TEMA AUTOMATICAMENTE
  Future<void> _mudarTema() async {
    _indiceTema = (_indiceTema + 1) % _temas.length;

    temaController.text = _temas[_indiceTema];

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('indice_tema_${widget.userId}', _indiceTema);

    if (mounted) {
      setState(() {});
    }
  }

  // ENVIAR REDAÇÃO PARA CORREÇÃO
  Future<void> _enviarRedacao() async {
    if (!_dadosCarregados) return;

    final textoRedacao = redacaoController.text.trim();

    if (textoRedacao.length < 100) {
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
      final response = await http
          .post(
            Uri.parse('$_baseUrl/redacao/corrigir'),
            headers: await _headers(),
            body: jsonEncode({
              'tema': temaController.text,
              'titulo': tituloController.text,
              'texto': textoRedacao,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final dados = jsonDecode(utf8.decode(response.bodyBytes));

        final nota = dados['notaTotal']?.toString() ?? 'Não informada';

        final comentarios =
            dados['comentarios']?.toString() ?? 'Sem comentários.';

        // ADICIONAR AO HISTÓRICO
        final novaRedacao = {
          'tema': temaController.text,
          'titulo': tituloController.text.trim().isEmpty
              ? 'Sem título'
              : tituloController.text.trim(),
          'texto': textoRedacao,
          'nota': nota,
          'comentarios': comentarios,
          'data': DateTime.now(),
        };

        setState(() {
          _historico.insert(0, novaRedacao);
        });

        // SALVAR HISTÓRICO
        await _salvarHistorico();

        // LIMPAR CAMPOS
        tituloController.clear();
        redacaoController.clear();

        // MUDAR PARA O PRÓXIMO TEMA
        await _mudarTema();

        if (!mounted) return;

        setState(() {
          _mostrarHistorico = true;
        });

        // MOSTRAR RESULTADO DA CORREÇÃO
        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text(
              'Correção concluída',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Nota total: $nota\n\n$comentarios',
              style: const TextStyle(color: Colors.black),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Fechar', style: TextStyle(color: azul)),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erro ao enviar redação (${response.statusCode}): ${response.body}',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Erro ao enviar redação: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro de conexão com o servidor. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  // MOSTRAR DETALHES DA REDAÇÃO
  void _mostrarDetalhes(Map<String, dynamic> redacao) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            redacao['titulo']?.toString() ?? 'Redação',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detalheTexto('Tema', redacao['tema']),
                const SizedBox(height: 12),

                _detalheTexto('Nota total', redacao['nota']),
                const SizedBox(height: 12),

                _detalheTexto('Sua redação', redacao['texto']),
                const SizedBox(height: 12),

                _detalheTexto(
                  'Comentários da correção',
                  redacao['comentarios'],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Fechar', style: TextStyle(color: azul)),
            ),
          ],
        );
      },
    );
  }

  // DETALHES DOS CAMPOS
  Widget _detalheTexto(String titulo, dynamic conteudo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(color: azul, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          conteudo?.toString() ?? '',
          style: const TextStyle(color: Colors.black, height: 1.4),
        ),
      ],
    );
  }

  // FORMATAR DATA
  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final ano = data.year;

    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$ano às $hora:$minuto';
  }

  // LIBERAR CONTROLADORES
  @override
  void dispose() {
    temaController.dispose();
    tituloController.dispose();
    redacaoController.dispose();

    super.dispose();
  }

  // CONSTRUÇÃO DA TELA
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      drawer: AppDrawer(
        selectedLabel: 'Redação',
        userName: widget.userName,
        userId: widget.userId,
      ),

      // CABEÇALHO
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,

        title: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: azul,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Image.asset(
                    'assets/logo2.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.edit, color: Colors.white);
                    },
                  ),
                ),
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Redação',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
                ),
              ),
            ],
          ),
        ),

        actions: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              padding: const EdgeInsets.only(right: 20),
              icon: const Icon(Icons.menu, color: azul, size: 26),
            ),
          ),
        ],

        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: borda),
        ),
      ),

      // CONTEÚDO
      body: SafeArea(
        child: !_dadosCarregados
            ? const Center(child: CircularProgressIndicator(color: azul))
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ListView(
                  children: [
                    const Text(
                      'Escreva, envie e receba correção por IA nas 5 competências',
                      style: TextStyle(fontSize: 15, color: texto),
                    ),

                    const SizedBox(height: 24),

                    // BOTÕES DE NAVEGAÇÃO
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _mostrarHistorico = false;
                            });
                          },
                          icon: const Icon(Icons.edit, color: Colors.white),
                          label: const Text(
                            'Escrever redação',
                            style: TextStyle(color: Colors.white),
                          ),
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

                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _mostrarHistorico = true;
                            });
                          },
                          icon: const Icon(Icons.history, color: azul),
                          label: const Text(
                            'Histórico',
                            style: TextStyle(color: azul),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            side: const BorderSide(color: borda),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // CONTEÚDO DA TELA
                    if (_mostrarHistorico)
                      _buildHistorico()
                    else ...[
                      _buildFormulario(),
                      const SizedBox(height: 20),
                      _buildCompetencias(),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  // FORMULÁRIO DE REDAÇÃO
  Widget _buildFormulario() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nova redação',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: texto,
            ),
          ),

          const SizedBox(height: 16),

          const Text('Tema', style: TextStyle(color: texto)),

          const SizedBox(height: 6),

          TextField(
            controller: temaController,
            readOnly: true,
            style: const TextStyle(color: texto),
            decoration: _decoracaoCampo(hint: ''),
          ),

          const SizedBox(height: 16),

          const Text('Título (opcional)', style: TextStyle(color: texto)),

          const SizedBox(height: 6),

          TextField(
            controller: tituloController,
            style: const TextStyle(color: texto),
            decoration: _decoracaoCampo(hint: 'Dê um título à sua redação'),
          ),

          const SizedBox(height: 16),

          const Text('Sua redação', style: TextStyle(color: texto)),

          const SizedBox(height: 6),

          TextField(
            controller: redacaoController,
            maxLines: 10,
            minLines: 10,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(color: texto, fontSize: 14),
            decoration: _decoracaoCampo(
              hint: 'Escreva sua redação dissertativa-argumentativa aqui...',
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _carregando ? null : _enviarRedacao,
              icon: Icon(
                _carregando ? Icons.hourglass_top : Icons.send,
                color: Colors.white,
              ),
              label: Text(
                _carregando ? 'Enviando...' : 'Enviar para correção',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: azul,
                disabledBackgroundColor: azul.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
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
    );
  }

  // HISTÓRICO NA MESMA TELA
  Widget _buildHistorico() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Histórico de redações',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: texto,
                  ),
                ),
              ),

              Text(
                '${_historico.length} ${_historico.length == 1 ? 'redação' : 'redações'}',
                style: const TextStyle(
                  color: azul,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (_historico.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 15),
              decoration: BoxDecoration(
                color: fundo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.history, size: 42, color: azul),

                  SizedBox(height: 12),

                  Text(
                    'Nenhuma redação corrigida ainda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 6),

                  Text(
                    'Suas redações corrigidas aparecerão aqui.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            ..._historico.map((redacao) {
              return _buildItemHistorico(redacao);
            }),
        ],
      ),
    );
  }

  // ITEM INDIVIDUAL DO HISTÓRICO
  Widget _buildItemHistorico(Map<String, dynamic> redacao) {
    final data = redacao['data'] as DateTime;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: azul.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.description_outlined, color: azul),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      redacao['titulo'].toString(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      redacao['tema'].toString(),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Column(
                children: [
                  const Text(
                    'Nota',
                    style: TextStyle(color: Colors.black54, fontSize: 11),
                  ),

                  Text(
                    redacao['nota'].toString(),
                    style: const TextStyle(
                      color: azul,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            _formatarData(data),
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _mostrarDetalhes(redacao);
              },
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('Ver redação e correção'),
              style: OutlinedButton.styleFrom(
                foregroundColor: azul,
                side: const BorderSide(color: borda),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // AS 5 COMPETÊNCIAS
  Widget _buildCompetencias() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'As 5 competências',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: texto,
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
            style: TextStyle(fontSize: 13, color: texto, height: 1.4),
          ),
        ],
      ),
    );
  }

  // DECORAÇÃO DOS CAMPOS
  InputDecoration _decoracaoCampo({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black54),
      filled: true,
      fillColor: const Color(0xFFF5F8FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borda),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: azul, width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: borda),
      ),
    );
  }

  // ITEM DAS COMPETÊNCIAS
  Widget _competenciaItem(String numero, String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: azul,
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
                color: texto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
