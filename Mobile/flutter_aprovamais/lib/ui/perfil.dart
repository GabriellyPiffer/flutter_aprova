<<<<<<< HEAD
import 'package:flutter/material.dart';
=======
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:image_picker/image_picker.dart';
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/app_drawer.dart';
import '../style/colors.dart';
import '../ui/login.dart';
import './admin_panel_screen.dart';

class PerfilScreen extends StatefulWidget {
  final String userName;
  final int userId;
  final String email;
  final String perfil;
  final String dataCriacao;

  const PerfilScreen({
    super.key,
    required this.userName,
    required this.userId,
    required this.email,
    this.perfil = 'Estudante',
    this.dataCriacao = '--/--/----',
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

<<<<<<< HEAD
class _PerfilScreenState extends State<PerfilScreen> {
  bool notificacoesAtivas = true;
  bool saindo = false;

  Future<void> _sairDaConta() async {
    if (saindo) return;

    setState(() {
      saindo = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('usuarioId');
      await prefs.remove('token');

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
=======
class _PerfilPageState extends State<PerfilPage> {
  Map<String, dynamic>? perfil;

  bool carregando = true;
  String erro = '';

  File? fotoPerfil;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    carregarPerfil();
    carregarFotoPerfil();
  }

  // ============================================================
  // CARREGAR PERFIL
  // ============================================================

  Future<void> carregarPerfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final usuarioId = prefs.getInt('usuarioId');

      if (usuarioId == null) {
        if (!mounted) return;

        setState(() {
          erro = 'Nenhum usuário logado.';
          carregando = false;
        });

        return;
      }

      final baseUrl = dotenv.env['API_URL'] ?? 'http://localhost:3000';

      final url = Uri.parse('$baseUrl/usuario/perfil/$usuarioId');

      final response = await http.get(url);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          perfil = Map<String, dynamic>.from(data);
          carregando = false;
        });
      } else {
        try {
          final data = jsonDecode(response.body);

          setState(() {
            erro =
                data['erro']?.toString() ??
                'Erro ao carregar perfil (${response.statusCode})';

            carregando = false;
          });
        } catch (_) {
          setState(() {
            erro = 'Erro ao carregar perfil (${response.statusCode})';

            carregando = false;
          });
        }
      }
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
    } catch (e) {
      if (!mounted) return;

      setState(() {
<<<<<<< HEAD
        saindo = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao sair da conta: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _irParaAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AdminPanelScreen(userName: widget.userName, userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      drawer: AppDrawer(
        selectedLabel: 'Perfil',
        userName: widget.userName,
        userId: widget.userId,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // CABEÇALHO
            Row(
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
                      child: Image.asset('assets/logo2.png'),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Perfil',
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
            ),

            const SizedBox(height: 20),

            // BLOCO AZUL COM INFORMAÇÕES
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF2457C5),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final estreito = constraints.maxWidth < 420;

                  if (estreito) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white24,
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _informacoesPerfil(),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: _informacoesPerfil()),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // DADOS PESSOAIS
            _buildInfoCard(),

            const SizedBox(height: 20),

            // PREFERÊNCIAS E CONTA
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 850) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildPreferenciasCard()),
                      const SizedBox(width: 20),
                      Expanded(child: _buildContaCard()),
                    ],
                  );
                }

                return Column(
                  children: [
                    _buildPreferenciasCard(),
                    const SizedBox(height: 20),
                    _buildContaCard(),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            // ÁREA DO ADMINISTRADOR
            ElevatedButton.icon(
              onPressed: _irParaAdmin,
              icon: const Icon(Icons.lock_outline, color: Colors.white),
              label: const Text(
                'Área do administrador',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2457C5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Acesso restrito por senha',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF607D8B), fontSize: 12),
            ),
          ],
        ),
=======
        erro = 'Falha na conexão: $e';
        carregando = false;
      });
    }
  }

  // ============================================================
  // CARREGAR FOTO SALVA
  // ============================================================

  Future<void> carregarFotoPerfil() async {
    final prefs = await SharedPreferences.getInstance();

    final caminho = prefs.getString('fotoPerfil');

    if (caminho == null || caminho.isEmpty) {
      return;
    }

    final arquivo = File(caminho);

    if (!await arquivo.exists()) {
      return;
    }

    if (!mounted) return;

    setState(() {
      fotoPerfil = arquivo;
    });
  }

  // ============================================================
  // ESCOLHER FOTO
  // ============================================================

  Future<void> escolherFoto() async {
    final opcao = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Alterar foto de perfil',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F0FE),
                    child: Icon(Icons.photo_library, color: Color(0xFF1A73E8)),
                  ),
                  title: const Text('Escolher da galeria'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.gallery);
                  },
                ),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F0FE),
                    child: Icon(Icons.camera_alt, color: Color(0xFF1A73E8)),
                  ),
                  title: const Text('Tirar uma foto'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.camera);
                  },
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (opcao == null) {
      return;
    }

    final XFile? imagem = await picker.pickImage(
      source: opcao,
      imageQuality: 80,
    );

    if (imagem == null) {
      return;
    }

    if (!mounted) return;

    final arquivo = File(imagem.path);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('fotoPerfil', arquivo.path);

    if (!mounted) return;

    setState(() {
      fotoPerfil = arquivo;
    });
  }

  // ============================================================
  // TELA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(selectedLabel: 'Perfil'),
      backgroundColor: const Color(0xFFF5F8FF),
      body: SafeArea(
        child: carregando
            ? const Center(child: CircularProgressIndicator())
            : erro.isNotEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(erro, textAlign: TextAlign.center),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  const _TopBar(),

                  const SizedBox(height: 16),

                  const Text(
                    'Acompanhe sua evolução e conquistas',
                    style: TextStyle(color: Colors.black54, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  _buildPerfilCard(),

                  const SizedBox(height: 24),

                  _buildStatsGrid(),

                  const SizedBox(height: 24),

                  _buildMetasConcluidas(),

                  const SizedBox(height: 24),

                  _buildConquistas(),
                ],
              ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ),
    );
  }

<<<<<<< HEAD
  // INFORMAÇÕES DO PERFIL
  Widget _informacoesPerfil() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.userName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          'Estudante Aprov+',
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(Icons.email, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.email,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                overflow: TextOverflow.ellipsis,
=======
  // ============================================================
  // CARD DO PERFIL
  // ============================================================

  Widget _buildPerfilCard() {
    final nome = perfil?['nome']?.toString() ?? 'Usuário';

    final email = perfil?['email']?.toString() ?? '';

    final diasSequencia = perfil?['diasSequencia']?.toString() ?? '0';

    final nivel = perfil?['nivel']?.toString() ?? 'Nível Avançado';

    final pontosTotais = perfil?['pontosTotais']?.toString() ?? '0';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A3C6E), Color(0xFF1A73E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ======================================================
          // AVATAR + CÂMERA
          // ======================================================

          Stack(
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: ClipOval(
                  child: fotoPerfil != null
                      ? Image.file(
                          fotoPerfil!,
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.person, color: Colors.white, size: 60),
                ),
              ),

              // ==================================================
              // BOTÃO DA CÂMERA
              // ==================================================
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: escolherFoto,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ======================================================
          // NOME
          // ======================================================
          Text(
            nome,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 4),

          // ======================================================
          // EMAIL
          // ======================================================
          Text(
            email,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 16),

          // ======================================================
          // BADGES
          // ======================================================
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildBadge(
                Icons.local_fire_department,
                '$diasSequencia dias de sequência',
              ),

              _buildBadge(Icons.star, nivel),
            ],
          ),

          const SizedBox(height: 16),

          // ======================================================
          // PONTOS
          // ======================================================
          Text(
            pontosTotais,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const Text(
            'Pontos totais',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BADGE
  // ============================================================

  Widget _buildBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),

          const SizedBox(width: 6),

          Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  // ============================================================
  // ESTATÍSTICAS
  // ============================================================

  Widget _buildStatsGrid() {
    final stats = <Map<String, dynamic>>[
      {'icon': Icons.timer, 'label': 'Tempo estudado', 'value': '138h'},
      {
        'icon': Icons.menu_book,
        'label': 'Conteúdos concluídos',
        'value': '6/26',
      },
      {
        'icon': Icons.question_answer,
        'label': 'Questões respondidas',
        'value': '1.247',
      },
      {'icon': Icons.assignment, 'label': 'Simulados realizados', 'value': '5'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (context, index) {
        final item = stats[index];

        final IconData icon = item['icon'] as IconData;

        final String value = item['value'].toString();

        final String label = item['label'].toString();

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF1A73E8), size: 28),

              const SizedBox(height: 8),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // METAS
  // ============================================================

  Widget _buildMetasConcluidas() {
    final metas = <Map<String, dynamic>>[
      {'titulo': 'Resolver 1000 questões', 'progresso': 1.0},
      {'titulo': 'Concluir 20 conteúdos', 'progresso': 0.75},
      {'titulo': 'Nota 700+ no simulado', 'progresso': 1.0},
      {'titulo': 'Enviar 5 redações', 'progresso': 0.8},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Metas concluídas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          for (final meta in metas)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta['titulo'].toString(),
                    style: const TextStyle(color: Colors.black87),
                  ),

                  const SizedBox(height: 6),

                  LinearProgressIndicator(
                    value: meta['progresso'] as double,
                    color: const Color(0xFF1A73E8),
                    backgroundColor: const Color(0xFFE8F0FE),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // CONQUISTAS
  // ============================================================

  Widget _buildConquistas() {
    final conquistas = <Map<String, dynamic>>[
      {
        'icon': Icons.emoji_events,
        'titulo': 'Primeira questão',
        'descricao': 'Você respondeu sua primeira questão!',
      },
      {
        'icon': Icons.school,
        'titulo': 'Primeiro conteúdo',
        'descricao': 'Você concluiu seu primeiro conteúdo!',
      },
      {
        'icon': Icons.assignment_turned_in,
        'titulo': 'Primeiro simulado',
        'descricao': 'Você realizou seu primeiro simulado!',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Conquistas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          for (final conquista in conquistas)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      conquista['icon'] as IconData,
                      color: const Color(0xFF1A73E8),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conquista['titulo'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),

                        Text(
                          conquista['descricao'].toString(),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ================================================================
// TOP BAR
// ================================================================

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
                color: Color(0xFF1A73E8),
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
              'Perfil',
              style: TextStyle(
                color: Color(0xFF1A73E8),
                fontWeight: FontWeight.bold,
                fontSize: 22,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
              ),
            ),
          ],
        ),
<<<<<<< HEAD
=======

        Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF1A73E8)),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ],
    );
  }

  // CARD DE INFORMAÇÕES
  Widget _buildInfoCard() {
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
            'INFORMAÇÕES',
            style: TextStyle(color: Color(0xFF607D8B), fontSize: 13),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dados pessoais',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 16),
          _infoItem(Icons.person, 'Nome', widget.userName),
          _infoItem(Icons.email, 'E-mail', widget.email),
          _infoItem(Icons.school, 'Perfil', widget.perfil),
        ],
      ),
    );
  }

  // ITEM DE INFORMAÇÃO
  Widget _infoItem(IconData icon, String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F8FC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF2457C5), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Color(0xFF607D8B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  valor,
                  style: const TextStyle(
                    color: Color(0xFF102F55),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CARD DE PREFERÊNCIAS
  Widget _buildPreferenciasCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E6ED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PREFERÊNCIAS',
            style: TextStyle(color: Color(0xFF607D8B), fontSize: 12),
          ),
          const SizedBox(height: 4),
          const Text(
            'Preferências de estudo',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 20),

          _buildItemOpcao(
            icon: Icons.track_changes,
            titulo: 'Meta diária de questões',
            subtitulo: 'Defina quantas questões deseja resolver por dia.',
            valorOuAcao: const Text(
              '0\nquestões',
              textAlign: TextAlign.end,
              style: TextStyle(color: Color(0xFF607D8B), fontSize: 13),
            ),
            onTap: () {},
          ),

          const Divider(height: 24, color: Color(0xFFE0E6ED)),

          _buildItemOpcao(
            icon: Icons.bookmark_outline,
            titulo: 'Matérias favoritas',
            subtitulo: 'Matérias que você acompanha com mais frequência.',
            valorOuAcao: const Text(
              '0\nmatérias',
              textAlign: TextAlign.end,
              style: TextStyle(color: Color(0xFF607D8B), fontSize: 13),
            ),
            onTap: () {},
          ),

          const Divider(height: 24, color: Color(0xFFE0E6ED)),

          _buildItemOpcao(
            icon: Icons.notifications_outlined,
            titulo: 'Notificações',
            subtitulo: 'Receba lembretes sobre seus estudos e atividades.',
            valorOuAcao: Switch(
              value: notificacoesAtivas,
              activeThumbColor: const Color(0xFF2457C5),
              onChanged: (val) {
                setState(() {
                  notificacoesAtivas = val;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // CARD DA CONTA
  Widget _buildContaCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E6ED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTA',
            style: TextStyle(color: Color(0xFF607D8B), fontSize: 12),
          ),
          const SizedBox(height: 4),
          const Text(
            'Segurança',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF102F55),
            ),
          ),
          const SizedBox(height: 20),

          _buildItemOpcao(
            icon: Icons.lock_outline,
            titulo: 'Alterar senha',
            subtitulo: 'Atualize a senha da sua conta.',
            valorOuAcao: const Icon(
              Icons.chevron_right,
              color: Color(0xFF607D8B),
            ),
            onTap: () {},
          ),

          const Divider(height: 24, color: Color(0xFFE0E6ED)),

          _buildItemOpcao(
            icon: Icons.logout,
            titulo: 'Sair da conta',
            subtitulo: 'Encerrar sua sessão atual.',
            valorOuAcao: saindo
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF2457C5),
                    ),
                  )
                : const Icon(Icons.chevron_right, color: Color(0xFF607D8B)),
            onTap: saindo ? null : _sairDaConta,
          ),
        ],
      ),
    );
  }

  // ITEM DE OPÇÃO
  Widget _buildItemOpcao({
    required IconData icon,
    required String titulo,
    required String subtitulo,
    required Widget valorOuAcao,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF2457C5), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF102F55),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF607D8B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            valorOuAcao,
          ],
        ),
      ),
    );
  }
}
