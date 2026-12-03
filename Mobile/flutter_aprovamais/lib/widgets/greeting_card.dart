import 'package:flutter/material.dart';

class GreetingCard extends StatelessWidget {
  final String greeting;
  final String userName;
  final double goalPercent;
  final String hoursDone;
  final String hoursTotal;
  final bool carregando;

  const GreetingCard({
    super.key,
    required this.greeting,
    required this.userName,
    required this.goalPercent,
    required this.hoursDone,
    required this.hoursTotal,
    this.carregando = false,
  });

  @override
  Widget build(BuildContext context) {
    final percentual = goalPercent.clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Saudação.
          Row(
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  color: Color(0xFF299FD6),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              const Text('👋', style: TextStyle(fontSize: 15)),
            ],
          ),

          const SizedBox(height: 6),

          // Nome do usuário.
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF102F55),
                height: 1.25,
              ),
              children: [TextSpan(text: '$userName, vamos estudar\nhoje!')],
            ),
          ),

          const SizedBox(height: 18),

          // Título e percentual do progresso geral.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PROGRESSO GERAL',
                style: TextStyle(
                  color: Color(0xFF8290A2),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),

              if (carregando)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF299FD6),
                  ),
                )
              else
                Text(
                  '${(percentual * 100).round()}%',
                  style: const TextStyle(
                    color: Color(0xFF299FD6),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // Barra de progresso.
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: carregando ? null : percentual,
              minHeight: 9,
              backgroundColor: const Color(0xFFEDF2F5),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF299FD6)),
            ),
          ),

          const SizedBox(height: 9),

          // Informação complementar.
          Text(
            carregando
                ? 'Carregando seu progresso...'
                : '$hoursDone dos conteúdos concluídos',
            style: const TextStyle(color: Color(0xFF8290A2), fontSize: 13),
          ),
        ],
      ),
    );
  }
}
