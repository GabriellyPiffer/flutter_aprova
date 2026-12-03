import 'package:flutter/material.dart';

import '../models/menu_item_model.dart';
import '../style/app_thema.dart';
import '../ui/placeholder_screen.dart';
import '../ui/splash.dart';
import '../ui/perfil.dart';
import '../ui/flashcards.dart';
import '../ui/materias_screen.dart';
import '../ui/simulado.dart';
import '../ui/agenda.dart';
import '../ui/question_bank.dart';
import '../ui/tri.dart';
import '../ui/ia.dart';
<<<<<<< HEAD
import '../ui/home_screen.dart';
import '../ui/redacao.dart';
=======
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173

class AppDrawer extends StatelessWidget {
  final String selectedLabel;
  final String userName;
  final int userId;

  const AppDrawer({
    super.key,
    this.selectedLabel = 'Início',
    required this.userName,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.cardBackground,
      width: 280,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          children: [
            const _DrawerHeader(),

            const Divider(height: 1, color: AppColors.progressTrack),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
<<<<<<< HEAD
                itemCount: AppMenu.items.length,
                itemBuilder: (context, index) {
                  final item = AppMenu.items[index];
=======
                itemCount: AppMenu.items
                    .where((item) => item.label != 'TRI')
                    .length,
                itemBuilder: (context, index) {
                  final items = AppMenu.items
                      .where((item) => item.label != 'TRI')
                      .toList();

                  final item = items[index];
>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
                  final isSelected = item.label == selectedLabel;

                  return _DrawerTile(
                    item: item,
                    isSelected: isSelected,
                    onTap: () => _onItemTap(context, item, isSelected),
                  );
                },
              ),
            ),

            const Divider(height: 1, color: AppColors.progressTrack),

            _LogoutTile(
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _onItemTap(BuildContext context, MenuItemData item, bool isSelected) {
    Navigator.of(context).pop();

    if (isSelected) return;

    if (item.label == 'Início') {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => HomeScreen(userName: userName, userId: userId),
        ),
        (route) => false,
      );
      return;
    }

    if (item.label == 'Chat IA') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => IaChatScreen(userName: userName, userId: userId),
        ),
      );
      return;
    }

<<<<<<< HEAD
=======
    if (item.label == 'Chat IA') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const IaChatScreen()));
      return;
    }

>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
    if (item.label == 'Perfil') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              PerfilScreen(userName: userName, userId: userId, email: ''),
        ),
      );
      return;
    }

    if (item.label == 'Flashcards') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FlashcardsPage(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'Matérias') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MateriasScreen(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'Simulado') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SimuladoPage(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'Agenda') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              AgendaDeEstudosPage(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'Banco de Questões') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              QuestionBankScreen(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'Redação') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RedacaoScreen(userName: userName, userId: userId),
        ),
      );
      return;
    }

    if (item.label == 'TRI') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TriCalculoScreen(userName: userName, userId: userId),
        ),
      );
      return;
    }

<<<<<<< HEAD
=======
    if (item.label == 'Simulado') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const SimuladoPage()));
      return;
    }

    if (item.label == 'Agenda') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AgendaDeEstudosPage()));
      return;
    }

    if (item.label == 'Banco de Questões') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const QuestionBankScreen()));
      return;
    }

    if (item.label == 'TRI') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const TriCalculoScreen()));
      return;
    }

>>>>>>> 4ceb66f27f6bd4f8fd41cc10b86553b2c3922173
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaceholderScreen(title: item.label, icon: item.icon),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.heroGradientStart,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                'assets/logo2.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
          ),

          const SizedBox(width: 10),

          const Expanded(
            child: Text(
              AppMenu.appName,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textMedium),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final MenuItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppColors.primaryBlue, AppColors.accentBlue],
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: isSelected ? Colors.white : AppColors.primaryBlue,
                ),

                const SizedBox(width: 14),

                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.redAccent),

              SizedBox(width: 14),

              Text(
                'Sair',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
