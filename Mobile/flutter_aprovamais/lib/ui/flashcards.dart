import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../style/colors.dart';
import '../widgets/app_drawer.dart';
import '../widgets/flashcard.dart';

class FlashcardsPage extends StatefulWidget {
  final String userName;
  final int userId;

  const FlashcardsPage({
    super.key,
    required this.userName,
    required this.userId,
  });

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  String filtro = 'Todas';
  String materiaSelecionada = 'Todas as matérias';

<<<<<<< HEAD
  late Future<List<dynamic>> _futuroFlashcards;

  final Set<int> _favoritos = {};
  final Set<int> _aprendidos = {};

  List<String> _materiasDisponiveis = [];

  String get _baseUrl {
    final url = dotenv.env['API_URL'];

    if (url == null || url.trim().isEmpty) {
      throw Exception('API_URL não configurada no arquivo .env.');
    }

    return url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  @override
  void initState() {
    super.initState();
    _futuroFlashcards = _buscarFlashcardsDoBackend();
  }

  Future<String?> _obterToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _headers() async {
    final headers = <String, String>{'Content-Type': 'application/json'};

    final token = await _obterToken();

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  void _carregarFlashcards() {
    setState(() {
      _futuroFlashcards = _buscarFlashcardsDoBackend();
    });
  }

  Future<List<dynamic>> _buscarFlashcardsDoBackend() async {
    try {
      final headers = await _headers();

      // Busca os flashcards
      final urlFlashcards = Uri.parse('$_baseUrl/flashcards/listar');

      debugPrint('Buscando flashcards: $urlFlashcards');

      final responseFlashcards = await http
          .get(urlFlashcards, headers: headers)
          .timeout(const Duration(seconds: 30));

      debugPrint('Status flashcards: ${responseFlashcards.statusCode}');
      debugPrint('Resposta flashcards: ${responseFlashcards.body}');

      if (responseFlashcards.statusCode != 200) {
        throw Exception(
          'Erro ao carregar flashcards. Código: ${responseFlashcards.statusCode}',
        );
      }

      final dynamic dados = jsonDecode(responseFlashcards.body);

      List<dynamic> listaFlashcards;

      if (dados is List) {
        listaFlashcards = dados;
      } else if (dados is Map && dados['flashcards'] is List) {
        listaFlashcards = dados['flashcards'];
      } else {
        throw Exception('Formato de resposta dos flashcards inválido.');
      }

      // Busca todas as matérias cadastradas
      final Map<String, String> nomesMaterias = {};

      try {
        final urlMaterias = Uri.parse('$_baseUrl/materia/listar');

        final responseMaterias = await http
            .get(urlMaterias, headers: headers)
            .timeout(const Duration(seconds: 30));

        debugPrint('Status matérias: ${responseMaterias.statusCode}');
        debugPrint('Resposta matérias: ${responseMaterias.body}');

        if (responseMaterias.statusCode == 200) {
          final dynamic dadosMaterias = jsonDecode(responseMaterias.body);

          List<dynamic> listaMaterias = [];

          if (dadosMaterias is List) {
            listaMaterias = dadosMaterias;
          } else if (dadosMaterias is Map &&
              dadosMaterias['materias'] is List) {
            listaMaterias = dadosMaterias['materias'];
          }

          for (final materia in listaMaterias) {
            if (materia is Map) {
              final id = materia['id']?.toString();
              final nome = materia['nome']?.toString();

              if (id != null && nome != null && nome.isNotEmpty) {
                nomesMaterias[id] = nome;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Erro ao buscar matérias: $e');
      }

      // Organiza os nomes das matérias
      final Set<String> materiasEncontradas = {...nomesMaterias.values};

      // Organiza os flashcards
      final flashcardsOrganizados = listaFlashcards.map((item) {
        final flashcard = Map<String, dynamic>.from(item);
        final conteudo = flashcard['conteudo'];

        String nomeMateria = 'Geral';

        if (conteudo is Map) {
          final materiaRelacionada = conteudo['materia'];

          if (materiaRelacionada is Map && materiaRelacionada['nome'] != null) {
            nomeMateria = materiaRelacionada['nome'].toString();
          } else {
            final materiaId = conteudo['materiaId']?.toString();

            if (materiaId != null && nomesMaterias.containsKey(materiaId)) {
              nomeMateria = nomesMaterias[materiaId]!;
            }
          }
        }

        if (nomeMateria != 'Geral') {
          materiasEncontradas.add(nomeMateria);
        }

        final int id = int.tryParse(flashcard['id'].toString()) ?? 0;

        return {
          'id': id,
          'subject': nomeMateria,
          'question': flashcard['pergunta']?.toString() ?? '',
          'answer': flashcard['resposta']?.toString() ?? '',
          'explanation':
              flashcard['explicacao']?.toString() ??
              'Sem explicação adicional.',
          'aprendido': _aprendidos.contains(id),
          'favorito': _favoritos.contains(id),
        };
      }).toList();

      materiasEncontradas.remove('Geral');

      if (mounted) {
        setState(() {
          _materiasDisponiveis = materiasEncontradas.toList()..sort();
        });
      }

      return flashcardsOrganizados;
    } catch (e) {
      debugPrint('Erro ao buscar flashcards: $e');
      rethrow;
    }
  }

  void _alternarFavorito(Map<String, dynamic> card) {
    final int id = card['id'] as int;

    setState(() {
      if (_favoritos.contains(id)) {
        _favoritos.remove(id);
        card['favorito'] = false;
      } else {
        _favoritos.add(id);
        card['favorito'] = true;
      }
    });
  }

  void _marcarComoAprendido(Map<String, dynamic> card) {
    final int id = card['id'] as int;

    setState(() {
      _aprendidos.add(id);
      card['aprendido'] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
=======
  final List<Map<String, dynamic>> flashcards = [
    {
      'subject': 'Matemática',
      'question': 'O que é uma função?',
      'answer':
          'É uma relação que associa cada elemento de um conjunto a exatamente um elemento de outro conjunto.',
      'explanation':
          'No ENEM, funções aparecem em situações do cotidiano, como gráficos, preços e crescimento.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Português',
      'question': 'O que é uma oração?',
      'answer':
          'É um enunciado organizado em torno de um verbo ou locução verbal.',
      'explanation':
          'Identificar os verbos ajuda a reconhecer orações e analisar períodos simples e compostos.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'História',
      'question': 'Quando ocorreu a Independência do Brasil?',
      'answer': 'Em 7 de setembro de 1822.',
      'explanation':
          'Dom Pedro proclamou a Independência, rompendo os vínculos políticos com Portugal.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Geografia',
      'question': 'O que é globalização?',
      'answer':
          'É o processo de integração econômica, cultural, social e tecnológica entre países.',
      'explanation':
          'No ENEM, aparece em questões sobre comércio internacional, tecnologia e desigualdade.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Biologia',
      'question': 'Qual é a função da mitocôndria?',
      'answer':
          'Produzir a maior parte do ATP utilizado pela célula na respiração celular.',
      'explanation':
          'O ATP fornece energia para diversas atividades celulares.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Química',
      'question': 'O que é uma ligação covalente?',
      'answer':
          'É uma ligação química formada pelo compartilhamento de pares de elétrons.',
      'explanation':
          'Ocorre geralmente entre átomos de elementos não metálicos.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Inglês',
      'question': 'O que são cognatos?',
      'answer':
          'São palavras de idiomas diferentes que possuem origem e significado semelhantes.',
      'explanation':
          'Exemplo: “important”, em inglês, e “importante”, em português.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Literatura',
      'question': 'Qual é uma característica do Modernismo brasileiro?',
      'answer':
          'A valorização da identidade nacional e a liberdade de expressão artística.',
      'explanation':
          'A Semana de Arte Moderna de 1922 foi um marco do Modernismo no Brasil.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Redação',
      'question': 'Quais são as partes básicas de uma redação do ENEM?',
      'answer': 'Introdução, desenvolvimento e conclusão.',
      'explanation':
          'A conclusão deve apresentar uma proposta de intervenção que respeite os direitos humanos.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Filosofia',
      'question': 'O que é ética?',
      'answer':
          'É a reflexão sobre os princípios e valores que orientam as ações humanas.',
      'explanation':
          'Questões de ética envolvem responsabilidade, justiça, liberdade e convivência social.',
      'aprendido': false,
      'favorito': false,
    },
    {
      'subject': 'Sociologia',
      'question': 'O que é desigualdade social?',
      'answer':
          'É a distribuição desigual de recursos, direitos e oportunidades na sociedade.',
      'explanation':
          'Pode envolver diferenças de renda e de acesso à educação, saúde e moradia.',
      'aprendido': false,
      'favorito': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtrados = flashcards.where((card) {
      if (filtro == 'Revisões pendentes' && card['aprendido']) {
        return false;
      }

      if (filtro == 'Favoritas' && !card['favorito']) {
        return false;
      }

      if (materiaSelecionada != 'Todas as matérias' &&
          card['subject'] != materiaSelecionada) {
        return false;
      }

      return true;
    }).toList();

    final aprendidos = flashcards
        .where((card) => card['aprendido'] == true)
        .length;

    final pendentes = flashcards
        .where((card) => card['aprendido'] == false)
        .length;

>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(
        selectedLabel: 'Flashcards',
        userName: widget.userName,
        userId: widget.userId,
      ),
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: _futuroFlashcards,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF299FD6)),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off, size: 48, color: Colors.red[400]),
                      const SizedBox(height: 12),
                      Text(
                        'Erro ao carregar flashcards.\n'
                        'Verifique sua conexão com o backend.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[700], fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _carregarFlashcards,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
              );
            }

<<<<<<< HEAD
            final flashcards = snapshot.data ?? [];

            final filtrados = flashcards.where((card) {
              if (filtro == 'Revisões pendentes' && card['aprendido'] == true) {
                return false;
              }

              if (filtro == 'Favoritas' && card['favorito'] != true) {
                return false;
              }

              if (materiaSelecionada != 'Todas as matérias' &&
                  card['subject'] != materiaSelecionada) {
                return false;
              }

              return true;
            }).toList();

            final aprendidos = flashcards
                .where((card) => card['aprendido'] == true)
                .length;

            final pendentes = flashcards.length - aprendidos;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const _TopBar(),

                const SizedBox(height: 16),

                const Text(
                  'Sistema de revisão inteligente com flashcards',
                  style: TextStyle(color: textDark, fontSize: 16),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Total',
                        value: '${flashcards.length}',
                        icon: Icons.layers,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'Aprendidos',
                        value: '$aprendidos',
                        icon: Icons.check_circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        label: 'Pendentes',
                        value: '$pendentes',
                        icon: Icons.refresh,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _FilterChip(
                      label: 'Todas',
                      selected: filtro == 'Todas',
                      onTap: () {
                        setState(() {
                          filtro = 'Todas';
                        });
                      },
                    ),
                    _FilterChip(
                      label: 'Revisões pendentes',
                      selected: filtro == 'Revisões pendentes',
                      onTap: () {
                        setState(() {
                          filtro = 'Revisões pendentes';
                        });
                      },
                    ),
                    _FilterChip(
                      label: 'Favoritas',
                      selected: filtro == 'Favoritas',
                      onTap: () {
                        setState(() {
                          filtro = 'Favoritas';
                        });
                      },
                    ),
                    _DropdownFilter(
                      value: materiaSelecionada,
                      materias: _materiasDisponiveis,
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            materiaSelecionada = v;
                          });
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                if (filtrados.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        'Nenhum flashcard neste filtro.',
                        style: TextStyle(color: textDark, fontSize: 16),
=======
            // Estatísticas
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Total',
                    value: '${flashcards.length}',
                    icon: Icons.layers,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Aprendidos',
                    value: '$aprendidos',
                    icon: Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Pendentes',
                    value: '$pendentes',
                    icon: Icons.refresh,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Filtros
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FilterChip(
                  label: 'Todas',
                  selected: filtro == 'Todas',
                  onTap: () {
                    setState(() {
                      filtro = 'Todas';
                    });
                  },
                ),
                _FilterChip(
                  label: 'Revisões pendentes',
                  selected: filtro == 'Revisões pendentes',
                  onTap: () {
                    setState(() {
                      filtro = 'Revisões pendentes';
                    });
                  },
                ),
                _FilterChip(
                  label: 'Favoritas',
                  selected: filtro == 'Favoritas',
                  onTap: () {
                    setState(() {
                      filtro = 'Favoritas';
                    });
                  },
                ),
                _DropdownFilter(
                  value: materiaSelecionada,
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        materiaSelecionada = v;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Lista de flashcards
            if (filtrados.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(
                  child: Text(
                    'Nenhum flashcard neste filtro.',
                    style: TextStyle(color: textDark, fontSize: 16),
                  ),
                ),
              )
            else
              for (final card in filtrados) ...[
                Flashcard(
                  subject: card['subject'] as String,
                  question: card['question'] as String,
                  answer: card['answer'] as String,
                  explanation: card['explanation'] as String,
                  favorito: card['favorito'] as bool,
                  textColor: textDark,
                  onFavoritar: () {
                    setState(() {
                      card['favorito'] = !(card['favorito'] as bool);
                    });
                  },
                ),
                const SizedBox(height: 10),

                if (!(card['aprendido'] as bool))
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        card['aprendido'] = true;
                      });
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Marcar como aprendido'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: textDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                      ),
                    ),
                  )
                else
                  for (final card in filtrados) ...[
                    Flashcard(
                      subject: card['subject'] as String,
                      question: card['question'] as String,
                      answer: card['answer'] as String,
                      explanation: card['explanation'] as String,
                      favorito: card['favorito'] as bool,
                      textColor: textDark,
                      onFavoritar: () {
                        _alternarFavorito(card);
                      },
                    ),

                    const SizedBox(height: 10),

                    if (card['aprendido'] != true)
                      ElevatedButton.icon(
                        onPressed: () {
                          _marcarComoAprendido(card);
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Marcar como aprendido'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: textDark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 6),
                            Text(
                              'Aprendido',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

// BARRA SUPERIOR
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
              'Flashcards',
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
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ],
    );
  }
}

// CARD DE ESTATÍSTICAS
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF299FD6), size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: textMedium),
          ),
        ],
      ),
    );
  }
}

// FILTRO
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFF299FD6),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : textDark,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

// FILTRO POR MATÉRIA
class _DropdownFilter extends StatelessWidget {
  final String value;
  final List<String> materias;
  final ValueChanged<String?> onChanged;

  const _DropdownFilter({
    required this.value,
    required this.materias,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final opcoes = [
      'Todas as matérias',
      ...materias.where((materia) => materia != 'Todas as matérias'),
    ];

    final valorAtual = opcoes.contains(value) ? value : 'Todas as matérias';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
<<<<<<< HEAD
          value: valorAtual,
          hint: const Text('Matérias'),
          items: opcoes.map((materia) {
            return DropdownMenuItem(value: materia, child: Text(materia));
          }).toList(),
=======
          value: value,
          isExpanded: false,
          items: const [
            DropdownMenuItem(
              value: 'Todas as matérias',
              child: Text('Todas as matérias'),
            ),
            DropdownMenuItem(value: 'Matemática', child: Text('Matemática')),
            DropdownMenuItem(value: 'Português', child: Text('Português')),
            DropdownMenuItem(value: 'História', child: Text('História')),
            DropdownMenuItem(value: 'Geografia', child: Text('Geografia')),
            DropdownMenuItem(value: 'Biologia', child: Text('Biologia')),
            DropdownMenuItem(value: 'Química', child: Text('Química')),
            DropdownMenuItem(value: 'Inglês', child: Text('Inglês')),
            DropdownMenuItem(value: 'Literatura', child: Text('Literatura')),
            DropdownMenuItem(value: 'Redação', child: Text('Redação')),
            DropdownMenuItem(value: 'Filosofia', child: Text('Filosofia')),
            DropdownMenuItem(value: 'Sociologia', child: Text('Sociologia')),
          ],
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
          onChanged: onChanged,
          style: const TextStyle(color: Color(0xFF102F55), fontSize: 15),
          dropdownColor: Colors.white,
          iconEnabledColor: const Color(0xFF299FD6),
        ),
      ),
    );
  }
}
