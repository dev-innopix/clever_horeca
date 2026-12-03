import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/network_image_box.dart';
import '../../../catalog/data/mock_catalog_data.dart';
import '../../../catalog/domain/models/learning_model.dart';

class AcademyTab extends StatelessWidget {
  const AcademyTab({super.key});

  void _openModulePlayer(BuildContext context, LearningModule module) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ModulePlayerSheet(module: module),
    );
  }

  IconData _formatIcon(ModuleFormat format) {
    switch (format) {
      case ModuleFormat.flashcard:
        return LucideIcons.rotateCw;
      case ModuleFormat.video:
        return LucideIcons.play;
      case ModuleFormat.article:
        return LucideIcons.fileText;
      case ModuleFormat.quiz:
        return LucideIcons.brainCircuit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        Text(
          'Learning Tracks',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Bite-sized training for service excellence and wine mastery.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),

        ...MockCatalogData.learningTracks.map((track) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Track Banner
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 156,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NetworkImageBox(
                          imageUrl: track.bannerImage,
                          fallbackIcon: LucideIcons.bookOpen,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.8),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 18,
                          right: 18,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                track.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Modules List
                ...track.modules.map((module) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _openModulePlayer(context, module),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 64,
                                height: 64,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    NetworkImageBox(
                                      imageUrl: module.thumbnailUrl,
                                      width: 64,
                                      height: 64,
                                      borderRadius: BorderRadius.circular(12),
                                      fallbackIcon: _formatIcon(module.format),
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _formatIcon(module.format),
                                        size: 16,
                                        color: const Color(0xFF1F2937),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      module.title,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme
                                                .surfaceContainerHighest,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            module.format.badgeLabel,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              fontSize: 10,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          module.durationLabel,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _ModulePlayerSheet extends StatefulWidget {
  final LearningModule module;

  const _ModulePlayerSheet({required this.module});

  @override
  State<_ModulePlayerSheet> createState() => _ModulePlayerSheetState();
}

class _ModulePlayerSheetState extends State<_ModulePlayerSheet> {
  int _cardIndex = 0;
  bool _showBack = false;
  int? _selectedOption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final module = widget.module;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${module.format.badgeLabel} • ${module.xp} XP',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colorScheme.outline),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  if (module.format == ModuleFormat.flashcard &&
                      module.flashcards.isNotEmpty) ...[
                    _buildFlashcardView(context, module.flashcards),
                  ] else if (module.format == ModuleFormat.quiz &&
                      module.quizData != null) ...[
                    _buildQuizView(context, module.quizData!),
                  ] else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: NetworkImageBox(
                        imageUrl: module.thumbnailUrl,
                        width: double.infinity,
                        height: 180,
                        fallbackIcon: LucideIcons.bookOpen,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      module.description,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...module.articleParagraphs.map((paragraph) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          paragraph,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Complete Module'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFlashcardView(
    BuildContext context,
    List<FlashcardItem> cards,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final card = cards[_cardIndex];

    return Column(
      children: [
        Text(
          'Card ${_cardIndex + 1} of ${cards.length} (Tap card to flip)',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () => setState(() => _showBack = !_showBack),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 220),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _showBack
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _showBack ? colorScheme.primary : colorScheme.outline,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _showBack ? 'TASTING & PAIRING NOTE' : 'GRAPE VARIETY',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _showBack ? card.back : card.front,
                  textAlign: TextAlign.center,
                  style: _showBack
                      ? theme.textTheme.bodyLarge
                      : theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 14),
                Text(
                  card.hint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: _cardIndex > 0
                  ? () => setState(() {
                        _cardIndex--;
                        _showBack = false;
                      })
                  : null,
              icon: const Icon(LucideIcons.chevronLeft, size: 16),
              label: const Text('Previous'),
            ),
            OutlinedButton.icon(
              onPressed: _cardIndex < cards.length - 1
                  ? () => setState(() {
                        _cardIndex++;
                        _showBack = false;
                      })
                  : null,
              icon: const Icon(LucideIcons.chevronRight, size: 16),
              label: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuizView(BuildContext context, QuizQuestion quiz) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          quiz.question,
          style: theme.textTheme.titleMedium?.copyWith(height: 1.4),
        ),
        const SizedBox(height: 20),
        ...List.generate(quiz.options.length, (index) {
          final isPicked = _selectedOption == index;
          final isCorrect = index == quiz.correctIndex;
          Color borderColor = colorScheme.outline;
          Color bgColor = colorScheme.surface;

          if (_selectedOption != null) {
            if (isCorrect) {
              borderColor = AppColors.success;
              bgColor = AppColors.successLight;
            } else if (isPicked) {
              borderColor = AppColors.error;
              bgColor = AppColors.errorLight;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _selectedOption = index),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Text(
                  quiz.options[index],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _selectedOption != null && (isCorrect || isPicked)
                        ? const Color(0xFF1F2937)
                        : colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
