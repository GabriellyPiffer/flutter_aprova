<<<<<<< HEAD
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

=======
import 'package:flutter/material.dart';
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
import '../models/question_model.dart';
import '../widgets/question_card.dart';
import '../widgets/app_drawer.dart';

class QuestionBankScreen extends StatefulWidget {
<<<<<<< HEAD
  final String userName;
  final int userId;

  const QuestionBankScreen({
    super.key,
    required this.userName,
    required this.userId,
  });
=======
  const QuestionBankScreen({super.key});
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
<<<<<<< HEAD
  late Future<List<Question>> _futureQuestions;

  String _filtroSelecionado = 'Todas';
  String _termoBusca = '';

  // Informações salvas localmente.
  final Set<String> _favoritasIds = {};
  final Set<String> _questoesRespondidas = {};
  final Map<String, String> _alternativasSelecionadas = {};
=======
  final List<Question> questions = [
    Question(
      id: '1',
      subject: 'Matemática',
      topic: 'Conjuntos Numéricos',
      difficulty: 'fácil',
      yearAndExam: '2023 • ENEM',
      questionText: 'Qual dos números abaixo é irracional?',
      options: [
        QuestionOption(letter: 'a', text: '3,14'),
        QuestionOption(letter: 'b', text: '√9'),
        QuestionOption(letter: 'c', text: '√2'),
        QuestionOption(letter: 'd', text: '1/4'),
        QuestionOption(letter: 'e', text: '0,5'),
      ],
    ),
    Question(
      id: '2',
      subject: 'Matemática',
      topic: 'Funções do 1º Grau',
      difficulty: 'média',
      yearAndExam: '2022 • ENEM',
      questionText: 'A função f(x) = 2x + 6 tem raiz igual a:',
      options: [
        QuestionOption(letter: 'a', text: 'x = 3'),
        QuestionOption(letter: 'b', text: 'x = -3'),
        QuestionOption(letter: 'c', text: 'x = 6'),
        QuestionOption(letter: 'd', text: 'x = -6'),
        QuestionOption(letter: 'e', text: 'x = 0'),
      ],
    ),
    Question(
      id: '3',
      subject: 'Biologia',
      topic: 'Ecologia',
      difficulty: 'fácil',
      yearAndExam: '2023 • ENEM',
      questionText:
          'Qual das seguintes relações ecológicas é considerada harmônica e interespecífica?',
      options: [
        QuestionOption(letter: 'a', text: 'Canibalismo'),
        QuestionOption(letter: 'b', text: 'Predatismo'),
        QuestionOption(letter: 'c', text: 'Mutualismo'),
        QuestionOption(letter: 'd', text: 'Competição'),
        QuestionOption(letter: 'e', text: 'Parasitismo'),
      ],
    ),
    Question(
      id: '4',
      subject: 'Física',
      topic: 'Cinemática',
      difficulty: 'média',
      yearAndExam: '2024 • FUVEST',
      questionText:
          'Um automóvel desloca-se a uma velocidade constante de 72 km/h. Qual é a sua velocidade expressa em metros por segundo (m/s)?',
      options: [
        QuestionOption(letter: 'a', text: '10 m/s'),
        QuestionOption(letter: 'b', text: '15 m/s'),
        QuestionOption(letter: 'c', text: '20 m/s'),
        QuestionOption(letter: 'd', text: '25 m/s'),
        QuestionOption(letter: 'e', text: '30 m/s'),
      ],
    ),
  ];
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173

  static const Color azul = Color(0xFF1E3A8A);
  static const Color azulMedio = Color(0xFF356DB8);
  static const Color fundo = Color(0xFFF0F7FD);
  static const Color borda = Color(0xFFD4E7FA);

<<<<<<< HEAD
  // Chaves diferentes para cada usuário.
  String get _chaveFavoritas => 'questoes_favoritas_${widget.userId}';

  String get _chaveRespondidas => 'questoes_respondidas_${widget.userId}';

  String get _chaveAlternativas => 'questoes_alternativas_${widget.userId}';

  // URL do backend hospedado na Vercel.
  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  // Cabeçalhos com token de autenticação.
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  @override
  void initState() {
    super.initState();
    _futureQuestions = _inicializarBancoQuestoes();
  }

  // Carrega os dados locais antes de buscar as questões.
  Future<List<Question>> _inicializarBancoQuestoes() async {
    await _carregarDadosLocais();
    return _buscarQuestoesDaApi();
  }

  // Recupera os dados salvos no celular.
  Future<void> _carregarDadosLocais() async {
    final prefs = await SharedPreferences.getInstance();

    _favoritasIds
      ..clear()
      ..addAll(prefs.getStringList(_chaveFavoritas) ?? []);

    _questoesRespondidas
      ..clear()
      ..addAll(prefs.getStringList(_chaveRespondidas) ?? []);

    _alternativasSelecionadas.clear();

    final String? alternativasSalvas = prefs.getString(_chaveAlternativas);

    if (alternativasSalvas != null) {
      try {
        final Map<String, dynamic> dados = jsonDecode(alternativasSalvas);

        dados.forEach((id, alternativa) {
          _alternativasSelecionadas[id] = alternativa.toString();
        });
      } catch (e) {
        debugPrint('Erro ao recuperar alternativas salvas: $e');
      }
    }
  }

  // Salva os favoritos no celular.
  Future<void> _salvarFavoritas() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_chaveFavoritas, _favoritasIds.toList());
  }

  // Salva as questões respondidas no celular.
  Future<void> _salvarRespondidas() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_chaveRespondidas, _questoesRespondidas.toList());
  }

  // Salva a alternativa escolhida para cada questão.
  Future<void> _salvarAlternativas() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _chaveAlternativas,
      jsonEncode(_alternativasSelecionadas),
    );
  }

  // Salva ou remove uma questão dos favoritos.
  Future<void> _alternarFavorito(Question questao) async {
    setState(() {
      questao.isFavorite = !questao.isFavorite;

      if (questao.isFavorite) {
        _favoritasIds.add(questao.id);
      } else {
        _favoritasIds.remove(questao.id);
      }
    });

    await _salvarFavoritas();
  }

  // Registra a alternativa selecionada.
  Future<void> _registrarResposta(Question questao, String alternativa) async {
    setState(() {
      _questoesRespondidas.add(questao.id);
      _alternativasSelecionadas[questao.id] = alternativa;
    });

    await _salvarRespondidas();
    await _salvarAlternativas();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alternativa $alternativa selecionada e salva!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Busca as questões no backend da Vercel.
  Future<List<Question>> _buscarQuestoesDaApi() async {
    try {
      final uri = Uri.parse('$_baseUrl/questao/listar');

      final response = await http
          .get(uri, headers: await _headers())
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Erro ${response.statusCode}: ${response.body}');
      }

      final dynamic dadosJson = jsonDecode(utf8.decode(response.bodyBytes));

      List<dynamic> listaJson;

      if (dadosJson is List) {
        listaJson = dadosJson;
      } else if (dadosJson is Map && dadosJson['questoes'] is List) {
        listaJson = dadosJson['questoes'];
      } else {
        throw Exception('O servidor retornou um formato de questões inválido.');
      }

      final List<Question> questoes = [];

      for (final itemBruto in listaJson) {
        if (itemBruto is! Map) continue;

        final Map<String, dynamic> item = Map<String, dynamic>.from(itemBruto);

        final conteudoBruto = item['conteudo'];

        final Map<String, dynamic> conteudo = conteudoBruto is Map
            ? Map<String, dynamic>.from(conteudoBruto)
            : {};

        final alternativasBrutas = item['alternativas'];

        final List<dynamic> alternativasJson = alternativasBrutas is List
            ? alternativasBrutas
            : [];

        final List<QuestionOption> opcoes = [];

        for (final alternativaBruta in alternativasJson) {
          if (alternativaBruta is! Map) continue;

          final alternativa = Map<String, dynamic>.from(alternativaBruta);

          final String texto = alternativa['texto']?.toString() ?? '';

          if (texto.trim().isEmpty) continue;

          opcoes.add(
            QuestionOption(
              letter: alternativa['ordem']?.toString().toUpperCase() ?? 'A',
              text: texto,
            ),
          );
        }

        opcoes.sort((a, b) => a.letter.compareTo(b.letter));

        final String id = item['id']?.toString() ?? '';

        questoes.add(
          Question(
            id: id,
            subject: item['area']?.toString() ?? 'Geral',
            topic: conteudo['titulo']?.toString() ?? 'Conteúdo não informado',
            difficulty: item['dificuldade']?.toString() ?? 'Não informada',
            yearAndExam:
                '${item['ano']?.toString() ?? 'Ano não informado'} • ENEM',
            questionText: item['enunciado']?.toString() ?? '',
            options: opcoes,

            // Recupera o estado de favorito salvo no celular.
            isFavorite: _favoritasIds.contains(id),
          ),
        );
      }

      return questoes;
    } catch (e) {
      debugPrint('Erro ao buscar questões: $e');
      rethrow;
    }
  }

  // Recarrega as questões.
  void _recarregarQuestoes() {
    setState(() {
      _futureQuestions = _inicializarBancoQuestoes();
    });
  }

  // Aplica os filtros selecionados.
  List<Question> _filtrarQuestoes(List<Question> todas) {
    return todas.where((questao) {
      final termo = _termoBusca.toLowerCase().trim();

      final correspondeBusca =
          questao.questionText.toLowerCase().contains(termo) ||
          questao.subject.toLowerCase().contains(termo) ||
          questao.topic.toLowerCase().contains(termo);

      if (!correspondeBusca) return false;

      if (_filtroSelecionado == 'Favoritas') {
        return _favoritasIds.contains(questao.id);
      }

      if (_filtroSelecionado == 'Respondidas') {
        return _questoesRespondidas.contains(questao.id);
      }

      return true;
    }).toList();
  }

=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
<<<<<<< HEAD
      drawer: AppDrawer(
        selectedLabel: 'Banco de Questões',
        userName: widget.userName,
        userId: widget.userId,
      ),
=======
      drawer: const AppDrawer(selectedLabel: 'Banco de Questões'),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: azul,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: azul.withValues(alpha: 0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Image.asset(
<<<<<<< HEAD
                    'assets/logo2.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                      );
                    },
=======
                    'assets/logo2.png', // 🟦 Caminho da sua logo
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.school_rounded, color: Colors.white),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                  ),
                ),
              ),
              const SizedBox(width: 10),
<<<<<<< HEAD
              const Expanded(
                child: Text(
                  'Banco de Questões',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
=======
              const Text(
                'Banco de Questões',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: azul,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                ),
              ),
            ],
          ),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
<<<<<<< HEAD
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
=======
              onPressed: () => Scaffold.of(context).openDrawer(),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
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
<<<<<<< HEAD
      body: FutureBuilder<List<Question>>(
        future: _futureQuestions,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: azul));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Não foi possível carregar as questões.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF5275A6),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: azul),
                      onPressed: _recarregarQuestoes,
                      child: const Text(
                        'Tentar novamente',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final todasQuestoes = snapshot.data ?? [];
          final questions = _filtrarQuestoes(todasQuestoes);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const Text(
                'Pratique com filtros avançados e acompanhe seu desempenho',
                style: TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  color: Color(0xFF5275A6),
                ),
              ),
              const SizedBox(height: 26),

              _buildFilterSection(),

              const SizedBox(height: 20),

              Text(
                '${questions.length} questão(ões) encontrada(s)',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5275A6),
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 12),

              if (questions.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text(
                      'Nenhuma questão encontrada.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF5275A6), fontSize: 16),
                    ),
                  ),
                )
              else
                ...questions.map(
                  (questao) => QuestionCard(
                    question: questao,
                    onFavoriteToggle: () {
                      _alternarFavorito(questao);
                    },
                    onOptionSelected: (selectedLetter) {
                      _registrarResposta(questao, selectedLetter);
                    },
                  ),
                ),
            ],
          );
        },
=======
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const Text(
            'Pratique com filtros avançados e acompanhe seu desempenho',
            style: TextStyle(
              fontSize: 18,
              height: 1.5,
              color: Color(0xFF5275A6),
            ),
          ),
          const SizedBox(height: 26),
          _buildFilterSection(),
          const SizedBox(height: 20),
          Text(
            '${questions.length} questão(ões) encontrada(s)',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF5275A6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          ...questions.map(
            (q) => QuestionCard(
              question: q,
              onFavoriteToggle: () {
                setState(() => q.isFavorite = !q.isFavorite);
              },
              onOptionSelected: (selectedLetter) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Selecionou a alternativa ($selectedLetter)'),
                  ),
                );
              },
            ),
          ),
        ],
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ),
    );
  }

<<<<<<< HEAD
  // Seção de filtros.
=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filtros',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: azul,
            ),
          ),
          const SizedBox(height: 14),
<<<<<<< HEAD
          TextField(
            onChanged: (value) {
              setState(() {
                _termoBusca = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Buscar questão...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borda),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: borda),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: azulMedio),
              ),
            ),
=======
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar questão...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: borda),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: borda),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list, color: azulMedio),
                label: const Text('Filtros', style: TextStyle(color: azul)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: const BorderSide(color: borda),
                ),
              ),
            ],
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
<<<<<<< HEAD
              _buildCategoryChip('Todas'),
=======
              _buildCategoryChip('Todas', isSelected: true),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
              _buildCategoryChip('Favoritas'),
              _buildCategoryChip('Erradas'),
              _buildCategoryChip('Respondidas'),
            ],
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  // Botões dos filtros.
  Widget _buildCategoryChip(String label) {
    final bool isSelected = _filtroSelecionado == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF60A5FA),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF334155),
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
        ),
      ),
      onSelected: (value) {
        if (label == 'Erradas') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'O filtro de questões erradas depende da correção das respostas.',
              ),
            ),
          );
          return;
        }

        setState(() {
          _filtroSelecionado = label;
        });
      },
    );
  }
}
=======
   Widget _buildCategoryChip(String label, {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: const Color(0xFF60A5FA),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF334155),
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
          ),
        ),
        onSelected: (val) {},
      ),
    );
  }
}
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
