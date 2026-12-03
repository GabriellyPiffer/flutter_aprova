import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../style/app_thema.dart';
import '../widgets/greeting_card.dart';
import '../widgets/weekly_chart_card.dart';
import '../widgets/subjects_card.dart';
import '../widgets/app_drawer.dart';
import '../models/dashboard_models.dart';

import 'question_bank.dart';
import 'redacao.dart';
import 'simulado.dart';
import 'agenda.dart';
import 'flashcards.dart';
import 'ia.dart';
import 'materias_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final int userId;

  const HomeScreen({super.key, required this.userName, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String get userName => widget.userName;
  int get userId => widget.userId;

  String get baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  List<SubjectProgress> materias = [];
  bool carregandoMaterias = true;
  String? erroMaterias;
  double progressoGeral = 0;

  List<WeeklyPoint> evolucaoSemanal = [];
  bool carregandoEvolucao = true;
  String? erroEvolucao;

  @override
  void initState() {
    super.initState();
    _carregarTudo();
  }

  Future<String?> _obterToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _headers({bool autenticado = false}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (autenticado) {
      final token = await _obterToken();

      if (token == null || token.isEmpty) {
        throw Exception('Sessão expirada. Faça login novamente.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<void> _carregarTudo() async {
    await Future.wait([
      _carregarProgressoMaterias(),
      _carregarEvolucaoSemanal(),
    ]);
  }

  String _greetingForNow() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Bom dia, bem-vindo de volta';
    if (hour < 18) return 'Boa tarde, bem-vindo de volta';

    return 'Boa noite, bem-vindo de volta';
  }

  List<dynamic> _extrairLista(dynamic body, List<String> chavesPossiveis) {
    if (body is List) return body;

    if (body is Map) {
      for (final chave in chavesPossiveis) {
        if (body[chave] is List) {
          return body[chave] as List;
        }
      }
    }

    return [];
  }

  Future<void> _carregarProgressoMaterias() async {
    if (!mounted) return;

    setState(() {
      carregandoMaterias = true;
      erroMaterias = null;
    });

    try {
      if (userId <= 0) {
        throw Exception('ID do usuário inválido.');
      }

      final headers = await _headers(autenticado: true);

      final respostas = await Future.wait([
        http
            .get(Uri.parse('$baseUrl/materia/listar'), headers: headers)
            .timeout(const Duration(seconds: 30)),
        http
            .get(Uri.parse('$baseUrl/conteudo/listar'), headers: headers)
            .timeout(const Duration(seconds: 30)),
        http
            .get(
              Uri.parse('$baseUrl/progresso-conteudo/listar?usuarioId=$userId'),
              headers: headers,
            )
            .timeout(const Duration(seconds: 30)),
      ]);

      for (final resposta in respostas) {
        if (resposta.statusCode != 200) {
          throw Exception('Erro ${resposta.statusCode}: ${resposta.body}');
        }
      }

      final materiasJson = jsonDecode(respostas[0].body);
      final conteudosJson = jsonDecode(respostas[1].body);
      final progressoJson = jsonDecode(respostas[2].body);

      final listaMaterias = _extrairLista(materiasJson, [
        'materias',
      ]).map((item) => Map<String, dynamic>.from(item)).toList();

      final listaConteudos = _extrairLista(conteudosJson, [
        'conteudos',
      ]).map((item) => Map<String, dynamic>.from(item)).toList();

      final listaProgresso = _extrairLista(progressoJson, [
        'progressos',
        'progresso',
      ]).map((item) => Map<String, dynamic>.from(item)).toList();

      final Set<int> concluidos = {};

      for (final progresso in listaProgresso) {
        final conteudoId = int.tryParse(
          (progresso['conteudoId'] ?? '').toString(),
        );

        if (conteudoId != null && progresso['concluido'] == true) {
          concluidos.add(conteudoId);
        }
      }

      final List<SubjectProgress> resultado = [];

      double somaPorcentagens = 0;
      int quantidadeMaterias = 0;

      for (final materia in listaMaterias) {
        final materiaId = int.tryParse((materia['id'] ?? '').toString());

        if (materiaId == null) continue;

        final conteudosMateria = listaConteudos.where((conteudo) {
          final id = int.tryParse((conteudo['materiaId'] ?? '').toString());

          return id == materiaId;
        }).toList();

        if (conteudosMateria.isEmpty) continue;

        int quantidadeConcluida = 0;

        for (final conteudo in conteudosMateria) {
          final conteudoId = int.tryParse((conteudo['id'] ?? '').toString());

          if (conteudoId != null && concluidos.contains(conteudoId)) {
            quantidadeConcluida++;
          }
        }

        final percentual = quantidadeConcluida / conteudosMateria.length;

        resultado.add(
          SubjectProgress(
            name: materia['nome']?.toString() ?? 'Matéria',
            progress: percentual,
          ),
        );

        somaPorcentagens += percentual;
        quantidadeMaterias++;
      }

      if (!mounted) return;

      setState(() {
        materias = resultado;

        progressoGeral = quantidadeMaterias > 0
            ? somaPorcentagens / quantidadeMaterias
            : 0;

        carregandoMaterias = false;
        erroMaterias = null;
      });
    } catch (e) {
      debugPrint('Erro ao carregar progresso das matérias: $e');

      if (!mounted) return;

      setState(() {
        carregandoMaterias = false;
        erroMaterias = 'Não foi possível carregar o progresso das matérias.';
      });
    }
  }

  Future<void> _carregarEvolucaoSemanal() async {
    if (!mounted) return;

    setState(() {
      carregandoEvolucao = true;
      erroEvolucao = null;
    });

    try {
      if (userId <= 0) {
        throw Exception('ID do usuário inválido.');
      }

      final uri = Uri.parse(
        '$baseUrl/progresso-conteudo/listar',
      ).replace(queryParameters: {'usuarioId': userId.toString()});

      final response = await http
          .get(uri, headers: await _headers(autenticado: true))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Erro ${response.statusCode}: ${response.body}');
      }

      final body = jsonDecode(response.body);

      final lista = _extrairLista(body, ['progressos', 'progresso']);

      final hoje = DateTime.now();

      final inicioSemana = DateTime(
        hoje.year,
        hoje.month,
        hoje.day,
      ).subtract(Duration(days: hoje.weekday - 1));

      final List<double> conclusoesPorDia = List.filled(7, 0);

      for (final item in lista) {
        final progresso = Map<String, dynamic>.from(item);

        if (progresso['concluido'] != true) {
          continue;
        }

        final dataConclusao = progresso['dataConclusao'];

        if (dataConclusao == null) {
          continue;
        }

        final data = DateTime.tryParse(dataConclusao.toString());

        if (data == null) {
          continue;
        }

        final dataLocal = data.toLocal();

        final diaConclusao = DateTime(
          dataLocal.year,
          dataLocal.month,
          dataLocal.day,
        );

        final diferenca = diaConclusao.difference(inicioSemana).inDays;

        if (diferenca >= 0 && diferenca < 7) {
          conclusoesPorDia[diferenca]++;
        }
      }

      const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

      final pontos = List.generate(
        7,
        (index) => WeeklyPoint(dias[index], conclusoesPorDia[index]),
      );

      if (!mounted) return;

      setState(() {
        evolucaoSemanal = pontos;
        carregandoEvolucao = false;
        erroEvolucao = null;
      });
    } catch (e) {
      debugPrint('Erro ao carregar evolução semanal: $e');

      if (!mounted) return;

      setState(() {
        carregandoEvolucao = false;
        erroEvolucao = 'Não foi possível carregar a evolução semanal.';
      });
    }
  }

  void _abrirPagina(BuildContext context, Widget pagina) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pagina)).then((
      _,
    ) {
      _carregarTudo();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      drawer: AppDrawer(
        selectedLabel: 'Início',
        userName: userName,
        userId: userId,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largura = constraints.maxWidth;

            final paddingHorizontal = largura > 1200
                ? 40.0
                : largura > 700
                ? 28.0
                : 16.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1450),
                child: RefreshIndicator(
                  onRefresh: _carregarTudo,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      paddingHorizontal,
                      20,
                      paddingHorizontal,
                      32,
                    ),
                    children: [
                      _TopBar(),

                      const SizedBox(height: 20),

                      GreetingCard(
                        greeting: _greetingForNow(),
                        userName: userName,
                        goalPercent: progressoGeral,
                        hoursDone: '${(progressoGeral * 100).round()}%',
                        hoursTotal: 'concluído',
                        carregando: carregandoMaterias,
                      ),

                      const SizedBox(height: 20),

                      _buildEvolucaoCard(),

                      const SizedBox(height: 20),

                      _AgendaHojeCard(userName: userName, userId: userId),

                      const SizedBox(height: 20),

                      _buildMateriasCard(context),

                      const SizedBox(height: 20),

                      _buildAcessoRapidoCard(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEvolucaoCard() {
    if (carregandoEvolucao) {
      return Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF2457C5)),
        ),
      );
    }

    if (erroEvolucao != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 30),
            const SizedBox(height: 8),
            Text(
              erroEvolucao!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF607D8B), fontSize: 13),
            ),
            TextButton(
              onPressed: _carregarEvolucaoSemanal,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return WeeklyChartCard(data: evolucaoSemanal);
  }

  Widget _buildMateriasCard(BuildContext context) {
    if (carregandoMaterias) {
      return Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF2457C5)),
        ),
      );
    }

    if (erroMaterias != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 30),
            const SizedBox(height: 8),
            Text(
              erroMaterias!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF607D8B), fontSize: 13),
            ),
            TextButton(
              onPressed: _carregarProgressoMaterias,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (materias.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E6ED)),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.menu_book_outlined,
              color: Color(0xFF2457C5),
              size: 32,
            ),
            const SizedBox(height: 10),
            const Text(
              'Nenhuma matéria com conteúdos cadastrados.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF607D8B), fontSize: 13),
            ),
            TextButton(
              onPressed: _carregarProgressoMaterias,
              child: const Text('Atualizar'),
            ),
          ],
        ),
      );
    }

    return SubjectsCard(
      subjects: materias,
      onSeeAll: () {
        _abrirPagina(
          context,
          MateriasScreen(userName: userName, userId: userId),
        );
      },
    );
  }

  Widget _buildAcessoRapidoCard(BuildContext context) {
    return Container(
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
            'ACESSO RÁPIDO',
            style: TextStyle(
              color: Color(0xFF607D8B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'O que você quer fazer?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final colunas = constraints.maxWidth >= 800
                  ? 3
                  : constraints.maxWidth >= 500
                  ? 2
                  : 1;

              final itens = [
                _buildAcessoLink(Icons.help_outline, 'Resolver questões', () {
                  _abrirPagina(
                    context,
                    QuestionBankScreen(userName: userName, userId: userId),
                  );
                }),

                _buildAcessoLink(Icons.edit_outlined, 'Escrever redação', () {
                  _abrirPagina(
                    context,
                    RedacaoScreen(userName: userName, userId: userId),
                  );
                }),

                _buildAcessoLink(Icons.timer_outlined, 'Fazer simulado', () {
                  _abrirPagina(
                    context,
                    SimuladoPage(userName: userName, userId: userId),
                  );
                }),

                _buildAcessoLink(
                  Icons.calendar_today_outlined,
                  'Organizar agenda',
                  () {
                    _abrirPagina(
                      context,
                      AgendaDeEstudosPage(userName: userName, userId: userId),
                    );
                  },
                ),

                _buildAcessoLink(
                  Icons.style_outlined,
                  'Revisar flashcards',
                  () {
                    _abrirPagina(
                      context,
                      FlashcardsPage(userName: userName, userId: userId),
                    );
                  },
                ),

                _buildAcessoLink(
                  Icons.chat_bubble_outline,
                  'Perguntar à IA',
                  () {
                    _abrirPagina(
                      context,
                      IaChatScreen(userName: userName, userId: userId),
                    );
                  },
                ),
              ];

              return GridView.count(
                crossAxisCount: colunas,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: colunas == 1 ? 5.5 : 3.5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 12,
                children: itens,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAcessoLink(IconData icon, String texto, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF2457C5), size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              texto,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                color: Color(0xFF2457C5),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: AppColors.heroGradientStart,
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
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF102F55)),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
      ],
    );
  }
}

class _AgendaHojeCard extends StatefulWidget {
  final String userName;
  final int userId;

  const _AgendaHojeCard({required this.userName, required this.userId});

  @override
  State<_AgendaHojeCard> createState() => _AgendaHojeCardState();
}

class _AgendaHojeCardState extends State<_AgendaHojeCard> {
  static const azul = Color(0xFF2457C5);
  static const texto = Color(0xFF102F55);
  static const cinza = Color(0xFF607D8B);

  String get baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  bool carregando = false;
  String? erro;

  List<Map<String, dynamic>> tarefasHoje = [];

  @override
  void initState() {
    super.initState();
    _carregarTarefasHoje();
  }

  Future<void> _carregarTarefasHoje() async {
    if (!mounted) return;

    if (widget.userId <= 0) {
      setState(() {
        erro = 'ID do usuário inválido.';
        carregando = false;
      });
      return;
    }

    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        throw Exception('Sessão expirada. Faça login novamente.');
      }

      final uri = Uri.parse(
        '$baseUrl/agenda/listar',
      ).replace(queryParameters: {'usuarioId': widget.userId.toString()});

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Erro ${response.statusCode}: ${response.body}');
      }

      final resposta = jsonDecode(response.body);

      final List<dynamic> listaResposta = resposta is List
          ? resposta
          : resposta is Map && resposta['tarefas'] is List
          ? resposta['tarefas'] as List
          : resposta is Map && resposta['agendas'] is List
          ? resposta['agendas'] as List
          : throw Exception('Formato de resposta da agenda inválido.');

      final agora = DateTime.now();

      final List<Map<String, dynamic>> tarefas = listaResposta
          .map<Map<String, dynamic>>((item) {
            final tarefa = Map<String, dynamic>.from(item);

            final data = DateTime.parse(tarefa['data'].toString()).toLocal();

            return {
              ...tarefa,
              'dataConvertida': DateTime(data.year, data.month, data.day),
            };
          })
          .where((tarefa) {
            final data = tarefa['dataConvertida'] as DateTime;

            return data.year == agora.year &&
                data.month == agora.month &&
                data.day == agora.day;
          })
          .toList();

      tarefas.sort((a, b) {
        return (a['horario'] ?? '').toString().compareTo(
          (b['horario'] ?? '').toString(),
        );
      });

      if (!mounted) return;

      setState(() {
        tarefasHoje = tarefas;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = 'Não foi possível carregar as tarefas.';
      });

      debugPrint('Erro ao carregar agenda na Home: $e');
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();

    final dataFormatada =
        '${agora.day.toString().padLeft(2, '0')}/'
        '${agora.month.toString().padLeft(2, '0')}/'
        '${agora.year}';

    return Container(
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
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: azul, size: 21),

              const SizedBox(width: 10),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SUA ROTINA',
                      style: TextStyle(
                        color: cinza,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Agenda de hoje',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: texto,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Atualizar agenda',
                onPressed: carregando ? null : _carregarTarefasHoje,
                icon: const Icon(Icons.refresh, color: azul),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            dataFormatada,
            style: const TextStyle(color: cinza, fontSize: 12),
          ),

          const SizedBox(height: 18),

          if (carregando)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(color: azul, strokeWidth: 2),
              ),
            )
          else if (erro != null)
            Center(
              child: Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 30),

                  const SizedBox(height: 8),

                  Text(
                    erro!,
                    style: const TextStyle(color: cinza, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),

                  TextButton(
                    onPressed: _carregarTarefasHoje,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            )
          else if (tarefasHoje.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 15),
                child: Column(
                  children: [
                    Icon(Icons.event_available, color: azul, size: 36),

                    SizedBox(height: 10),

                    Text(
                      'Nenhuma atividade programada para hoje.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cinza, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            ...tarefasHoje.map((tarefa) {
              final concluida = tarefa['concluida'] == true;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FC),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    Icon(
                      concluida
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: concluida ? Colors.green : azul,
                      size: 21,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tarefa['titulo']?.toString() ?? '',
                            style: TextStyle(
                              color: concluida ? cinza : texto,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              decoration: concluida
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            '${tarefa['materia'] ?? ''} • ${tarefa['tipo'] ?? ''}',
                            style: const TextStyle(color: cinza, fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      tarefa['horario']?.toString() ?? '',
                      style: const TextStyle(
                        color: azul,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AgendaDeEstudosPage(
                      userName: widget.userName,
                      userId: widget.userId,
                    ),
                  ),
                ).then((_) => _carregarTarefasHoje());
              },
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: const Text('Ver agenda completa'),
              style: TextButton.styleFrom(foregroundColor: azul),
            ),
          ),
        ],
      ),
    );
  }
}
