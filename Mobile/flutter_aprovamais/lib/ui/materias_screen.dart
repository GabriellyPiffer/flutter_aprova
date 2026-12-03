import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../style/colors.dart';
import '../widgets/app_drawer.dart';

class MateriasScreen extends StatefulWidget {
  final String userName;
  final int userId;

  const MateriasScreen({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<MateriasScreen> createState() => _MateriasScreenState();
}

class _MateriasScreenState extends State<MateriasScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchText = '';
  String _filtroCategoria = 'Todas';
  String _telaAtual = 'materias';

  Map<String, dynamic>? _materiaSelecionada;
  Map<String, dynamic>? _aulaSelecionada;

  final Set<int> _aulasConcluidas = {};
  final Set<int> _aulasSalvando = {};

  bool _carregandoProgresso = true;
  bool _carregandoQuestoes = false;

  late Future<List<dynamic>> _futuroMaterias;
  late Future<List<dynamic>> _futuroTodosConteudos;
  Future<List<dynamic>>? _futuroConteudosMateria;

  // EXERCÍCIOS
  List<Map<String, dynamic>> _questoesExercicio = [];
  int _indiceQuestao = 0;
  int _acertos = 0;
  String? _respostaSelecionada;
  bool _respostaConfirmada = false;
  bool _salvandoResultado = false;

  // ============================================================
  // CONFIGURAÇÃO DA API
  // ============================================================

  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  String get _chaveResultados => 'resultados_exercicios_${widget.userId}';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception(
        'Token de autenticação não encontrado. Faça login novamente.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  @override
  void initState() {
    super.initState();

    _futuroMaterias = _buscarMateriasDoBackend();
    _futuroTodosConteudos = _buscarTodosConteudos();

    _buscarProgressoSalvo();
  }

  // ============================================================
  // MATÉRIAS
  // ============================================================

  Future<List<dynamic>> _buscarMateriasDoBackend() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/materia/listar'), headers: await _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar matérias: ${response.statusCode}');
    }

    final dados = jsonDecode(response.body);

    if (dados is List) return dados;

    if (dados is Map) {
      final lista = dados['materias'] ?? dados['dados'] ?? dados['data'];

      if (lista is List) return lista;
    }

    return [];
  }

  Future<List<dynamic>> _buscarTodosConteudos() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/conteudo/listar'), headers: await _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar conteúdos: ${response.statusCode}');
    }

    final dados = jsonDecode(response.body);

    if (dados is List) return dados;

    if (dados is Map) {
      final lista = dados['conteudos'] ?? dados['dados'] ?? dados['data'];

      if (lista is List) return lista;
    }

    return [];
  }

  Future<List<dynamic>> _buscarConteudosDaMateria(int materiaId) async {
    final uri = Uri.parse(
      '$_baseUrl/conteudo/listar',
    ).replace(queryParameters: {'materiaId': materiaId.toString()});

    final response = await http
        .get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar aulas: ${response.statusCode}');
    }

    final dados = jsonDecode(response.body);

    if (dados is List) return dados;

    if (dados is Map) {
      final lista = dados['conteudos'] ?? dados['dados'] ?? dados['data'];

      if (lista is List) return lista;
    }

    return [];
  }

  void _carregarMaterias() {
    setState(() {
      _futuroMaterias = _buscarMateriasDoBackend();
      _futuroTodosConteudos = _buscarTodosConteudos();

      if (_materiaSelecionada != null) {
        final id = int.tryParse(_materiaSelecionada!['id'].toString());

        if (id != null) {
          _futuroConteudosMateria = _buscarConteudosDaMateria(id);
        }
      }
    });
  }

  // ============================================================
  // PROGRESSO DAS AULAS
  // ============================================================

  Future<void> _buscarProgressoSalvo() async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/progresso-conteudo/listar',
      ).replace(queryParameters: {'usuarioId': widget.userId.toString()});

      final response = await http
          .get(uri, headers: await _headers())
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Erro ao buscar progresso: ${response.statusCode}');
      }

      final dados = jsonDecode(response.body);

      List<dynamic> lista = [];

      if (dados is List) {
        lista = dados;
      } else if (dados is Map) {
        final resultado = dados['progresso'] ?? dados['dados'] ?? dados['data'];

        if (resultado is List) {
          lista = resultado;
        }
      }

      final concluidas = <int>{};

      for (final item in lista) {
        if (item is Map && item['concluido'] == true) {
          final id = int.tryParse(item['conteudoId'].toString());

          if (id != null) {
            concluidas.add(id);
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _aulasConcluidas
          ..clear()
          ..addAll(concluidas);

        _carregandoProgresso = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar progresso: $e');

      if (!mounted) return;

      setState(() {
        _carregandoProgresso = false;
      });
    }
  }

  int _idAula(Map aula) {
    return int.tryParse(aula['id']?.toString() ?? '') ?? 0;
  }

  bool _aulaEstaConcluida(Map aula) {
    return _aulasConcluidas.contains(_idAula(aula));
  }

  Future<void> _alternarConclusao(Map aula) async {
    final id = _idAula(aula);

    if (id <= 0 || _aulasSalvando.contains(id) || _carregandoProgresso) {
      return;
    }

    final estavaConcluida = _aulasConcluidas.contains(id);
    final novoEstado = !estavaConcluida;

    setState(() {
      _aulasSalvando.add(id);

      if (novoEstado) {
        _aulasConcluidas.add(id);
      } else {
        _aulasConcluidas.remove(id);
      }
    });

    try {
      final response = await http
          .put(
            Uri.parse('$_baseUrl/progresso-conteudo/atualizar'),
            headers: await _headers(),
            body: jsonEncode({
              'usuarioId': widget.userId,
              'conteudoId': id,
              'concluido': novoEstado,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(response.body);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            novoEstado
                ? 'Conteúdo concluído e progresso salvo!'
                : 'Conclusão desmarcada!',
          ),
          backgroundColor: novoEstado ? Colors.green : Colors.blueGrey,
        ),
      );

      setState(() {
        _futuroTodosConteudos = _buscarTodosConteudos();

        if (_materiaSelecionada != null) {
          final materiaId = int.tryParse(_materiaSelecionada!['id'].toString());

          if (materiaId != null) {
            _futuroConteudosMateria = _buscarConteudosDaMateria(materiaId);
          }
        }
      });
    } catch (e) {
      debugPrint('Erro ao salvar conclusão: $e');

      if (!mounted) return;

      setState(() {
        if (estavaConcluida) {
          _aulasConcluidas.add(id);
        } else {
          _aulasConcluidas.remove(id);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar seu progresso.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _aulasSalvando.remove(id);
        });
      }
    }
  }

  // ============================================================
  // CATEGORIAS
  // ============================================================

  String _normalizarTexto(String texto) {
    return texto
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c');
  }

  String _obterCategoria(Map materia) {
    final categoriaBanco = materia['categoria']?.toString().trim() ?? '';

    if (categoriaBanco.isNotEmpty) {
      final categoria = _normalizarTexto(categoriaBanco);

      if (categoria.contains('linguagens')) {
        return 'Linguagens';
      }

      if (categoria.contains('matematica')) {
        return 'Matemática';
      }

      if (categoria.contains('humanas')) {
        return 'Ciências Humanas';
      }

      if (categoria.contains('natureza')) {
        return 'Ciências da Natureza';
      }
    }

    final nome = _normalizarTexto(materia['nome']?.toString() ?? '');

    if (nome.contains('portugues') ||
        nome.contains('ingles') ||
        nome.contains('espanhol') ||
        nome.contains('literatura') ||
        nome.contains('redacao')) {
      return 'Linguagens';
    }

    if (nome.contains('matematica')) {
      return 'Matemática';
    }

    if (nome.contains('historia') ||
        nome.contains('geografia') ||
        nome.contains('filosofia') ||
        nome.contains('sociologia')) {
      return 'Ciências Humanas';
    }

    if (nome.contains('biologia') ||
        nome.contains('fisica') ||
        nome.contains('quimica')) {
      return 'Ciências da Natureza';
    }

    return 'Outras';
  }

  // ============================================================
  // CADASTRAR MATÉRIA
  // ============================================================

  void _mostrarDialogoAdicionar() {
    final nomeController = TextEditingController();
    final descricaoController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Cadastrar Nova Matéria',
          style: TextStyle(
            color: Color(0xFF102F55),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(labelText: 'Nome da Matéria'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descricaoController,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF299FD6),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (nomeController.text.trim().isEmpty ||
                  descricaoController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Preencha todos os campos!')),
                );
                return;
              }

              try {
                final response = await http
                    .post(
                      Uri.parse('$_baseUrl/materia/adicionar'),
                      headers: await _headers(),
                      body: jsonEncode({
                        'nome': nomeController.text.trim(),
                        'descricao': descricaoController.text.trim(),
                      }),
                    )
                    .timeout(const Duration(seconds: 30));

<<<<<<< HEAD
                if (!mounted) return;

                if (response.statusCode == 201) {
                  Navigator.pop(dialogContext);

                  _carregarMaterias();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Matéria cadastrada com sucesso!'),
                    ),
                  );
                } else {
                  final dados = jsonDecode(response.body);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        dados['erro'] ??
                            dados['mensagem'] ??
                            'Erro ao cadastrar matéria.',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Erro de conexão: $e')));
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    ).then((_) {
      nomeController.dispose();
      descricaoController.dispose();
    });
  }

  // ============================================================
  // ABRIR MATÉRIA E AULA
  // ============================================================

  void _abrirMateria(Map materia) {
    final id = int.tryParse(materia['id'].toString());

    if (id == null || id <= 0) return;

    setState(() {
      _materiaSelecionada = Map<String, dynamic>.from(materia);
      _aulaSelecionada = null;
      _futuroConteudosMateria = _buscarConteudosDaMateria(id);
      _telaAtual = 'aulas';
    });
  }

  void _abrirConteudo(Map aula) {
    setState(() {
      _aulaSelecionada = Map<String, dynamic>.from(aula);
      _telaAtual = 'conteudo';
    });
  }

  // ============================================================
  // EXERCÍCIOS DA AULA
  // ============================================================

  int _pesoDificuldade(String dificuldade) {
    final valor = _normalizarTexto(dificuldade);

    if (valor.contains('facil')) return 1;
    if (valor.contains('medio') || valor.contains('moderado')) {
      return 2;
    }
    if (valor.contains('dificil')) return 3;

    return 2;
  }

  Future<void> _iniciarExercicios() async {
    if (_aulaSelecionada == null) return;

    final conteudoId = _idAula(_aulaSelecionada!);

    if (conteudoId <= 0) {
      _mostrarMensagem('Não foi possível identificar esta aula.');
      return;
    }

    setState(() {
      _telaAtual = 'exercicios';
      _carregandoQuestoes = true;
      _questoesExercicio = [];
      _indiceQuestao = 0;
      _acertos = 0;
      _respostaSelecionada = null;
      _respostaConfirmada = false;
    });

    try {
      final headers = await _headers();

      // Busca as questões cadastradas.
      final response = await http
          .get(Uri.parse('$_baseUrl/questao/listar'), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Erro ao buscar questões: ${response.statusCode}');
      }

      final dados = jsonDecode(response.body);

      List<dynamic> todasQuestoes = [];

      if (dados is List) {
        todasQuestoes = dados;
      } else if (dados is Map && dados['questoes'] is List) {
        todasQuestoes = dados['questoes'];
      }

      // Seleciona somente as questões da aula aberta.
      final questoesDaAula = todasQuestoes.where((item) {
        if (item is! Map) return false;

        final conteudo = item['conteudo'];

        if (conteudo is! Map) return false;

        return conteudo['id'].toString() == conteudoId.toString();
      }).toList();

      if (questoesDaAula.isEmpty) {
        throw Exception(
          'Ainda não existem questões cadastradas para esta aula.',
        );
      }

      final questoesComGabarito = <Map<String, dynamic>>[];

      // Busca as alternativas de cada questão.
      for (final item in questoesDaAula) {
        final questaoId = item['id'];

        final busca = await http
            .get(
              Uri.parse('$_baseUrl/questao/buscar/$questaoId'),
              headers: headers,
            )
            .timeout(const Duration(seconds: 30));

        if (busca.statusCode != 200) continue;

        final questaoCompleta = jsonDecode(busca.body);

        if (questaoCompleta is! Map) continue;

        final alternativas = questaoCompleta['alternativas'] as List? ?? [];

        final possuiGabarito = alternativas.any(
          (alternativa) => alternativa is Map && alternativa['correta'] == true,
        );

        if (!possuiGabarito || alternativas.length < 2) {
          continue;
        }

        questoesComGabarito.add(Map<String, dynamic>.from(questaoCompleta));
      }

      // Organiza da mais fácil para a mais difícil.
      questoesComGabarito.sort((a, b) {
        final dificuldadeA = _pesoDificuldade(
          a['dificuldade']?.toString() ?? '',
        );

        final dificuldadeB = _pesoDificuldade(
          b['dificuldade']?.toString() ?? '',
        );

        return dificuldadeA.compareTo(dificuldadeB);
      });

      if (!mounted) return;

      if (questoesComGabarito.isEmpty) {
        throw Exception(
          'As questões desta aula ainda não possuem alternativas com gabarito.',
        );
      }

      setState(() {
        _questoesExercicio = questoesComGabarito;
        _carregandoQuestoes = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar exercícios: $e');

      if (!mounted) return;

      setState(() {
        _carregandoQuestoes = false;
        _telaAtual = 'conteudo';
      });

      _mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _letraCorreta(Map questao) {
    final alternativas = questao['alternativas'] as List? ?? [];

    for (final alternativa in alternativas) {
      if (alternativa is Map && alternativa['correta'] == true) {
        return alternativa['ordem']?.toString().toUpperCase() ?? '';
      }
    }

    return '';
  }

  void _selecionarAlternativa(String letra) {
    if (_respostaConfirmada) return;

    setState(() {
      _respostaSelecionada = letra;
    });
  }

  void _confirmarResposta() {
    if (_respostaSelecionada == null || _respostaConfirmada) {
      return;
    }

    final questao = _questoesExercicio[_indiceQuestao];
    final correta = _letraCorreta(questao);

    setState(() {
      _respostaConfirmada = true;

      if (_respostaSelecionada == correta) {
        _acertos++;
      }
    });
  }

  Future<void> _proximaQuestao() async {
    if (_indiceQuestao < _questoesExercicio.length - 1) {
      setState(() {
        _indiceQuestao++;
        _respostaSelecionada = null;
        _respostaConfirmada = false;
      });
    } else {
      await _finalizarExercicios();
    }
  }

  // ============================================================
  // SALVAR RESULTADO NO DISPOSITIVO
  // ============================================================

  Future<void> _finalizarExercicios() async {
    if (_salvandoResultado) return;

    setState(() {
      _salvandoResultado = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final historicoExistente = prefs.getString(_chaveResultados);

      List<dynamic> historico = [];

      if (historicoExistente != null) {
        final decodificado = jsonDecode(historicoExistente);

        if (decodificado is List) {
          historico = decodificado;
        }
      }

      final total = _questoesExercicio.length;

      final porcentagem = total == 0 ? 0 : (_acertos / total * 100).round();

      historico.add({
        'conteudoId': _idAula(_aulaSelecionada!),
        'tituloAula': _aulaSelecionada!['titulo']?.toString() ?? 'Aula',
        'acertos': _acertos,
        'erros': total - _acertos,
        'total': total,
        'porcentagem': porcentagem,
        'data': DateTime.now().toIso8601String(),
      });

      await prefs.setString(_chaveResultados, jsonEncode(historico));

      if (!mounted) return;

      setState(() {
        _salvandoResultado = false;
        _telaAtual = 'resultado';
      });
    } catch (e) {
      debugPrint('Erro ao salvar resultado: $e');

      if (!mounted) return;

      setState(() {
        _salvandoResultado = false;
        _telaAtual = 'resultado';
      });

      _mostrarMensagem(
        'Resultado calculado, mas não foi possível salvar no dispositivo.',
      );
    }
  }

  void _voltarParaAula() {
    setState(() {
      _telaAtual = 'conteudo';
      _questoesExercicio = [];
      _indiceQuestao = 0;
      _acertos = 0;
      _respostaSelecionada = null;
      _respostaConfirmada = false;
    });
  }

  void _mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  // ============================================================
  // TELA DE EXERCÍCIOS
  // ============================================================

  Widget _buildTelaExercicios() {
    if (_carregandoQuestoes) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(color: Color(0xFF299FD6)),
              SizedBox(height: 16),
              Text(
                'Carregando questões da aula...',
                style: TextStyle(color: Color(0xFF607D8B)),
=======

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE7EDF3)),
                borderRadius: BorderRadius.circular(12),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
              ),
            ],
          ),
        ),
      );
    }

    if (_questoesExercicio.isEmpty) {
      return const Center(child: Text('Nenhuma questão disponível.'));
    }

    final questao = _questoesExercicio[_indiceQuestao];

    final alternativas = (questao['alternativas'] as List? ?? [])
        .whereType<Map>()
        .toList();

    alternativas.sort((a, b) {
      return (a['ordem']?.toString() ?? '').compareTo(
        b['ordem']?.toString() ?? '',
      );
    });

    final total = _questoesExercicio.length;
    final numero = _indiceQuestao + 1;
    final correta = _letraCorreta(questao);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _voltarParaAula,
          icon: const Icon(Icons.arrow_back),
          label: const Text('Voltar para a aula'),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF2457C5)),
        ),
        const SizedBox(height: 12),

        const Text(
          'EXERCÍCIOS DA AULA',
          style: TextStyle(
            color: Color(0xFF607D8B),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _aulaSelecionada?['titulo']?.toString() ?? 'Exercícios',
          style: const TextStyle(
            color: Color(0xFF102F55),
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Questão $numero de $total',
              style: const TextStyle(
                color: Color(0xFF102F55),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${(numero / total * 100).round()}%',
              style: const TextStyle(
                color: Color(0xFF2457C5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: numero / total,
            minHeight: 8,
            backgroundColor: const Color(0xFFEDF2F5),
            color: const Color(0xFF299FD6),
          ),
        ),
        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E6ED)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  _etiqueta(
                    questao['dificuldade']?.toString() ?? 'Média',
                    const Color(0xFFEAF1FF),
                    const Color(0xFF2457C5),
                  ),
                  _etiqueta(
                    questao['ano']?.toString() ?? 'Exercício',
                    const Color(0xFFF1F5F9),
                    const Color(0xFF607D8B),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                questao['enunciado']?.toString() ?? 'Enunciado não disponível.',
                style: const TextStyle(
                  color: Color(0xFF102F55),
                  fontSize: 16,
                  height: 1.7,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Selecione uma alternativa:',
          style: TextStyle(
            color: Color(0xFF102F55),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 12),

        ...alternativas.map((alternativa) {
          final letra = alternativa['ordem']?.toString().toUpperCase() ?? '';

          final texto = alternativa['texto']?.toString() ?? '';

          final selecionada = _respostaSelecionada == letra;
          final ehCorreta = letra == correta;

          Color fundo = Colors.white;
          Color borda = const Color(0xFFE0E6ED);
          Color corTexto = const Color(0xFF102F55);

          if (_respostaConfirmada && ehCorreta) {
            fundo = const Color(0xFFE8F7ED);
            borda = Colors.green;
            corTexto = Colors.green.shade800;
          } else if (_respostaConfirmada && selecionada && !ehCorreta) {
            fundo = const Color(0xFFFFEEEE);
            borda = Colors.red;
            corTexto = Colors.red.shade800;
          } else if (selecionada) {
            fundo = const Color(0xFFEDF4FF);
            borda = const Color(0xFF299FD6);
          }

          return InkWell(
            onTap: () => _selecionarAlternativa(letra),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: fundo,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borda,
                  width: selecionada || (_respostaConfirmada && ehCorreta)
                      ? 1.5
                      : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selecionada
                          ? const Color(0xFF2457C5)
                          : const Color(0xFFEDF4FF),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      letra,
                      style: TextStyle(
                        color: selecionada
                            ? Colors.white
                            : const Color(0xFF2457C5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        texto,
                        style: TextStyle(
                          color: corTexto,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  if (_respostaConfirmada && ehCorreta)
                    const Icon(Icons.check_circle, color: Colors.green),
                  if (_respostaConfirmada && selecionada && !ehCorreta)
                    const Icon(Icons.cancel, color: Colors.red),
                ],
              ),
            ),
          );
        }),

        if (_respostaConfirmada) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _respostaSelecionada == correta
                  ? const Color(0xFFE8F7ED)
                  : const Color(0xFFFFEEEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _respostaSelecionada == correta
                  ? 'Muito bem! Você acertou.'
                  : 'Não foi dessa vez. A alternativa correta é $correta.',
              style: TextStyle(
                color: _respostaSelecionada == correta
                    ? Colors.green.shade800
                    : Colors.red.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _respostaConfirmada
                ? _proximaQuestao
                : _respostaSelecionada == null
                ? null
                : _confirmarResposta,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF2457C5),
              disabledBackgroundColor: const Color(0xFFF1F5F9),
              disabledForegroundColor: const Color(0xFF9AA9BA),
              elevation: 0,
              side: const BorderSide(color: Color(0xFFB9D9F5), width: 1.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _respostaConfirmada
                  ? (_indiceQuestao == total - 1
                        ? 'Finalizar exercícios'
                        : 'Próxima questão')
                  : 'Confirmar resposta',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _etiqueta(String texto, Color fundo, Color cor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(color: cor, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  // ============================================================
  // RESULTADO
  // ============================================================

  Widget _buildTelaResultado() {
    final total = _questoesExercicio.length;
    final erros = total - _acertos;

    final porcentagem = total == 0 ? 0 : (_acertos / total * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _voltarParaAula,
          icon: const Icon(Icons.arrow_back),
          label: const Text('Voltar para a aula'),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF2457C5)),
        ),
        const SizedBox(height: 24),

        Center(
          child: Container(
            width: 86,
            height: 86,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF1FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events,
              size: 46,
              color: Color(0xFF2457C5),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'Exercícios finalizados!',
            style: TextStyle(
              color: Color(0xFF102F55),
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _aulaSelecionada?['titulo']?.toString() ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF607D8B), fontSize: 14),
          ),
        ),
        const SizedBox(height: 28),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE0E6ED)),
          ),
          child: Column(
            children: [
              Text(
                '$porcentagem%',
                style: const TextStyle(
                  color: Color(0xFF2457C5),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'DE APROVEITAMENTO',
                style: TextStyle(
                  color: Color(0xFF607D8B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildResultadoCard(
                      'Acertos',
                      '$_acertos',
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildResultadoCard(
                      'Erros',
                      '$erros',
                      Colors.red,
                      Icons.cancel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildResultadoCard(
                'Total de questões',
                '$total',
                const Color(0xFF2457C5),
                Icons.quiz,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _voltarParaAula,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF2457C5),
              elevation: 0,
              side: const BorderSide(color: Color(0xFFB9D9F5), width: 1.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Voltar para a aula',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _iniciarExercicios,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2457C5),
              side: const BorderSide(color: Color(0xFFB9D9F5)),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Refazer exercícios'),
          ),
        ),
      ],
    );
  }

  Widget _buildResultadoCard(
    String titulo,
    String valor,
    Color cor,
    IconData icone,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icone, color: cor, size: 25),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              color: cor,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF607D8B), fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TELA DE MATÉRIAS
  // ============================================================

  Widget _buildTelaMaterias(List<dynamic> materias, List<dynamic> conteudos) {
    final filtradas = materias.where((materia) {
      final nome = materia['nome']?.toString() ?? '';

      final pesquisa = _normalizarTexto(
        nome,
      ).contains(_normalizarTexto(_searchText));

      final categoria = _obterCategoria(materia);

      final categoriaOk =
          _filtroCategoria == 'Todas' || categoria == _filtroCategoria;

      return pesquisa && categoriaOk;
    }).toList();

    if (filtradas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            'Nenhuma matéria encontrada.',
            style: TextStyle(color: Color(0xFF8290A2)),
          ),
        ),
      );
    }

    return Column(
      children: filtradas.map((materia) {
        final aulas = conteudos.where((conteudo) {
          return conteudo['materiaId'].toString() == materia['id'].toString();
        }).toList();

        final concluidas = aulas
            .where((aula) => _aulaEstaConcluida(aula))
            .length;

        final progresso = aulas.isEmpty ? 0.0 : concluidas / aulas.length;

        return InkWell(
          onTap: () => _abrirMateria(materia),
          borderRadius: BorderRadius.circular(12),
          child: Card(
            color: Colors.white,
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE7EDF3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          materia['nome']?.toString() ?? 'Sem nome',
                          style: const TextStyle(
                            color: Color(0xFF102F55),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Color(0xFF2457C5)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    materia['descricao']?.toString() ?? 'Sem descrição',
                    style: const TextStyle(
                      color: Color(0xFF8290A2),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$concluidas de ${aulas.length} conteúdos concluídos',
                        style: const TextStyle(
                          color: Color(0xFF607D8B),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${(progresso * 100).round()}%',
                        style: const TextStyle(
                          color: Color(0xFF2457C5),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 7,
                      value: progresso,
                      backgroundColor: const Color(0xFFEDF2F5),
                      color: const Color(0xFF299FD6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // TELA DE AULAS
  // ============================================================

  Widget _buildTelaAulas() {
    if (_materiaSelecionada == null || _futuroConteudosMateria == null) {
      return const Center(child: Text('Nenhuma matéria selecionada.'));
    }

    return FutureBuilder<List<dynamic>>(
      future: _futuroConteudosMateria,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(35),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF299FD6)),
            ),
          );
        }

        if (snapshot.hasError) {
          return Column(
            children: [
              const Text(
                'Não foi possível carregar os conteúdos.',
                style: TextStyle(color: Color(0xFF8290A2)),
              ),
              TextButton(
                onPressed: () {
                  final id = int.tryParse(
                    _materiaSelecionada!['id'].toString(),
                  );

                  if (id != null) {
                    setState(() {
                      _futuroConteudosMateria = _buscarConteudosDaMateria(id);
                    });
                  }
                },
                child: const Text('Tentar novamente'),
              ),
            ],
          );
        }

        final aulas = snapshot.data ?? [];

        final concluidas = aulas
            .where((aula) => _aulaEstaConcluida(aula))
            .length;

        final progresso = aulas.isEmpty ? 0.0 : concluidas / aulas.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _telaAtual = 'materias';
                });
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Voltar para matérias'),
            ),
            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2457C5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _materiaSelecionada!['nome']?.toString() ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _materiaSelecionada!['descricao']?.toString() ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Seu progresso',
                        style: TextStyle(color: Colors.white),
                      ),
                      Text(
                        '${(progresso * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: progresso,
                      backgroundColor: Colors.white24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$concluidas de ${aulas.length} aulas concluídas',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              'Conteúdos da matéria',
              style: TextStyle(
                color: Color(0xFF102F55),
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (aulas.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Text(
                    'Nenhum conteúdo cadastrado para esta matéria.',
                    style: TextStyle(color: Color(0xFF8290A2)),
                  ),
                ),
              ),

            ...aulas.asMap().entries.map((entry) {
              final aula = Map<String, dynamic>.from(entry.value);
              final concluida = _aulaEstaConcluida(aula);

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE7EDF3)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: concluida
                        ? Colors.green.shade50
                        : const Color(0xFFEDF4FF),
                    child: concluida
                        ? const Icon(Icons.check, color: Colors.green)
                        : Text(
                            aula['ordem']?.toString() ?? '${entry.key + 1}',
                            style: const TextStyle(
                              color: Color(0xFF2457C5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  title: Text(
                    aula['titulo']?.toString() ?? 'Sem título',
                    style: const TextStyle(
                      color: Color(0xFF102F55),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      aula['resumo']?.toString() ??
                          aula['descricao']?.toString() ??
                          'Sem resumo cadastrado',
                      style: const TextStyle(color: Color(0xFF8290A2)),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF2457C5),
                  ),
                  onTap: () => _abrirConteudo(aula),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  // ============================================================
  // TELA DO CONTEÚDO COMPLETO
  // ============================================================

  Widget _buildTelaConteudo() {
    final aula = _aulaSelecionada;

    if (aula == null) {
      return const Center(child: Text('Nenhuma aula selecionada.'));
    }

    final concluida = _aulaEstaConcluida(aula);
    final salvando = _aulasSalvando.contains(_idAula(aula));

    final resumo =
        aula['resumo']?.toString() ?? aula['descricao']?.toString() ?? '';

    final conteudoCompleto = aula['conteudo']?.toString().trim() ?? '';

    final duracao = aula['duracao']?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () {
            setState(() {
              _telaAtual = 'aulas';
            });
          },
          icon: const Icon(Icons.arrow_back),
          label: const Text('Voltar para a matéria'),
        ),
        const SizedBox(height: 10),

        _cardSecao(
          'MATERIAL DE ESTUDO',
          aula['titulo']?.toString() ?? '',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                resumo.isNotEmpty ? resumo : 'Sem resumo cadastrado.',
                style: const TextStyle(
                  color: Color(0xFF102F55),
                  fontSize: 15,
                  height: 1.7,
                ),
              ),
              if (duracao.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Duração: $duracao',
                  style: const TextStyle(color: Color(0xFF607D8B)),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 18),

        _cardSecao(
          'APRENDA MAIS',
          'Conteúdo completo',
          Text(
            conteudoCompleto.isNotEmpty
                ? conteudoCompleto
                : 'O texto completo desta aula ainda não foi cadastrado.',
            style: const TextStyle(
              color: Color(0xFF102F55),
              fontSize: 15,
              height: 1.8,
            ),
          ),
        ),

        const SizedBox(height: 18),

        _cardSecao(
          'PARA FIXAR',
          'Como estudar este conteúdo',
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PassoEstudo(
                numero: '01',
                titulo: 'Leia o conteúdo',
                descricao:
                    'Leia com calma e tente entender os principais conceitos.',
              ),
              SizedBox(height: 12),
              _PassoEstudo(
                numero: '02',
                titulo: 'Revise os pontos principais',
                descricao: 'Volte nas partes em que teve mais dificuldade.',
              ),
              SizedBox(height: 12),
              _PassoEstudo(
                numero: '03',
                titulo: 'Faça os exercícios',
                descricao: 'Pratique para verificar o que você aprendeu.',
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // MARCAR CONTEÚDO COMO CONCLUÍDO
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F9FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7EDF3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FINALIZE SEU ESTUDO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF607D8B),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Terminou de estudar?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F55),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Marque este conteúdo como concluído.',
                style: TextStyle(color: Color(0xFF607D8B)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_carregandoProgresso || salvando)
                      ? null
                      : () => _alternarConclusao(aula),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2457C5),
                    elevation: 0,
                    side: const BorderSide(
                      color: Color(0xFFB9D9F5),
                      width: 1.4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  icon: salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(concluida ? Icons.check_circle : Icons.check),
                  label: Text(
                    salvando
                        ? 'Salvando...'
                        : concluida
                        ? 'Concluído'
                        : 'Marcar como concluído',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // BOTÃO DE EXERCÍCIOS
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE0E6ED)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PRATIQUE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF607D8B),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Teste seus conhecimentos',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102F55),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Responda às questões relacionadas a esta aula e acompanhe seu desempenho.',
                style: TextStyle(color: Color(0xFF607D8B), height: 1.5),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _iniciarExercicios,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2457C5),
                    elevation: 0,
                    side: const BorderSide(
                      color: Color(0xFFB9D9F5),
                      width: 1.4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text(
                    'Fazer exercícios',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cardSecao(String tituloPequeno, String titulo, Widget conteudo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tituloPequeno,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF607D8B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 18),
          conteudo,
        ],
      ),
    );
  }

  // ============================================================
  // FILTROS E MÉTRICAS
  // ============================================================

  Widget _buildChipFiltro(String label) {
    final selecionado = _filtroCategoria == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _filtroCategoria = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selecionado ? const Color(0xFF1E3A8A) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selecionado
                ? const Color(0xFF1E3A8A)
                : const Color(0xFFD4E7FA),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selecionado ? Colors.white : const Color(0xFF1E3A8A),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String titulo,
    String valor,
    IconData icone,
    Color cor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E6ED)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: cor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Color(0xFF607D8B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF102F55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final exibeFiltros = _telaAtual == 'materias';

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      drawer: AppDrawer(
        selectedLabel: 'Matérias',
        userName: widget.userName,
        userId: widget.userId,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            const _TopBar(),
            const SizedBox(height: 28),

            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ORGANIZE SUA PREPARAÇÃO',
                        style: TextStyle(
                          color: Color(0xFF607D8B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Acompanhe seus conteúdos, organize sua rotina e avance nos estudos para o ENEM.',
                        style: TextStyle(
                          color: Color(0xFF8290A2),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEBF3FC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.menu_book,
                    color: Color(0xFF2457C5),
                    size: 28,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // MÉTRICAS
            FutureBuilder<List<dynamic>>(
              future: _futuroMaterias,
              builder: (context, materiasSnapshot) {
                final qtdMaterias = materiasSnapshot.data?.length ?? 0;

                return FutureBuilder<List<dynamic>>(
                  future: _futuroTodosConteudos,
                  builder: (context, conteudosSnapshot) {
                    final conteudos = conteudosSnapshot.data ?? [];

                    final concluidos = conteudos
                        .where((c) => _aulaEstaConcluida(c))
                        .length;

                    final progresso = conteudos.isEmpty
                        ? 0
                        : (concluidos / conteudos.length * 100).round();

                    return Column(
                      children: [
                        _buildMetricCard(
                          'Matérias disponíveis',
                          '$qtdMaterias',
                          Icons.book,
                          const Color(0xFF2457C5),
                        ),
                        const SizedBox(height: 12),
                        _buildMetricCard(
                          'Conteúdos concluídos',
                          '$concluidos',
                          Icons.check_circle,
                          Colors.green,
                        ),
                        const SizedBox(height: 12),
                        _buildMetricCard(
                          'Progresso geral',
                          '$progresso%',
                          Icons.show_chart,
                          Colors.purple,
                        ),
                      ],
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE0E6ED)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (exibeFiltros) ...[
                    const Text(
                      'SEU PLANO DE ESTUDOS',
                      style: TextStyle(
                        color: Color(0xFF607D8B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Área de conhecimento',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF102F55),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Selecione uma matéria para visualizar e acompanhar seus conteúdos.',
                      style: TextStyle(
                        color: Color(0xFF8290A2),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),

                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchText = value;
                        });
                      },
                      style: const TextStyle(color: Color(0xFF102F55)),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF299FD6),
                        ),
                        hintText: 'Buscar matéria...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFFE7EDF3)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildChipFiltro('Todas'),
                        _buildChipFiltro('Linguagens'),
                        _buildChipFiltro('Ciências Humanas'),
                        _buildChipFiltro('Ciências da Natureza'),
                        _buildChipFiltro('Matemática'),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  if (_telaAtual == 'materias')
                    FutureBuilder<List<dynamic>>(
                      future: _futuroMaterias,
                      builder: (context, materiasSnapshot) {
                        if (materiasSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF299FD6),
                            ),
                          );
                        }

                        if (materiasSnapshot.hasError) {
                          return Column(
                            children: [
                              const Text(
                                'Erro ao carregar matérias. Verifique a conexão com o backend.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Color(0xFF8290A2)),
                              ),
                              TextButton(
                                onPressed: _carregarMaterias,
                                child: const Text('Tentar novamente'),
                              ),
                            ],
                          );
                        }

                        return FutureBuilder<List<dynamic>>(
                          future: _futuroTodosConteudos,
                          builder: (context, conteudosSnapshot) {
                            if (conteudosSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF299FD6),
                                ),
                              );
                            }

                            if (conteudosSnapshot.hasError) {
                              return const Text(
                                'Não foi possível carregar os conteúdos.',
                                style: TextStyle(color: Color(0xFF8290A2)),
                              );
                            }

                            return _buildTelaMaterias(
                              materiasSnapshot.data ?? [],
                              conteudosSnapshot.data ?? [],
                            );
                          },
                        );
                      },
                    ),

                  if (_telaAtual == 'aulas') _buildTelaAulas(),

                  if (_telaAtual == 'conteudo') _buildTelaConteudo(),

                  if (_telaAtual == 'exercicios') _buildTelaExercicios(),

                  if (_telaAtual == 'resultado') _buildTelaResultado(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _telaAtual == 'materias'
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF299FD6),
              onPressed: _mostrarDialogoAdicionar,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}

// ============================================================
// PASSOS DE ESTUDO
// ============================================================

class _PassoEstudo extends StatelessWidget {
  final String numero;
  final String titulo;
  final String descricao;

  const _PassoEstudo({
    required this.numero,
    required this.titulo,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            numero,
            style: const TextStyle(
              color: Color(0xFF2457C5),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            descricao,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF607D8B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// BARRA SUPERIOR
// ============================================================

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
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
            const SizedBox(width: 10),
            const Text(
              'Matérias',
              style: TextStyle(
                color: Color(0xFF2457C5),
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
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
    );
  }
}
