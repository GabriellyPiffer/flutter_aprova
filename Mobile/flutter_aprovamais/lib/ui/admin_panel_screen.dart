import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../style/colors.dart';
import '../widgets/app_drawer.dart';

class AdminPanelScreen extends StatefulWidget {
  final String userName;
  final int userId;

  const AdminPanelScreen({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  String _abaAtiva = 'Questões';

  // URL DO BACKEND
  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  // Controllers: Matéria
  final TextEditingController _nomeMateriaController = TextEditingController();
  final TextEditingController _descMateriaController = TextEditingController();

  List<dynamic> _materiasList = [];
  List<dynamic> _conteudosList = [];

  int? _qConteudoIdSelecionado;
  int? _fcConteudoIdSelecionado;

  // Controllers: Flashcard
  final TextEditingController _fcPerguntaController = TextEditingController();
  final TextEditingController _fcRespostaController = TextEditingController();

  // Controllers: Aula
  final TextEditingController _duracaoController = TextEditingController(
    text: '30 min',
  );
  final TextEditingController _tituloAulaController = TextEditingController();
  final TextEditingController _resumoController = TextEditingController();
  final TextEditingController _conteudoController = TextEditingController();
  final TextEditingController _aulaMateriaController = TextEditingController();

  // Controllers: Questão
  final TextEditingController _qMateriaController = TextEditingController(
    text: 'Matemática',
  );
  final TextEditingController _qAnoController = TextEditingController(
    text: '2024',
  );
  final TextEditingController _qBancaController = TextEditingController(
    text: 'ENEM',
  );
  final TextEditingController _qEnunciadoController = TextEditingController();
  final TextEditingController _qAltAController = TextEditingController();
  final TextEditingController _qAltBController = TextEditingController();
  final TextEditingController _qAltCController = TextEditingController();
  final TextEditingController _qAltDController = TextEditingController();
  final TextEditingController _qAltEController = TextEditingController();
  final TextEditingController _qResolucaoController = TextEditingController();
  final TextEditingController _qExplicacaoController = TextEditingController();

  String _qDificuldade = 'Média';
  String _qCorreta = 'A';

  bool _isLoading = false;
  bool _adminLiberado = false;
  String? _adminToken;

  final TextEditingController _codigoAdminController = TextEditingController();

  Map<String, String> _headers({bool auth = false}) {
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (auth && _adminToken != null && _adminToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_adminToken';
    }

    return headers;
  }

  @override
  void initState() {
    super.initState();
    _carregarMaterias();
    _carregarConteudos();
  }

  // ================= AUTENTICAÇÃO =================

  Future<void> _validarCodigo() async {
    final senha = _codigoAdminController.text.trim();

    if (senha.isEmpty) {
      _mostrarMensagem('Digite o código/senha de administrador!', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/admin/login'),
            headers: _headers(),
            body: jsonEncode({'senha': senha}),
          )
          .timeout(const Duration(seconds: 30));

      final dados = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          dados is Map &&
          dados['token'] != null) {
        if (!mounted) return;

        setState(() {
          _adminToken = dados['token'].toString();
          _adminLiberado = true;
        });

        await Future.wait([_carregarMaterias(), _carregarConteudos()]);

        _mostrarMensagem('Painel liberado com sucesso!', Colors.green);
      } else {
        final msg = (dados is Map && dados['mensagem'] != null)
            ? dados['mensagem'].toString()
            : 'Código inválido!';

        _mostrarMensagem(msg, Colors.red);
      }
    } catch (e) {
      _mostrarMensagem('Erro de conexão ao autenticar: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _sairDoPainel() {
    setState(() {
      _adminLiberado = false;
      _adminToken = null;
      _codigoAdminController.clear();
    });
  }

  // ================= MATÉRIAS - API =================

  Future<void> _carregarMaterias() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/materia/listar'), headers: _headers())
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body);

        if (!mounted) return;

        setState(() {
          _materiasList = _extrairLista(dados, ['materias', 'dados', 'data']);
        });
      } else {
        debugPrint('Erro ao carregar matérias: ${response.body}');
      }
    } catch (e) {
      debugPrint('Erro ao carregar matérias: $e');
    }
  }

  List<dynamic> _extrairLista(dynamic dados, List<String> chaves) {
    if (dados is List) return dados;

    if (dados is Map) {
      for (final chave in chaves) {
        final valor = dados[chave];

        if (valor is List) return valor;
      }
    }

    return [];
  }

  int? _idComoInt(dynamic valor) {
    if (valor is int) return valor;
    return int.tryParse(valor?.toString() ?? '');
  }

  // ================= CONTEÚDOS - API =================

  Future<void> _carregarConteudos() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/conteudo/listar'), headers: _headers())
          .timeout(const Duration(seconds: 30));

      debugPrint(
        'GET /conteudo/listar: '
        '${response.statusCode} ${response.body}',
      );

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body);

        final lista = _extrairLista(dados, [
          'conteudos',
          'conteudo',
          'dados',
          'data',
        ]);

        if (!mounted) return;

        setState(() {
          _conteudosList = lista;

          if (_qConteudoIdSelecionado != null &&
              !_conteudosList.any(
                (item) => _idComoInt(item['id']) == _qConteudoIdSelecionado,
              )) {
            _qConteudoIdSelecionado = null;
          }

          if (_fcConteudoIdSelecionado != null &&
              !_conteudosList.any(
                (item) => _idComoInt(item['id']) == _fcConteudoIdSelecionado,
              )) {
            _fcConteudoIdSelecionado = null;
          }
        });
      } else {
        debugPrint('Erro ao carregar conteúdos: ${response.body}');
      }
    } catch (e) {
      debugPrint('Erro ao carregar conteúdos: $e');
    }
  }

  String _nomeConteudo(dynamic conteudo) {
    if (conteudo is! Map) {
      return 'Conteúdo não informado';
    }

    return (conteudo['titulo'] ?? conteudo['nome'] ?? 'Conteúdo sem título')
        .toString();
  }

  String _nomeMateriaDoConteudo(dynamic conteudo) {
    if (conteudo is! Map) return '';

    final materiaRelacionada = conteudo['materia'];

    if (materiaRelacionada is Map && materiaRelacionada['nome'] != null) {
      return materiaRelacionada['nome'].toString();
    }

    final materiaId = _idComoInt(conteudo['materiaId']);

    if (materiaId != null) {
      for (final materia in _materiasList) {
        if (_idComoInt(materia['id']) == materiaId) {
          return (materia['nome'] ?? '').toString();
        }
      }
    }

    return '';
  }

  Widget _buildSeletorConteudo({
    required int? valorSelecionado,
    required ValueChanged<int?> aoAlterar,
    String titulo = 'Conteúdo',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(titulo),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFB8CBE3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value:
                  _conteudosList.any(
                    (item) => _idComoInt(item['id']) == valorSelecionado,
                  )
                  ? valorSelecionado
                  : null,
              isExpanded: true,
              hint: Text(
                _conteudosList.isEmpty
                    ? 'Nenhum conteúdo cadastrado'
                    : 'Selecione um conteúdo',
                style: const TextStyle(color: Color(0xFF8294AC)),
              ),
              dropdownColor: Colors.white,
              iconEnabledColor: const Color(0xFF2457C5),
              style: const TextStyle(color: Color(0xFF102F55), fontSize: 14),
              items: _conteudosList
                  .map<DropdownMenuItem<int>>((item) {
                    final id = _idComoInt(item['id']);
                    final nome = _nomeConteudo(item);
                    final materia = _nomeMateriaDoConteudo(item);

                    return DropdownMenuItem<int>(
                      value: id,
                      child: Text(
                        materia.isEmpty
                            ? '$nome (ID: $id)'
                            : '$nome • $materia',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  })
                  .where((item) => item.value != null)
                  .toList(),
              onChanged: _conteudosList.isEmpty ? null : aoAlterar,
            ),
          ),
        ),
      ],
    );
  }

  // ================= CADASTRAR MATÉRIA =================

  Future<void> _salvarMateria() async {
    if (_nomeMateriaController.text.trim().isEmpty) {
      _mostrarMensagem('Preencha o nome da matéria!', Colors.redAccent);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/materia/adicionar'),
            headers: _headers(auth: true),
            body: jsonEncode({
              'nome': _nomeMateriaController.text.trim(),
              'descricao': _descMateriaController.text.trim(),
              'cor': '#5B94D3',
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 201) {
        _nomeMateriaController.clear();
        _descMateriaController.clear();

        await _carregarMaterias();
        await _carregarConteudos();

        _mostrarMensagem('Matéria cadastrada com sucesso!', Colors.green);
      } else {
        _mostrarMensagem('Erro ao cadastrar matéria.', Colors.redAccent);

        debugPrint('Resposta matéria: ${response.body}');
      }
    } catch (e) {
      _mostrarMensagem('Erro de conexão: $e', Colors.redAccent);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ================= QUESTÕES + ALTERNATIVAS =================

  Future<int> _salvarAlternativasDaQuestao(int questaoId) async {
    final entradas = <Map<String, String>>[
      {'ordem': 'A', 'texto': _qAltAController.text.trim()},
      {'ordem': 'B', 'texto': _qAltBController.text.trim()},
      {'ordem': 'C', 'texto': _qAltCController.text.trim()},
      {'ordem': 'D', 'texto': _qAltDController.text.trim()},
      {'ordem': 'E', 'texto': _qAltEController.text.trim()},
    ];

    int falhas = 0;

    for (final alt in entradas) {
      final texto = alt['texto']!;

      if (texto.isEmpty) continue;

      final ordem = alt['ordem']!;
      final correta = ordem == _qCorreta;

      try {
        final response = await http
            .post(
              Uri.parse('$_baseUrl/alternativa/adicionar'),
              headers: _headers(auth: true),
              body: jsonEncode({
                'texto': texto,
                'correta': correta,
                'ordem': ordem,
                'questaoId': questaoId,
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode != 201) {
          falhas++;

          debugPrint('Erro alternativa $ordem: ${response.body}');
        }
      } catch (e) {
        falhas++;

        debugPrint('Erro conexão alternativa $ordem: $e');
      }
    }

    return falhas;
  }

  Future<void> _salvarQuestao() async {
    final enunciado = _qEnunciadoController.text.trim();
    final area = _qMateriaController.text.trim();
    final ano = _qAnoController.text.trim();
    final conteudoId = _qConteudoIdSelecionado;

    if (enunciado.isEmpty ||
        area.isEmpty ||
        ano.isEmpty ||
        conteudoId == null) {
      _mostrarMensagem(
        'Selecione o conteúdo e preencha área, ano e enunciado!',
        Colors.redAccent,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/questao/adicionar'),
            headers: _headers(auth: true),
            body: jsonEncode({
              'enunciado': enunciado,
              'dificuldade': _qDificuldade,
              'area': area,
              'ano': ano,
              'conteudoId': conteudoId,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final dados = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final questaoCriada = (dados is Map && dados['questao'] is Map)
            ? dados['questao'] as Map
            : null;

        final rawId = questaoCriada?['id'];

        final questaoId = rawId is int ? rawId : int.tryParse('$rawId');

        int falhasAlternativas = 0;

        if (questaoId != null) {
          falhasAlternativas = await _salvarAlternativasDaQuestao(questaoId);
        }

        setState(() {
          _qConteudoIdSelecionado = null;
        });

        _qEnunciadoController.clear();
        _qAltAController.clear();
        _qAltBController.clear();
        _qAltCController.clear();
        _qAltDController.clear();
        _qAltEController.clear();
        _qResolucaoController.clear();
        _qExplicacaoController.clear();

        if (falhasAlternativas > 0) {
          _mostrarMensagem(
            'Questão salva, mas $falhasAlternativas '
            'alternativa(s) não foram cadastradas.',
            Colors.orange,
          );
        } else {
          _mostrarMensagem(
            'Questão e alternativas cadastradas com sucesso!',
            Colors.green,
          );
        }
      } else {
        final erro = (dados is Map && dados['erro'] != null)
            ? dados['erro'].toString()
            : 'Erro ao cadastrar questão.';

        _mostrarMensagem(erro, Colors.redAccent);

        debugPrint('Resposta questão: ${response.body}');
      }
    } catch (e) {
      _mostrarMensagem('Erro de conexão: $e', Colors.redAccent);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ================= FLASHCARDS =================

  Future<void> _salvarFlashcard() async {
    final pergunta = _fcPerguntaController.text.trim();
    final resposta = _fcRespostaController.text.trim();
    final conteudoId = _fcConteudoIdSelecionado;

    if (pergunta.isEmpty || resposta.isEmpty || conteudoId == null) {
      _mostrarMensagem(
        'Selecione um conteúdo e preencha a pergunta e a resposta!',
        Colors.redAccent,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/flashcards/adicionar'),
            headers: _headers(auth: true),
            body: jsonEncode({
              'pergunta': pergunta,
              'resposta': resposta,
              'conteudoId': conteudoId,
              'ordem': 1,
            }),
          )
          .timeout(const Duration(seconds: 30));

      final dados = response.body.isNotEmpty ? jsonDecode(response.body) : null;

      if (response.statusCode == 201) {
        _fcPerguntaController.clear();
        _fcRespostaController.clear();

        setState(() {
          _fcConteudoIdSelecionado = null;
        });

        _mostrarMensagem('Flashcard cadastrado com sucesso!', Colors.green);
      } else {
        final erro = (dados is Map && dados['erro'] != null)
            ? dados['erro'].toString()
            : 'Erro ao cadastrar flashcard.';

        _mostrarMensagem(erro, Colors.redAccent);

        debugPrint('Resposta flashcard: ${response.body}');
      }
    } catch (e) {
      _mostrarMensagem('Erro de conexão: $e', Colors.redAccent);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ================= AULAS =================

  void _salvarAula() {
    if (_aulaMateriaController.text.trim().isEmpty ||
        _tituloAulaController.text.trim().isEmpty ||
        _duracaoController.text.trim().isEmpty ||
        _resumoController.text.trim().isEmpty ||
        _conteudoController.text.trim().isEmpty) {
      _mostrarMensagem('Preencha todos os campos da aula!', Colors.redAccent);
      return;
    }

    _mostrarMensagem(
      'Os campos da aula estão preenchidos. '
      'Ainda não há rota de aulas no server.js.',
      Colors.orange,
    );
  }

  // ================= MENSAGENS =================

  void _mostrarMensagem(String texto, Color cor) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(texto), backgroundColor: cor));
  }

  // ================= DISPOSE =================

  @override
  void dispose() {
    _nomeMateriaController.dispose();
    _descMateriaController.dispose();

    _fcPerguntaController.dispose();
    _fcRespostaController.dispose();

    _duracaoController.dispose();
    _tituloAulaController.dispose();
    _resumoController.dispose();
    _conteudoController.dispose();
    _aulaMateriaController.dispose();

    _qMateriaController.dispose();
    _qAnoController.dispose();
    _qBancaController.dispose();
    _qEnunciadoController.dispose();
    _qAltAController.dispose();
    _qAltBController.dispose();
    _qAltCController.dispose();
    _qAltDController.dispose();
    _qAltEController.dispose();
    _qResolucaoController.dispose();
    _qExplicacaoController.dispose();

    _codigoAdminController.dispose();

    super.dispose();
  }

  // ================= TELA PRINCIPAL =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      drawer: AppDrawer(
        selectedLabel: 'Painel Admin',
        userName: widget.userName,
        userId: widget.userId,
      ),
      body: SafeArea(
        child: _adminLiberado ? _buildPainel() : _buildTelaCodigo(),
      ),
    );
  }

  Widget _buildPainel() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        // Cabeçalho
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/logo2.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: Color(0xFF102F55)),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Text(
          'Painel de conteúdo',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: Color(0xFF102F55),
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Cadastre questões, flashcards, matérias e aulas da plataforma',
          style: TextStyle(fontSize: 16, color: Color(0xFF526581)),
        ),

        const SizedBox(height: 22),

        // Botões das abas
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildTabButton('Questões', Icons.layers),
            _buildTabButton('Flashcards', Icons.edit_note),
            _buildTabButton('Matérias e aulas', Icons.menu_book),
          ],
        ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _sairDoPainel,
          icon: const Icon(Icons.logout),
          label: const Text('Sair do painel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF526581),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Sessão ativa
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8FF),
            border: Border.all(color: const Color(0xFFE1ECF8)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Icon(Icons.shield_outlined, color: Color(0xFF6C89A9)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sessão de administrador ativa. '
                  'O conteúdo cadastrado aparece imediatamente no site.',
                  style: TextStyle(color: Color(0xFF526581), height: 1.4),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Conteúdo das abas
        if (_abaAtiva == 'Questões') _buildSecaoQuestoes(),

        if (_abaAtiva == 'Flashcards') _buildSecaoFlashcards(),

        if (_abaAtiva == 'Matérias e aulas') _buildSecaoMaterias(),
      ],
    );
  }

  // ================= BOTÕES DAS ABAS =================

  Widget _buildTabButton(String label, IconData icon) {
    final ativo = _abaAtiva == label;

    return InkWell(
      onTap: () {
        setState(() {
          _abaAtiva = label;
        });

        if (label == 'Questões' || label == 'Flashcards') {
          _carregarConteudos();
        } else if (label == 'Matérias e aulas') {
          _carregarMaterias();
          _carregarConteudos();
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: ativo ? const Color(0xFF2457C5) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ativo ? const Color(0xFF2457C5) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: ativo ? Colors.white : const Color(0xFF607D8B),
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ativo ? Colors.white : const Color(0xFF102F55),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CABEÇALHO DOS CARDS =================

  Widget _buildCardHeader(String titulo, IconData icon) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: const Color(0xFFE8F3FF),
          child: Icon(icon, color: const Color(0xFF5B94D3)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: Color(0xFF102F55),
            ),
          ),
        ),
      ],
    );
  }

  // ================= CARD PADRÃO =================

  Widget _buildCard({required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }

  // ================= SEÇÃO: QUESTÕES =================

  Widget _buildSecaoQuestoes() {
    return Column(
      children: [
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Nova questão', Icons.add),

              const SizedBox(height: 20),

              _buildLabel('Área / Matéria'),

              _buildTextField(_qMateriaController, 'Ex.: Matemática'),

              const SizedBox(height: 14),

              _buildSeletorConteudo(
                valorSelecionado: _qConteudoIdSelecionado,
                titulo: 'Conteúdo relacionado',
                aoAlterar: (novoId) {
                  dynamic conteudoSelecionado;

                  for (final item in _conteudosList) {
                    if (_idComoInt(item['id']) == novoId) {
                      conteudoSelecionado = item;
                      break;
                    }
                  }

                  setState(() {
                    _qConteudoIdSelecionado = novoId;

                    if (conteudoSelecionado != null) {
                      final nomeMateria = _nomeMateriaDoConteudo(
                        conteudoSelecionado,
                      );

                      if (nomeMateria.isNotEmpty) {
                        _qMateriaController.text = nomeMateria;
                      }
                    }
                  });
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Dificuldade'),

              _buildDropdown(
                value: _qDificuldade,
                items: const ['Fácil', 'Média', 'Difícil'],
                onChanged: (v) {
                  setState(() {
                    _qDificuldade = v;
                  });
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Ano'),

              _buildTextField(
                _qAnoController,
                'Ano',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 14),

              _buildLabel('Banca (opcional no cadastro atual)'),

              _buildTextField(_qBancaController, 'Banca'),

              const SizedBox(height: 14),

              _buildLabel('Enunciado'),

              _buildTextField(
                _qEnunciadoController,
                'Digite o enunciado da questão',
                maxLines: 5,
              ),

              const SizedBox(height: 14),

              _buildTextField(_qAltAController, 'Texto da alternativa A'),

              const SizedBox(height: 12),

              _buildTextField(_qAltBController, 'Texto da alternativa B'),

              const SizedBox(height: 12),

              _buildTextField(_qAltCController, 'Texto da alternativa C'),

              const SizedBox(height: 12),

              _buildTextField(_qAltDController, 'Texto da alternativa D'),

              const SizedBox(height: 12),

              _buildTextField(_qAltEController, 'Texto da alternativa E'),

              const SizedBox(height: 14),

              _buildLabel('Alternativa correta'),

              _buildDropdown(
                value: _qCorreta,
                items: const ['A', 'B', 'C', 'D', 'E'],
                onChanged: (v) {
                  setState(() {
                    _qCorreta = v;
                  });
                },
              ),

              const SizedBox(height: 14),

              _buildTextField(
                _qResolucaoController,
                'Como chegar à resposta correta',
                maxLines: 4,
              ),

              const SizedBox(height: 14),

              _buildTextField(
                _qExplicacaoController,
                'Detalhamento do conceito (opcional)',
                maxLines: 4,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _salvarQuestao,
                  icon: const Icon(Icons.add),
                  label: const Text('Cadastrar questão'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6CA1DA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= SEÇÃO: FLASHCARDS =================

  Widget _buildSecaoFlashcards() {
    return Column(
      children: [
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Novo flashcard', Icons.add),

              const SizedBox(height: 20),

              _buildSeletorConteudo(
                valorSelecionado: _fcConteudoIdSelecionado,
                titulo: 'Conteúdo relacionado',
                aoAlterar: (novoId) {
                  setState(() {
                    _fcConteudoIdSelecionado = novoId;
                  });
                },
              ),

              const SizedBox(height: 14),

              _buildTextField(
                _fcPerguntaController,
                'Pergunta do card',
                maxLines: 4,
              ),

              const SizedBox(height: 14),

              _buildTextField(
                _fcRespostaController,
                'Resposta do card',
                maxLines: 4,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _salvarFlashcard,
                  icon: const Icon(Icons.add),
                  label: const Text('Cadastrar flashcard'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6CA1DA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= COR DA MATÉRIA =================

  Color _obterCorMateria(dynamic valor) {
    if (valor == null) {
      return const Color(0xFF5B94D3);
    }

    final texto = valor
        .toString()
        .trim()
        .replaceAll('#', '')
        .replaceAll('0x', '');

    try {
      final numero = int.parse(texto, radix: 16);

      return Color(texto.length <= 6 ? 0xFF000000 | numero : numero);
    } catch (_) {
      return const Color(0xFF5B94D3);
    }
  }

  // ================= SEÇÃO: MATÉRIAS E AULAS =================

  Widget _buildSecaoMaterias() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nova matéria
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Nova matéria', Icons.add),

              const SizedBox(height: 20),

              _buildLabel('Nome da matéria'),

              _buildTextField(_nomeMateriaController, 'Ex.: Atualidades'),

              const SizedBox(height: 18),

              _buildLabel('Descrição (opcional)'),

              _buildTextField(_descMateriaController, 'Descrição', maxLines: 4),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _salvarMateria,
                  icon: const Icon(Icons.add),
                  label: const Text('Cadastrar matéria'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6CA1DA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Nova aula
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardHeader('Nova aula', Icons.menu_book),

              const SizedBox(height: 20),

              _buildLabel('Matéria'),

              _buildTextField(_aulaMateriaController, 'Nome da matéria'),

              const SizedBox(height: 14),

              _buildLabel('Duração'),

              _buildTextField(_duracaoController, 'Ex.: 30 min'),

              const SizedBox(height: 14),

              _buildLabel('Título da aula'),

              _buildTextField(_tituloAulaController, 'Título da aula'),

              const SizedBox(height: 14),

              _buildLabel('Resumo'),

              _buildTextField(_resumoController, 'Resumo da aula', maxLines: 3),

              const SizedBox(height: 14),

              _buildLabel('Conteúdo completo'),

              _buildTextField(
                _conteudoController,
                'Digite o conteúdo completo da aula',
                maxLines: 6,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _salvarAula,
                  icon: const Icon(Icons.add),
                  label: const Text('Cadastrar aula'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6CA1DA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Matérias cadastradas
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Matérias cadastradas (${_materiasList.length})',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F55),
                ),
              ),

              const SizedBox(height: 15),

              if (_materiasList.isEmpty)
                const Text(
                  'Nenhuma matéria cadastrada ainda.',
                  style: TextStyle(color: Color(0xFF64748B)),
                )
              else
                ..._materiasList.map(
                  (materia) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: _obterCorMateria(materia['cor']),
                      child: const Icon(Icons.menu_book, color: Colors.white),
                    ),
                    title: Text(
                      materia['nome']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF102F55),
                      ),
                    ),
                    subtitle: Text(materia['descricao']?.toString() ?? ''),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= LABEL =================

  Widget _buildLabel(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF102F55),
        ),
      ),
    );
  }

  // ================= DROPDOWN =================

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB8CBE3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          iconEnabledColor: const Color(0xFF2457C5),
          style: const TextStyle(
            color: Color(0xFF102F55),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: const TextStyle(
                  color: Color(0xFF102F55),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (novoValor) {
            if (novoValor != null) {
              onChanged(novoValor);
            }
          },
        ),
      ),
    );
  }

  // ================= CAMPO DE TEXTO =================

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Color(0xFF102F55), fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6CA1DA), width: 1.5),
        ),
      ),
    );
  }

  // ================= TELA DE CÓDIGO =================

  Widget _buildTelaCodigo() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryColor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset('assets/logo2.png', fit: BoxFit.contain),
                  ),
                ),
                Builder(
                  builder: (context) {
                    return IconButton(
                      onPressed: () {
                        Scaffold.of(context).openDrawer();
                      },
                      icon: const Icon(
                        Icons.menu,
                        size: 28,
                        color: Color(0xFF102F55),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          Container(height: 1, color: const Color(0xFFD7DEE7)),

          Container(
            width: double.infinity,
            color: const Color(0xFFEEF4FA),
            child: Column(
              children: [
                const SizedBox(height: 80),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD7E4F2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: const Color(0xFF244D91),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Área do administrador',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF102F55),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Informe o código de administrador para liberar '
                        'o painel de cadastro de conteúdo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Color(0xFF4A6285),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Código do administrador',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF334E75),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: _codigoAdminController,
                        obscureText: true,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Digite o código',
                          hintStyle: const TextStyle(color: Color(0xFF8294AC)),
                          prefixIcon: const Icon(
                            Icons.shield_outlined,
                            color: Color(0xFF8294AC),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF4F8FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFC9D9EC),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFC9D9EC),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFF5B94D3),
                              width: 2,
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _validarCodigo(),
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _validarCodigo,
                          icon: const Icon(
                            Icons.lock_outline,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Acessar painel',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: const Color(0xFF6CA1DA),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Apenas administradores possuem este código.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF607D9A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Voltar ao perfil'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF48658F),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
