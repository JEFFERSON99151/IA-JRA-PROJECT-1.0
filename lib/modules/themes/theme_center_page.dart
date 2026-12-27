import 'package:flutter/material.dart';
import '../../core/theme/jra_theme.dart';
import '../../core/audio/jra_sound_service.dart';
import '../../core/theme/jra_theme_controller.dart';

class JRAThemeCenterPage extends StatelessWidget {
  final JRAThemeController controller;

  const JRAThemeCenterPage({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final selected = controller.current;

        return Scaffold(
          appBar: AppBar(title: const Text('JRA THEME CENTER')),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'IDENTIDADE VISUAL',
                style: TextStyle(
                  color: selected.primary,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: selected.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected.primary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.memory, color: selected.primary, size: 38),
                    const SizedBox(height: 12),
                    Text(
                      selected.name.toUpperCase(),
                      style: TextStyle(
                        color: selected.brightness == Brightness.light
                            ? Colors.black
                            : Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      selected.description,
                      style: TextStyle(
                        color: selected.brightness == Brightness.light
                            ? Colors.black54
                            : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'SELECIONE UM TEMA',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: JRAThemeEngine.themes.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final item = JRAThemeEngine.themes[index];
                  final active = item.id == selected.id;

                  return InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () { JRASoundService.instance.themeChange(); controller.selectTheme(item.id); },
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: item.background,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: active ? item.primary : item.surface,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: item.primary,
                              ),
                              const Spacer(),
                              if (active)
                                Icon(Icons.check_circle,
                                    color: item.primary),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            item.name,
                            style: TextStyle(
                              color: item.brightness == Brightness.light
                                  ? Colors.black
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            item.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: item.brightness == Brightness.light
                                  ? Colors.black54
                                  : Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
