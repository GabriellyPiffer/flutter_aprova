import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';

class TriCalculoScreen extends StatefulWidget {
<<<<<<< HEAD
  final String userName;
  final int userId;

  const TriCalculoScreen({
    super.key,
    required this.userName,
    required this.userId,
  });
=======
  const TriCalculoScreen({super.key});
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173

  @override
  State<TriCalculoScreen> createState() => _TriCalculoScreenState();
}

class _TriCalculoScreenState extends State<TriCalculoScreen> {
<<<<<<< HEAD
  static const Color azul = Color(0xFF2457C5);
  static const Color azulMedio = Color(0xFF356DB8);
  static const Color fundo = Color(0xFFF8FAFE);
  static const Color borda = Color(0xFFDCE7FA);
  static const Color texto = Color(0xFF102F55);

  String areaSelecionada = 'Linguagens';

=======
  static const Color azul = Color(0xFF1E3A8A);
  static const Color azulMedio = Color(0xFF356DB8);
  static const Color fundo = Color(0xFFF0F7FD);
  static const Color borda = Color(0xFFD4E7FA);

  String areaSelecionada = 'Linguagens e Códigos';
  double acertosTotais = 0;
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  double faceis = 0;
  double medias = 0;
  double dificeis = 0;
  double metaNota = 800;

<<<<<<< HEAD
  double? notaEstimada;
  bool calculado = false;

  double get acertosTotais => faceis + medias + dificeis;

  double _calcularNota() {
    const pesoFacil = 1.0;
    const pesoMedio = 1.15;
    const pesoDificil = 1.30;

    final pontos =
        (faceis * pesoFacil) + (medias * pesoMedio) + (dificeis * pesoDificil);

    const pontuacaoMaxima =
        (15 * pesoFacil) + (15 * pesoMedio) + (15 * pesoDificil);

    final resultado = 300 + (pontos / pontuacaoMaxima) * 600;

    return resultado.clamp(300.0, 900.0).toDouble();
  }

  void _calcularTri() {
    if (acertosTotais == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe pelo menos um acerto para calcular sua estimativa.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      notaEstimada = _calcularNota();
      calculado = true;
    });
  }

  void _limparCalculo() {
    setState(() {
      faceis = 0;
      medias = 0;
      dificeis = 0;
      notaEstimada = null;
      calculado = false;
    });
  }

  void _atualizarAcertos(String dificuldade, double valor) {
    setState(() {
      switch (dificuldade) {
        case 'Fáceis':
          faceis = valor;
          break;
        case 'Médias':
          medias = valor;
          break;
        case 'Difíceis':
          dificeis = valor;
          break;
      }

      calculado = false;
      notaEstimada = null;
    });
  }

=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
<<<<<<< HEAD

      drawer: AppDrawer(userName: widget.userName, userId: widget.userId),

      // CABEÇALHO COM LOGO, TÍTULO E MENU
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
=======
      drawer: const AppDrawer(selectedLabel: 'TRI'),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
<<<<<<< HEAD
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
                      return const Icon(Icons.trending_up, color: Colors.white);
                    },
                  ),
                ),
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Calculadora TRI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
=======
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
                child: const Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Cálculo da TRI',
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
<<<<<<< HEAD

=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        actions: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              padding: const EdgeInsets.only(right: 20),
              icon: const Icon(Icons.menu, color: azul, size: 26),
            ),
          ),
        ],
<<<<<<< HEAD

=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: borda),
        ),
      ),
<<<<<<< HEAD

      body: LayoutBuilder(
        builder: (context, constraints) {
          final largura = constraints.maxWidth;
          final padding = largura < 500 ? 14.0 : 24.0;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Descubra sua estimativa de nota',
                      style: TextStyle(
                        color: texto,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Informe seus acertos por nível de dificuldade '
                      'e acompanhe sua estimativa.',
                      style: TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 22),

                    _buildDadosProva(),

                    const SizedBox(height: 20),

                    _buildGraficoTri(),

                    const SizedBox(height: 20),

                    _buildAviso(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
=======
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildDadosProva()),
            const SizedBox(width: 20),
            Expanded(child: _buildGraficoTri()),
          ],
        ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ),
    );
  }

<<<<<<< HEAD
  // DADOS DA PROVA
  Widget _buildDadosProva() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borda),
        boxShadow: [
          BoxShadow(
            color: azul.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
=======
  Widget _buildDadosProva() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borda),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
<<<<<<< HEAD
          const Row(
            children: [
              Icon(Icons.assignment_outlined, color: azul, size: 22),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Dados da sua prova',
                  style: TextStyle(
                    color: texto,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Área do conhecimento',
            style: TextStyle(color: texto, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildAreaChip('Linguagens'),
              _buildAreaChip('Humanas'),
              _buildAreaChip('Natureza'),
              _buildAreaChip('Matemática'),
            ],
          ),

          const SizedBox(height: 22),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: fundo,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                const Text(
                  'Total de acertos',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                ),

                const SizedBox(height: 5),

                Text(
                  '${acertosTotais.toInt()} / 45',
                  style: const TextStyle(
                    color: azul,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Quantidade de acertos por dificuldade',
            style: TextStyle(
              color: texto,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 12),

          _buildSliderDificuldade(
            titulo: 'Questões fáceis',
            valor: faceis,
            cor: const Color(0xFF35A779),
            dificuldade: 'Fáceis',
          ),

          _buildSliderDificuldade(
            titulo: 'Questões médias',
            valor: medias,
            cor: const Color(0xFFE5A33D),
            dificuldade: 'Médias',
          ),

          _buildSliderDificuldade(
            titulo: 'Questões difíceis',
            valor: dificeis,
            cor: const Color(0xFFE16B72),
            dificuldade: 'Difíceis',
          ),

          const SizedBox(height: 20),

          const Text(
            'Sua meta de nota',
            style: TextStyle(color: texto, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 5),

          Row(
            children: [
              const Expanded(
                child: Text(
                  '400 pontos',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ),

              Text(
                '${metaNota.toInt()} pontos',
                style: const TextStyle(
                  color: azul,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              const Text(
                '1000 pontos',
                style: TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
            ],
          ),

          Slider(
            value: metaNota,
            min: 400,
            max: 1000,
            divisions: 60,
            activeColor: azulMedio,
            inactiveColor: borda,
            onChanged: (valor) {
              setState(() {
                metaNota = valor;
              });
            },
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _calcularTri,
              icon: const Icon(Icons.calculate_outlined),
              label: const Text('Calcular minha TRI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: azul,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),

          if (calculado) ...[
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _limparCalculo,
                icon: const Icon(Icons.refresh),
                label: const Text('Limpar cálculo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: azul,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: borda),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // SELEÇÃO DA ÁREA
  Widget _buildAreaChip(String area) {
    final selecionada = areaSelecionada == area;

    return ChoiceChip(
      label: Text(area),
      selected: selecionada,
      onSelected: (_) {
        setState(() {
          areaSelecionada = area;
          calculado = false;
          notaEstimada = null;
        });
      },
      selectedColor: azul,
      backgroundColor: fundo,
      labelStyle: TextStyle(
        color: selecionada ? Colors.white : azul,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      side: BorderSide(color: selecionada ? azul : borda),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  // SLIDERS DE DIFICULDADE
  Widget _buildSliderDificuldade({
    required String titulo,
    required double valor,
    required Color cor,
    required String dificuldade,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: texto,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${valor.toInt()}',
                  style: TextStyle(color: cor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          Slider(
            value: valor,
            min: 0,
            max: 15,
            divisions: 15,
            activeColor: cor,
            inactiveColor: cor.withValues(alpha: 0.15),
            onChanged: (novoValor) {
              _atualizarAcertos(dificuldade, novoValor);
            },
          ),
        ],
      ),
    );
  }

  // GRÁFICO
  Widget _buildGraficoTri() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borda),
        boxShadow: [
          BoxShadow(
            color: azul.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.show_chart, color: azul, size: 22),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Evolução da TRI estimada',
                  style: TextStyle(
                    color: texto,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Visualize a relação entre seus acertos e a nota estimada.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),

          const SizedBox(height: 18),

          if (calculado && notaEstimada != null) _buildResultado(),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 260,
            child: CustomPaint(
              painter: TriChartPainter(
                acertos: calculado ? acertosTotais : 0,
                nota: notaEstimada,
                meta: metaNota,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildLegenda(cor: azulMedio, texto: 'Estimativa'),
              _buildLegenda(cor: Colors.orange, texto: 'Meta'),
            ],
          ),
        ],
      ),
    );
  }

  // RESULTADO DO CÁLCULO
  Widget _buildResultado() {
    final nota = notaEstimada ?? 0;
    final atingiuMeta = nota >= metaNota;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text(
            'Sua nota estimada',
            style: TextStyle(color: Colors.blueGrey, fontSize: 14),
          ),

          const SizedBox(height: 5),

          Text(
            nota.toStringAsFixed(0),
            style: const TextStyle(
              color: azul,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            '${acertosTotais.toInt()} acertos de 45 questões',
            style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: atingiuMeta
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.orange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              atingiuMeta
                  ? 'Parabéns! Você atingiu sua meta.'
                  : 'Você ainda está abaixo da sua meta.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: atingiuMeta
                    ? Colors.green.shade700
                    : Colors.orange.shade800,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
=======
          const Text(
            'Dados da sua prova',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: azul,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              _buildAreaChip('Linguagens e Códigos'),
              _buildAreaChip('Ciências Humanas'),
              _buildAreaChip('Ciências da Natureza'),
              _buildAreaChip('Matemática'),
            ],
          ),
          const SizedBox(height: 20),
          _buildSlider(
            'Acertos totais',
            acertosTotais,
            0,
            45,
            (v) => setState(() => acertosTotais = v),
          ),
          const SizedBox(height: 10),
          _buildSlider(
            'Fáceis',
            faceis,
            0,
            15,
            (v) => setState(() => faceis = v),
            cor: Colors.green,
          ),
          _buildSlider(
            'Médias',
            medias,
            0,
            15,
            (v) => setState(() => medias = v),
            cor: Colors.orange,
          ),
          _buildSlider(
            'Difíceis',
            dificeis,
            0,
            15,
            (v) => setState(() => dificeis = v),
            cor: Colors.red,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Meta de nota',
                style: TextStyle(color: azul, fontWeight: FontWeight.w600),
              ),
              Text(
                metaNota.toStringAsFixed(0),
                style: const TextStyle(
                  color: azulMedio,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 60,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [azul, azulMedio],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Calcular TRI estimada',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  // LEGENDA DO GRÁFICO
  Widget _buildLegenda({required Color cor, required String texto}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),

        const SizedBox(width: 6),

        Text(
          texto,
          style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
=======
  Widget _buildAreaChip(String label) {
    final selecionado = areaSelecionada == label;
    return GestureDetector(
      onTap: () => setState(() => areaSelecionada = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selecionado ? azul : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selecionado ? azul : borda),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: selecionado ? Colors.white : azul,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(
    String titulo,
    double valor,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    Color cor = azulMedio,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(color: azul, fontWeight: FontWeight.w600),
        ),
        Slider(
          value: valor,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          activeColor: cor,
          label: valor.toStringAsFixed(0),
          onChanged: onChanged,
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        ),
      ],
    );
  }

<<<<<<< HEAD
  // AVISO SOBRE A ESTIMATIVA
  Widget _buildAviso() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF2D9A6)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFFB7791F), size: 21),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'A nota apresentada é apenas uma estimativa ilustrativa. '
              'A TRI oficial do ENEM considera os parâmetros das questões '
              'e o padrão de respostas, não somente a quantidade de acertos.',
              style: TextStyle(
                color: Color(0xFF805B20),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
=======
  Widget _buildGraficoTri() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evolução da TRI estimada',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: azul,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: Image.asset(
                'assets/grafico_exemplo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Text(
                  'Gráfico da TRI aparecerá aqui',
                  style: TextStyle(color: Color(0xFF5275A6)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Preencha os dados e clique em "Calcular" para ver sua estimativa.',
            style: TextStyle(color: Color(0xFF5275A6), fontSize: 13),
          ),
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
        ],
      ),
    );
  }
}
<<<<<<< HEAD

// GRÁFICO PERSONALIZADO
class TriChartPainter extends CustomPainter {
  final double acertos;
  final double? nota;
  final double meta;

  TriChartPainter({
    required this.acertos,
    required this.nota,
    required this.meta,
  });

  static const Color azul = Color(0xFF356DB8);
  static const Color cinza = Color(0xFF8A9BAD);

  @override
  void paint(Canvas canvas, Size size) {
    const esquerda = 38.0;
    const direita = 18.0;
    const topo = 15.0;
    const base = 60.0;

    final largura = size.width - esquerda - direita;
    final altura = size.height - topo - base;

    if (largura <= 0 || altura <= 0) {
      return;
    }

    double x(double valor) {
      return esquerda + (valor / 45.0) * largura;
    }

    double y(double valor) {
      return topo + altura - ((valor - 300.0) / 600.0) * altura;
    }

    const textoStyle = TextStyle(color: cinza, fontSize: 10);

    final linhaGrade = Paint()
      ..color = const Color(0xFFE6EDF5)
      ..strokeWidth = 1;

    final eixo = Paint()
      ..color = const Color(0xFFB8C8D8)
      ..strokeWidth = 1.3;

    // LINHAS HORIZONTAIS
    for (int valor = 300; valor <= 900; valor += 150) {
      final posicaoY = y(valor.toDouble());

      canvas.drawLine(
        Offset(esquerda, posicaoY),
        Offset(size.width - direita, posicaoY),
        linhaGrade,
      );

      _desenharTexto(
        canvas,
        valor.toString(),
        Offset(0, posicaoY - 7),
        textoStyle,
      );
    }

    // EIXOS
    canvas.drawLine(
      Offset(esquerda, topo),
      Offset(esquerda, topo + altura),
      eixo,
    );

    canvas.drawLine(
      Offset(esquerda, topo + altura),
      Offset(size.width - direita, topo + altura),
      eixo,
    );

    // VALORES DO EIXO HORIZONTAL
    for (int valor = 0; valor <= 45; valor += 15) {
      final posicaoX = x(valor.toDouble());

      canvas.drawLine(
        Offset(posicaoX, topo + altura),
        Offset(posicaoX, topo + altura + 4),
        eixo,
      );

      _desenharTexto(
        canvas,
        valor.toString(),
        Offset(posicaoX - 5, topo + altura + 8),
        textoStyle,
      );
    }

    // CURVA ILUSTRATIVA
    final caminho = Path()
      ..moveTo(x(0), y(300))
      ..cubicTo(x(8), y(390), x(15), y(470), x(22), y(540))
      ..cubicTo(x(30), y(650), x(37), y(760), x(45), y(900));

    // PREENCHIMENTO DO GRÁFICO
    final preenchimento = Path.from(caminho)
      ..lineTo(x(45), y(300))
      ..lineTo(x(0), y(300))
      ..close();

    final tintaPreenchimento = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x33356DB8), Color(0x00356DB8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(esquerda, topo, largura, altura));

    canvas.drawPath(preenchimento, tintaPreenchimento);

    // LINHA DA CURVA
    final tintaCurva = Paint()
      ..color = azul
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(caminho, tintaCurva);

    // LINHA DA META
    final linhaMeta = Paint()
      ..color = Colors.orange
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(esquerda, y(meta)),
      Offset(size.width - direita, y(meta)),
      linhaMeta,
    );

    // PONTO DA NOTA ESTIMADA
    if (nota != null) {
      final ponto = Offset(
        x(acertos.clamp(0.0, 45.0)),
        y(nota!.clamp(300.0, 900.0)),
      );

      canvas.drawCircle(
        ponto,
        8,
        Paint()..color = azul.withValues(alpha: 0.18),
      );

      canvas.drawCircle(ponto, 5, Paint()..color = azul);

      canvas.drawCircle(ponto, 2, Paint()..color = Colors.white);
    }

    // TÍTULO DO EIXO
    _desenharTexto(
      canvas,
      'Acertos',
      Offset(size.width / 2 - 20, size.height - 20),
      const TextStyle(color: cinza, fontSize: 11, fontWeight: FontWeight.w600),
    );
  }

  // DESENHAR TEXTOS NO GRÁFICO
  void _desenharTexto(
    Canvas canvas,
    String texto,
    Offset posicao,
    TextStyle estilo,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
    );

    painter.layout();
    painter.paint(canvas, posicao);
  }

  @override
  bool shouldRepaint(covariant TriChartPainter oldDelegate) {
    return oldDelegate.acertos != acertos ||
        oldDelegate.nota != nota ||
        oldDelegate.meta != meta;
  }
}
=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
