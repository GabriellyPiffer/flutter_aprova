<<<<<<< HEAD
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../widgets/app_drawer.dart';

class AgendaDeEstudosPage extends StatefulWidget {
  final String userName;
  final int userId;

  const AgendaDeEstudosPage({
    super.key,
    required this.userName,
    required this.userId,
  });
=======
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../widgets/app_drawer.dart';

class AgendaDeEstudosPage extends StatefulWidget {
  const AgendaDeEstudosPage({super.key});
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173

  @override
  State<AgendaDeEstudosPage> createState() => _AgendaDeEstudosPageState();
}

class _AgendaDeEstudosPageState extends State<AgendaDeEstudosPage> {
<<<<<<< HEAD
  static const azul = Color(0xFF2457C5);
  static const fundo = Color(0xFFF8FAFE);
  static const texto = Color(0xFF102F55);
  static const cinza = Color(0xFF9299A4);
  static const azulClaro = Color(0xFFDCE7FA);

  final String baseUrl = dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000';

  bool carregandoTarefas = false;
  bool salvandoTarefa = false;

  int _paginaAtual = 0;
  bool _mostrarMensal = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController tituloController = TextEditingController();
  final TextEditingController horarioController = TextEditingController();

  String? materiaSelecionada;
  String? tipoSelecionado;
  String? prioridadeSelecionada;

  DateTime? dataSelecionada;

  DateTime diaSelecionado = DateTime.now();

  DateTime mesExibido = DateTime(DateTime.now().year, DateTime.now().month);

  final List<Map<String, dynamic>> tarefas = [];

=======
  List tarefas = [];
  bool carregando = true;
  bool erro = false;
  DateTime diaSelecionado = DateTime.now();

>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  @override
  void initState() {
    super.initState();
    _carregarTarefas();
  }

<<<<<<< HEAD
  @override
  void dispose() {
    tituloController.dispose();
    horarioController.dispose();
    super.dispose();
  }

  // ==========================================
  // CONVERSÃO DOS DADOS DO BACKEND
  // ==========================================

  Map<String, dynamic> _converterTarefa(Map<String, dynamic> tarefa) {
    final dataRecebida = DateTime.parse(tarefa['data'].toString()).toLocal();

    return {
      'id': tarefa['id'],
      'titulo': tarefa['titulo'] ?? '',
      'data': DateTime(dataRecebida.year, dataRecebida.month, dataRecebida.day),
      'horario': tarefa['horario'] ?? '',
      'materia': tarefa['materia'] ?? '',
      'tipo': tarefa['tipo'] ?? '',
      'prioridade': tarefa['prioridade'] ?? 'Normal',
      'concluida': tarefa['concluida'] == true,
    };
  }

  // ==========================================
  // MENSAGEM DE ERRO DA API
  // ==========================================

  String _mensagemErro(http.Response response) {
    try {
      final resposta = jsonDecode(response.body);

      if (resposta is Map) {
        return resposta['erro']?.toString() ??
            resposta['detalhe']?.toString() ??
            resposta['mensagem']?.toString() ??
            'Erro na comunicação com o servidor.';
      }
    } catch (_) {}

    return response.body.isNotEmpty
        ? response.body
        : 'Erro na comunicação com o servidor.';
  }

  // ==========================================
  // CARREGAR TAREFAS - GET
  // SEM TOKEN
  // ==========================================

  Future<void> _carregarTarefas() async {
    if (!mounted) return;

    if (widget.userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário não identificado. Faça login novamente.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      carregandoTarefas = true;
    });

    try {
      final uri = Uri.parse(
        '$baseUrl/agenda/listar',
      ).replace(queryParameters: {'usuarioId': widget.userId.toString()});

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final dynamic resposta = jsonDecode(response.body);

        final List<dynamic> dados;

        if (resposta is List) {
          dados = resposta;
        } else if (resposta is Map && resposta['tarefas'] is List) {
          dados = resposta['tarefas'];
        } else if (resposta is Map && resposta['dados'] is List) {
          dados = resposta['dados'];
        } else {
          throw Exception('Formato de resposta da API inválido.');
        }

        final tarefasCarregadas = dados.map((item) {
          return _converterTarefa(Map<String, dynamic>.from(item));
        }).toList();

        if (!mounted) return;

        setState(() {
          tarefas
            ..clear()
            ..addAll(tarefasCarregadas);
        });
      } else {
        throw Exception(
          'Erro ${response.statusCode}: '
          '${_mensagemErro(response)}',
        );
      }
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível carregar as tarefas: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          carregandoTarefas = false;
        });
      }
    }
  }

  // ==========================================
  // CADASTRAR TAREFA - POST
  // SEM TOKEN
  // ==========================================

  Future<void> _salvarAtividade() async {
    if (salvandoTarefa) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível identificar o usuário. '
            'Faça login novamente.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (dataSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data da atividade.')),
      );
      return;
    }

    if (horarioController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o horário da atividade.')),
      );
      return;
    }

    if (materiaSelecionada == null ||
        tipoSelecionado == null ||
        prioridadeSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos de seleção.')),
      );
      return;
    }

    final data = dataSelecionada!;

    final dataFormatada =
        '${data.year.toString().padLeft(4, '0')}-'
        '${data.month.toString().padLeft(2, '0')}-'
        '${data.day.toString().padLeft(2, '0')}';

    final dadosTarefa = {
      'usuarioId': widget.userId,
      'titulo': tituloController.text.trim(),
      'data': dataFormatada,
      'horario': horarioController.text.trim(),
      'materia': materiaSelecionada!,
      'tipo': tipoSelecionado!,
      'prioridade': prioridadeSelecionada!,
    };

    setState(() {
      salvandoTarefa = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/agenda/adicionar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(dadosTarefa),
      );

      if (response.statusCode == 201) {
        final resposta = jsonDecode(response.body);

        if (resposta is! Map || resposta['tarefa'] == null) {
          throw Exception('A API não retornou os dados da tarefa.');
        }

        final tarefaRecebida = Map<String, dynamic>.from(resposta['tarefa']);

        final novaTarefa = _converterTarefa(tarefaRecebida);

        if (!mounted) return;

        setState(() {
          tarefas.add(novaTarefa);

          tarefas.sort((a, b) {
            final dataA = a['data'] as DateTime;
            final dataB = b['data'] as DateTime;

            final comparacaoData = dataA.compareTo(dataB);

            if (comparacaoData != 0) {
              return comparacaoData;
            }

            return (a['horario'] as String).compareTo(b['horario'] as String);
          });

          diaSelecionado = data;
          mesExibido = DateTime(data.year, data.month);

          tituloController.clear();
          horarioController.clear();

          dataSelecionada = null;
          materiaSelecionada = null;
          tipoSelecionado = null;
          prioridadeSelecionada = null;

          _mostrarMensal = false;
          _paginaAtual = 0;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Atividade cadastrada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception(_mensagemErro(response));
      }
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível cadastrar: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          salvandoTarefa = false;
        });
      }
    }
  }

  // ==========================================
  // ATUALIZAR CONCLUSÃO - PUT
  // SEM TOKEN
  // ==========================================

  Future<void> _alternarConclusao(int index) async {
    if (index < 0 || index >= tarefas.length) return;

    final tarefa = tarefas[index];
    final id = tarefa['id'];

    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível identificar esta tarefa.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (widget.userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário não identificado.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final conclusaoAnterior = tarefa['concluida'] == true;
    final novaConclusao = !conclusaoAnterior;

    setState(() {
      tarefa['concluida'] = novaConclusao;
    });

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/agenda/atualizar/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'usuarioId': widget.userId,
          'concluida': novaConclusao,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(_mensagemErro(response));
      }
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        tarefa['concluida'] = conclusaoAnterior;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar tarefa: $erro'),
          backgroundColor: Colors.red,
        ),
=======
  Future<void> _carregarTarefas() async {
    setState(() {
      carregando = true;
      erro = false;
    });

    try {
      final baseUrl = dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000';

      final response = await http.get(
        Uri.parse('$baseUrl/agenda/listar'),
        headers: {'Content-Type': 'application/json'},
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          tarefas = jsonDecode(response.body);
          carregando = false;
        });
      } else {
        setState(() {
          erro = true;
          carregando = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = true;
        carregando = false;
      });
    }
  }

  Future<void> _cadastrarTarefa() async {
    final messenger = ScaffoldMessenger.of(context);
    final hoje = DateTime.now();

    final dataFormatada =
        "${hoje.year.toString().padLeft(4, '0')}-"
        "${hoje.month.toString().padLeft(2, '0')}-"
        "${hoje.day.toString().padLeft(2, '0')}";

    try {
      final baseUrl = dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000';

      final response = await http.post(
        Uri.parse('$baseUrl/agenda/adicionar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'titulo': 'Nova tarefa de ${hoje.day}/${hoje.month}',
          'data': dataFormatada,
          'horario': '10:00',
          'materia': 'Matemática',
          'tipo': 'Estudo',
          'prioridade': 'Alta',
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Tarefa cadastrada com sucesso!')),
        );

        await _carregarTarefas();
      } else {
        String erroMsg = 'Erro ao cadastrar.';

        try {
          erroMsg = jsonDecode(response.body)['erro'] ?? erroMsg;
        } catch (_) {}

        messenger.showSnackBar(SnackBar(content: Text(erroMsg)));
      }
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Erro de conexão com o servidor.')),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      );
    }
  }

<<<<<<< HEAD
  // ==========================================
  // NAVEGAÇÃO INTERNA
  // ==========================================

  void _abrirCadastro() {
    setState(() {
      _paginaAtual = 1;
    });
  }

  void _voltarAgenda() {
    setState(() {
      _paginaAtual = 0;
    });
  }

  // ==========================================
  // DATAS
  // ==========================================

  String _nomeMes(int mes) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];

    return meses[mes - 1];
  }

  String _nomeDia(int dia) {
    const dias = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

    return dias[dia % 7];
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  bool _mesmaData(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _temTarefa(DateTime dia) {
    return tarefas.any((tarefa) {
      final data = tarefa['data'] as DateTime;
      return _mesmaData(data, dia);
    });
  }

  List<Map<String, dynamic>> _tarefasDoDia(DateTime dia) {
    return tarefas.where((tarefa) {
      final data = tarefa['data'] as DateTime;
      return _mesmaData(data, dia);
    }).toList();
  }

  // ==========================================
  // SELECIONAR DATA
  // ==========================================

  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataSelecionada ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Selecione a data da atividade',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: const ColorScheme.light(primary: azul)),
          child: child!,
        );
      },
    );

    if (data != null && mounted) {
      setState(() {
        dataSelecionada = data;
      });
    }
  }

  // ==========================================
  // CABEÇALHO
  // ==========================================

  Widget _buildCabecalho(BuildContext context) {
    return Container(
      color: const Color(0xFFF1F6FF),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: azul,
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
          const Expanded(
            child: Text(
              'Agenda de Estudos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: azul,
              ),
            ),
          ),
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: texto, size: 25),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CHECKLIST
  // ==========================================

  Widget _buildChecklist() {
    final atividades = _tarefasDoDia(diaSelecionado);

    final total = atividades.length;

    final concluidas = atividades
        .where((tarefa) => tarefa['concluida'] == true)
        .length;

    final progresso = total == 0 ? 0.0 : concluidas / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF102F55), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.checklist, color: azul, size: 24),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Minha lista de tarefas',
                  style: TextStyle(
                    color: texto,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF4FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$concluidas/$total',
                  style: const TextStyle(
                    color: azul,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
=======
  List _tarefasDoDia(DateTime dia) {
    final dataFormatada =
        "${dia.year.toString().padLeft(4, '0')}-"
        "${dia.month.toString().padLeft(2, '0')}-"
        "${dia.day.toString().padLeft(2, '0')}";

    return tarefas.where((t) {
      final data = t['data']?.toString() ?? '';
      return data.startsWith(dataFormatada);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const Color azul = Color(0xFF1E40AF);
    const Color fundo = Color(0xFFF8FBFF);

    final hoje = DateTime.now();

    final inicioSemana = hoje.subtract(Duration(days: hoje.weekday % 7));

    final diasSemana = List.generate(
      7,
      (i) => inicioSemana.add(Duration(days: i)),
    );

    final tarefasDia = _tarefasDoDia(diaSelecionado);

    return Scaffold(
      backgroundColor: fundo,
      drawer: const AppDrawer(selectedLabel: 'Agenda'),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        toolbarHeight: 72,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 12),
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
                    'assets/logo2.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.school_rounded, color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              const Flexible(
                child: Text(
                  'Agenda de Estudos',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: azul,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                  ),
                ),
              ),
            ],
          ),
<<<<<<< HEAD
          const SizedBox(height: 8),
          Text(
            _formatarData(diaSelecionado),
            style: const TextStyle(color: cinza, fontSize: 12),
          ),
          if (atividades.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progresso das atividades',
                  style: TextStyle(color: cinza, fontSize: 12),
                ),
                Text(
                  '${(progresso * 100).round()}%',
                  style: const TextStyle(
                    color: azul,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progresso,
                minHeight: 7,
                backgroundColor: azulClaro,
                valueColor: const AlwaysStoppedAnimation<Color>(azul),
              ),
            ),
            const SizedBox(height: 18),
            const Divider(color: Color(0xFFE7EDF3), height: 1),
            const SizedBox(height: 10),
            ...atividades.map((tarefa) {
              final concluida = tarefa['concluida'] as bool;

              final horario = tarefa['horario'] as String;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFE),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: CheckboxListTile(
                  value: concluida,
                  onChanged: (_) {
                    final index = tarefas.indexOf(tarefa);

                    if (index != -1) {
                      _alternarConclusao(index);
                    }
                  },
                  activeColor: azul,
                  checkColor: Colors.white,
                  fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                    if (states.contains(WidgetState.selected)) {
                      return azul;
                    }

                    return Colors.white;
                  }),
                  side: const BorderSide(color: azul, width: 1.5),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  title: Text(
                    tarefa['titulo'] as String,
                    style: TextStyle(
                      color: concluida ? cinza : texto,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: concluida
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text(
                    '${tarefa['materia']} • ${tarefa['tipo']}'
                    '${horario.isNotEmpty ? ' • $horario' : ''}'
                    ' • Prioridade ${tarefa['prioridade']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: cinza, fontSize: 11),
                  ),
                ),
              );
            }),
          ] else ...[
            const SizedBox(height: 20),
            const Center(
              child: Column(
                children: [
                  Icon(Icons.event_available, color: azul, size: 36),
                  SizedBox(height: 10),
                  Text(
                    'Nenhuma tarefa para este dia.',
                    style: TextStyle(color: cinza, fontSize: 13),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Selecione outro dia ou cadastre uma nova tarefa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cinza, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // BOTÕES SEMANAL E MENSAL
  // ==========================================

  Widget _buildBotoesCalendario() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _mostrarMensal = false;
              });
            },
            icon: const Icon(Icons.calendar_today, size: 17),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Calendário semanal'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: !_mostrarMensal ? azul : Colors.white,
              foregroundColor: !_mostrarMensal ? Colors.white : azul,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(color: !_mostrarMensal ? azul : azulClaro),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _mostrarMensal = true;
                mesExibido = DateTime(
                  diaSelecionado.year,
                  diaSelecionado.month,
                );
              });
            },
            icon: const Icon(Icons.calendar_month, size: 17),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Calendário mensal'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _mostrarMensal ? azul : Colors.white,
              foregroundColor: _mostrarMensal ? Colors.white : azul,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
                side: BorderSide(color: _mostrarMensal ? azul : azulClaro),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TÍTULO DO CALENDÁRIO
  // ==========================================

  Widget _buildTituloCalendario() {
    final inicio = diaSelecionado.subtract(
      Duration(days: diaSelecionado.weekday % 7),
    );

    final fim = inicio.add(const Duration(days: 6));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('SUA ROTINA', style: TextStyle(color: cinza, fontSize: 12)),
        const SizedBox(height: 5),
        Text(
          _mostrarMensal ? 'Mês' : 'Semana',
          style: const TextStyle(
            color: texto,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _mostrarMensal
              ? '${_nomeMes(mesExibido.month)} de ${mesExibido.year}'
              : '${inicio.day} a ${fim.day} de '
                    '${_nomeMes(fim.month)} de ${fim.year}',
          style: const TextStyle(color: cinza, fontSize: 14),
        ),
      ],
    );
  }

  // ==========================================
  // CALENDÁRIO SEMANAL
  // ==========================================

  Widget _buildCalendarioSemanal() {
    final inicio = diaSelecionado.subtract(
      Duration(days: diaSelecionado.weekday % 7),
    );

    final dias = List.generate(7, (index) => inicio.add(Duration(days: index)));

    return Row(
      children: dias.map((dia) {
        final selecionado = _mesmaData(dia, diaSelecionado);

        final temTarefa = _temTarefa(dia);

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                diaSelecionado = dia;
                mesExibido = DateTime(dia.year, dia.month);
              });
            },
            child: Column(
              children: [
                Text(
                  _nomeDia(dia.weekday % 7),
                  style: TextStyle(
                    color: selecionado ? azul : cinza,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selecionado ? azul : azulClaro,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${dia.day}',
                    style: TextStyle(
                      color: selecionado ? Colors.white : texto,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Icon(
                  Icons.circle,
                  size: 6,
                  color: temTarefa ? azul : Colors.transparent,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ==========================================
  // CALENDÁRIO MENSAL
  // ==========================================

  Widget _buildCalendarioMensal() {
    final primeiroDia = DateTime(mesExibido.year, mesExibido.month, 1);

    final quantidadeDias = DateTime(
      mesExibido.year,
      mesExibido.month + 1,
      0,
    ).day;

    final deslocamento = primeiroDia.weekday % 7;

    final totalCelulas = ((deslocamento + quantidadeDias + 6) ~/ 7) * 7;

    return Column(
      children: [
        Row(
          children: List.generate(7, (index) {
            return Expanded(
              child: Center(
                child: Text(
                  _nomeDia(index),
                  style: const TextStyle(color: cinza, fontSize: 12),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCelulas,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 2,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            final numeroDia = index - deslocamento + 1;

            if (numeroDia < 1 || numeroDia > quantidadeDias) {
              return const SizedBox();
            }

            final dia = DateTime(mesExibido.year, mesExibido.month, numeroDia);

            final selecionado = _mesmaData(dia, diaSelecionado);

            final temTarefa = _temTarefa(dia);

            return GestureDetector(
              onTap: () {
                setState(() {
                  diaSelecionado = dia;
                });
              },
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selecionado ? azul : azulClaro,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$numeroDia',
                      style: TextStyle(
                        color: selecionado ? Colors.white : texto,
                        fontSize: 13,
                        fontWeight: selecionado
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.circle,
                    size: 5,
                    color: temTarefa ? azul : Colors.transparent,
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  mesExibido = DateTime(mesExibido.year, mesExibido.month - 1);
                });
              },
              icon: const Icon(Icons.chevron_left, color: azul),
            ),
            Text(
              '${_nomeMes(mesExibido.month)} de ${mesExibido.year}',
              style: const TextStyle(color: texto, fontWeight: FontWeight.w600),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  mesExibido = DateTime(mesExibido.year, mesExibido.month + 1);
                });
              },
              icon: const Icon(Icons.chevron_right, color: azul),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // LEGENDA
  // ==========================================

  Widget _buildLegenda() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.circle, color: azul, size: 7),
        SizedBox(width: 5),
        Text('Dia selecionado', style: TextStyle(color: cinza, fontSize: 11)),
        SizedBox(width: 14),
        Icon(Icons.circle, color: azulClaro, size: 7),
        SizedBox(width: 5),
        Text('Dia com tarefas', style: TextStyle(color: cinza, fontSize: 11)),
      ],
    );
  }

  // ==========================================
  // TELA PRINCIPAL DA AGENDA
  // ==========================================

  Widget _buildAgenda() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        if (carregandoTarefas) ...[
          const LinearProgressIndicator(
            color: azul,
            backgroundColor: azulClaro,
          ),
          const SizedBox(height: 12),
        ],
        _buildChecklist(),
        const SizedBox(height: 24),
        _buildBotoesCalendario(),
        const SizedBox(height: 28),
        _buildTituloCalendario(),
        const SizedBox(height: 20),
        if (_mostrarMensal)
          _buildCalendarioMensal()
        else
          _buildCalendarioSemanal(),
        const SizedBox(height: 15),
        _buildLegenda(),
      ],
    );
  }

  // ==========================================
  // TELA DE CADASTRO
  // ==========================================

  Widget _buildCadastro() {
    InputDecoration decoracao(String hint) {
      return InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: cinza),
        filled: true,
        fillColor: const Color(0xFFF8FAFE),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: azul, width: 1.5),
        ),
      );
    }

    Widget campoTitulo(String titulo) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(
          titulo,
          style: const TextStyle(
            color: texto,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    Widget campoDropdown({
      required String titulo,
      required String? valor,
      required List<String> opcoes,
      required ValueChanged<String?> onChanged,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          campoTitulo(titulo),
          DropdownButtonFormField<String>(
            key: ValueKey('$titulo-$valor'),
            initialValue: valor,
            isExpanded: true,
            dropdownColor: Colors.white,
            style: const TextStyle(color: Colors.black, fontSize: 14),
            decoration: decoracao('Selecione'),
            items: opcoes.map((opcao) {
              return DropdownMenuItem<String>(value: opcao, child: Text(opcao));
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SUA ORGANIZAÇÃO',
                    style: TextStyle(color: cinza, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Nova tarefa',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: texto,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // NOME DA TAREFA
                  campoTitulo('Nome da tarefa'),

                  TextFormField(
                    controller: tituloController,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    cursorColor: Colors.black,
                    decoration: decoracao('Ex: Estudar Matemática'),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Informe o nome da tarefa.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // DATA E HORÁRIO
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final estreito = constraints.maxWidth < 350;

                      final data = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          campoTitulo('Data'),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _selecionarData,
                              icon: const Icon(Icons.calendar_today, size: 17),
                              label: Text(
                                dataSelecionada == null
                                    ? 'Selecionar data'
                                    : _formatarData(dataSelecionada!),
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: azul,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 8,
                                ),
                                side: const BorderSide(color: azul),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );

                      final horario = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          campoTitulo('Horário'),
                          TextFormField(
                            controller: horarioController,
                            keyboardType: TextInputType.datetime,
                            style: const TextStyle(color: Colors.black),
                            cursorColor: Colors.black,
                            decoration: decoracao('--:--'),
                          ),
                        ],
                      );

                      if (estreito) {
                        return Column(
                          children: [data, const SizedBox(height: 15), horario],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: data),
                          const SizedBox(width: 12),
                          Expanded(child: horario),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // MATÉRIA
                  campoDropdown(
                    titulo: 'Matéria',
                    valor: materiaSelecionada,
                    opcoes: const [
                      'Matemática',
                      'Português',
                      'História',
                      'Geografia',
                      'Biologia',
                      'Química',
                      'Física',
                      'Inglês',
                      'Redação',
                      'Outra',
                    ],
                    onChanged: (valor) {
                      setState(() {
                        materiaSelecionada = valor;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // TIPO E PRIORIDADE
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final estreito = constraints.maxWidth < 350;

                      final tipo = campoDropdown(
                        titulo: 'Tipo',
                        valor: tipoSelecionado,
                        opcoes: const ['Estudo', 'Revisão', 'Prova'],
                        onChanged: (valor) {
                          setState(() {
                            tipoSelecionado = valor;
                          });
                        },
                      );

                      final prioridade = campoDropdown(
                        titulo: 'Prioridade',
                        valor: prioridadeSelecionada,
                        opcoes: const ['Normal', 'Alta', 'Baixa'],
                        onChanged: (valor) {
                          setState(() {
                            prioridadeSelecionada = valor;
                          });
                        },
                      );

                      if (estreito) {
                        return Column(
                          children: [
                            tipo,
                            const SizedBox(height: 15),
                            prioridade,
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: tipo),
                          const SizedBox(width: 12),
                          Expanded(child: prioridade),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // BOTÕES
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: salvandoTarefa ? null : _voltarAgenda,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: azul,
                            side: const BorderSide(color: azul),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: salvandoTarefa ? null : _salvarAtividade,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: azul,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: salvandoTarefa
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Salvar tarefa'),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BUILD PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      drawer: AppDrawer(
        selectedLabel: 'Agenda',
        userName: widget.userName,
        userId: widget.userId,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCabecalho(context),
            Expanded(
              child: IndexedStack(
                index: _paginaAtual,
                children: [_buildAgenda(), _buildCadastro()],
              ),
=======
        ),

        actions: [
          IconButton(
            onPressed: _cadastrarTarefa,
            icon: const Icon(Icons.add_circle_outline, color: azul),
            tooltip: 'Nova tarefa',
          ),

          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: azul),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Organize sua rotina',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),

            const SizedBox(height: 5),

            const Text(
              'Agenda de Estudos',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 24),

            // Checklist de tarefas
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.checklist, color: azul),

                            SizedBox(width: 10),

                            Text(
                              'Checklist',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Text(
                            '${tarefasDia.length} tarefas',
                            style: const TextStyle(color: azul),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (carregando)
                      const CircularProgressIndicator(color: azul)
                    else if (erro)
                      const Text(
                        'Erro ao carregar tarefas.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else if (tarefasDia.isEmpty)
                      const Text(
                        'Nenhuma tarefa encontrada.',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      Column(
                        children: tarefasDia.map((tarefa) {
                          return ListTile(
                            leading: const Icon(Icons.task_alt, color: azul),

                            title: Text(tarefa['titulo'] ?? 'Sem título'),

                            subtitle: Text(tarefa['materia'] ?? ''),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Seleção dos dias da semana
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: diasSemana.map((dia) {
                final isSelected =
                    dia.day == diaSelecionado.day &&
                    dia.month == diaSelecionado.month &&
                    dia.year == diaSelecionado.year;

                final isHoje =
                    dia.day == hoje.day &&
                    dia.month == hoje.month &&
                    dia.year == hoje.year;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      diaSelecionado = dia;
                    });
                  },

                  child: Container(
                    width: 50,
                    height: 70,

                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFEFF6FF)
                          : Colors.transparent,

                      border: Border.all(
                        color: isSelected ? azul : Colors.transparent,
                      ),

                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _abreviacaoDia(dia.weekday),
                          style: const TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 5),

                        CircleAvatar(
                          radius: 15,

                          backgroundColor: isHoje
                              ? azul
                              : const Color(0xFFDCE6F9),

                          child: Text(
                            '${dia.day}',

                            style: TextStyle(
                              color: isHoje ? Colors.white : Colors.black,

                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
            ),
          ],
        ),
      ),
<<<<<<< HEAD
      floatingActionButton: _paginaAtual == 0
          ? FloatingActionButton.extended(
              onPressed: _abrirCadastro,
              backgroundColor: azul,
              foregroundColor: Colors.white,
              elevation: 3,
              icon: const Icon(Icons.add),
              label: const Text(
                'Cadastrar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }
=======
    );
  }

  String _abreviacaoDia(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Seg';

      case DateTime.tuesday:
        return 'Ter';

      case DateTime.wednesday:
        return 'Qua';

      case DateTime.thursday:
        return 'Qui';

      case DateTime.friday:
        return 'Sex';

      case DateTime.saturday:
        return 'Sáb';

      default:
        return 'Dom';
    }
  }
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
}
