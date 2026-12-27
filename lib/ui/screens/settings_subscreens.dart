import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Row(
                        children: [
                          KovaCircleIconButton(
                            icon: Iconsax.arrow_left_2_copy,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'ПРИВАТНОСТЬ',
                            style: GoogleFonts.geologica(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F7),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                _PrivacySwitch(
                                  icon: Iconsax.lock_1_copy,
                                  title: 'Закрытый аккаунт',
                                  subtitle:
                                      'Подтверждать новых подписчиков вручную',
                                  value: store.isPrivateAccount,
                                  onChanged: (v) => store.updatePrivacyRemote(
                                    privateAccount: v,
                                  ),
                                ),
                                _PrivacySwitch(
                                  icon: Iconsax.message_copy,
                                  title: 'Комментарии по умолчанию',
                                  subtitle:
                                      'Разрешать комментарии на новых артах',
                                  value: store.allowCommentsByDefault,
                                  onChanged: (v) => store.updatePrivacyRemote(
                                    commentsDefault: v,
                                  ),
                                ),
                                _PrivacySwitch(
                                  icon: Iconsax.search_normal_1_copy,
                                  title: 'Показывать в поиске',
                                  subtitle:
                                      'Ваш профиль виден другим пользователям',
                                  value: store.showInSearch,
                                  onChanged: (v) =>
                                      store.updatePrivacyRemote(inSearch: v),
                                ),
                                _PrivacySwitch(
                                  icon: Iconsax.shield_tick_copy,
                                  title: 'Упоминания от всех',
                                  subtitle:
                                      'Разрешить отмечать вас в комментариях',
                                  value: store.allowMessagesFromStrangers,
                                  onChanged: (v) => store.updatePrivacyRemote(
                                    messagesFromStrangers: v,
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
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PrivacySwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrivacySwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.black87),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.geologica(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.geologica(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: const Color(0xFF7B61FF),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class PolicyScreen extends StatelessWidget {
  const PolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'ПОЛИТИКА KOVA',
                        style: GoogleFonts.geologica(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: const [
                      _PolicyCard(
                        title: '1. Авторские права',
                        body:
                            'Вы сохраняете все права на публикуемые работы. Публикуйте только собственный контент или работы с разрешением автора.',
                      ),
                      SizedBox(height: 12),
                      _PolicyCard(
                        title: '2. Конфиденциальность',
                        body:
                            'Мы собираем только данные, необходимые для работы профиля, ленты и уведомлений. Ваши личные настройки приватности всегда под вашим контролем.',
                      ),
                      SizedBox(height: 12),
                      _PolicyCard(
                        title: '3. Правила сообщества',
                        body:
                            'Уважительное общение в комментариях, корректная маркировка контента 18+ и запрет спама помогают делать KOVA уютным пространством для художников.',
                      ),
                    ],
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

class _PolicyCard extends StatelessWidget {
  final String title;
  final String body;

  const _PolicyCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.geologica(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: GoogleFonts.geologica(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF3A3A3C),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'О ПРИЛОЖЕНИИ',
                        style: GoogleFonts.geologica(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFF4F1FF), Color(0xFFE5DEFF)],
                            ),
                          ),
                          child: Text(
                            'K.',
                            style: GoogleFonts.geologica(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF7B61FF),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'KOVA',
                          style: GoogleFonts.geologica(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Версия 1.0.0 (Client Preview)',
                          style: GoogleFonts.geologica(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF8E8E93),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Минималистичная платформа для цифровых художников, дизайнеров и визуальных историй.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.geologica(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF3A3A3C),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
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
