// ============================================================
// RoadSoS — Chatbot (Triage Decision Engine) Screen
// Member 3 owns logic; Member 1 owns navigation/state integration
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/providers.dart';
import '../../../core/utils/app_router.dart';
import '../../../data/models/models.dart';

// ── Question Data ─────────────────────────────────────────
final _questions = <ChatbotQuestion>[
  ChatbotQuestion(
    id: 0,
    question: 'Is the person conscious?',
    options: ['Yes', 'No', 'Not Sure'],
    hint: 'Call their name. Tap their shoulder.',
  ),
  ChatbotQuestion(
    id: 1,
    question: 'Are they breathing normally?',
    options: ['Yes', 'No', 'Not Sure'],
    hint: 'Watch chest. Listen for breath. Feel airflow.',
  ),
  ChatbotQuestion(
    id: 2,
    question: 'Is there visible bleeding?',
    options: ['Heavy Bleeding', 'Minor Bleeding', 'No Bleeding'],
    hint: 'Heavy = blood soaking through clothing.',
  ),
  ChatbotQuestion(
    id: 3,
    question: 'Do you suspect a neck or spine injury?',
    options: ['Yes', 'No', 'Not Sure'],
    hint: 'High-speed crash or fall from height — suspect YES.',
  ),
  ChatbotQuestion(
    id: 4,
    question: 'How many people are injured?',
    options: ['1 Person', '2 to 5', 'More than 5'],
  ),
  ChatbotQuestion(
    id: 5,
    question: 'Is the victim an infant or child (under 12)?',
    options: ['Yes', 'No'],
    hint: 'Child CPR is different — the app will guide you.',
  ),
  ChatbotQuestion(
    id: 6,
    question: 'Is the victim experiencing chest pain or difficulty breathing?',
    options: ['Yes', 'No', 'Not Sure'],
    hint: 'Clutching chest, gasping, pale/blue lips.',
  ),
  ChatbotQuestion(
    id: 7,
    question: 'Are you alone at the scene?',
    options: ['Yes, alone', 'Others are helping'],
    hint: 'If alone, prioritize calling for help before first aid.',
  ),
];

// ── Severity Decision Engine ──────────────────────────────
String calculateSeverity(Map<int, String> r) {
  final conscious = r[0] ?? '';
  final breathing = r[1] ?? '';
  final bleeding = r[2] ?? '';
  final spine = r[3] ?? '';
  final victims = r[4] ?? '';
  final isChild = r[5] ?? '';
  final chestPain = r[6] ?? '';

  // Rule 1: Unconscious + not breathing = CRITICAL (cardiac arrest)
  if ((conscious == 'No' || conscious == 'Not Sure') &&
      (breathing == 'No' || breathing == 'Not Sure')) {
    return AppConstants.severityCritical;
  }
  // Rule 2: Unconscious breathing = CRITICAL (recovery position needed)
  if (conscious == 'No' && breathing == 'Yes') {
    return AppConstants.severityCritical;
  }
  // Rule 3: Heavy bleeding + spine = CRITICAL
  if (bleeding == 'Heavy Bleeding' && (spine == 'Yes' || spine == 'Not Sure')) {
    return AppConstants.severityCritical;
  }
  // Rule 4: Mass casualty
  if (victims == 'More than 5') return AppConstants.severityCritical;
  // Rule 5: Child + unconscious
  if (isChild == 'Yes' && conscious != 'Yes') {
    return AppConstants.severityCritical;
  }
  // Rule 6: Chest pain / breathing difficulty
  if (chestPain == 'Yes') return AppConstants.severityCritical;
  // Rule 7: Heavy bleeding alone
  if (bleeding == 'Heavy Bleeding') return AppConstants.severityModerate;
  // Rule 8: Minor bleeding + spine concern
  if (bleeding == 'Minor Bleeding' && spine == 'Yes') {
    return AppConstants.severityModerate;
  }
  // Default safe
  return AppConstants.severityLow;
}

String generateSummary(Map<int, String> r, String severity) {
  final parts = <String>[];
  final conscious = r[0] ?? 'unknown';
  final breathing = r[1] ?? 'unknown';
  final bleeding = r[2] ?? 'unknown';
  final spine = r[3] ?? '';
  final victims = r[4] ?? '1';
  final isChild = r[5] ?? 'No';
  final chestPain = r[6] ?? 'No';

  parts.add('Victim: ${isChild == 'Yes' ? 'Child' : 'Adult'}');
  parts.add('Conscious: $conscious');
  parts.add('Breathing: $breathing');
  parts.add('Bleeding: $bleeding');
  if (spine == 'Yes' || spine == 'Not Sure') {
    parts.add('Suspected spinal injury');
  }
  if (chestPain == 'Yes') parts.add('Chest pain / breathing difficulty');
  parts.add('Victims: $victims');
  parts.add('Severity: $severity');

  return '${parts.join(' | ')}. Ambulance required: ${severity == AppConstants.severityCritical ? 'YES — call 108 immediately' : severity == AppConstants.severityModerate ? 'Recommended' : 'Monitor situation'}.';
}

// ── Screen ────────────────────────────────────────────────
class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _animate() {
    _slideController.reset();
    _slideController.forward();
  }

  void _answer(String option) {
    final chatbot = ref.read(chatbotProvider.notifier);
    final state = ref.read(chatbotProvider);
    chatbot.answer(state.currentQuestion, option);

    final newState = ref.read(chatbotProvider);
    if (newState.isComplete) {
      _showResult(newState.responses);
    } else {
      _animate();
    }
  }

  void _goBack() {
    ref.read(chatbotProvider.notifier).goBack();
    _animate();
  }

  void _showResult(Map<int, String> responses) {
    final severity = calculateSeverity(responses);
    final summary = generateSummary(responses, severity);
    ref.read(chatbotProvider.notifier).setSeverity(severity);

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.severityResult,
      arguments: {
        'severity': severity,
        'summary': summary,
        'responses': responses,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatbotProvider);
    final q = _questions[state.currentQuestion.clamp(0, _questions.length - 1)];
    final progress = (state.currentQuestion + 1) / _questions.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Emergency Triage'),
        backgroundColor: AppTheme.surfaceDark,
        leading: state.currentQuestion > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _goBack,
              )
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  ref.read(chatbotProvider.notifier).reset();
                  Navigator.pop(context);
                },
              ),
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.borderDark,
            valueColor: AlwaysStoppedAnimation(AppTheme.primaryRed),
            minHeight: 3,
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                Text(
                  'Question ${state.currentQuestion + 1} of ${_questions.length}',
                  style: AppTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  '${(progress * 100).round()}% complete',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.primaryRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),

                    // Question
                    Text(
                      q.question,
                      style: AppTheme.displayMedium.copyWith(
                        height: 1.3,
                      ),
                    ),

                    if (q.hint != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.warningAmber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.warningAmber.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: AppTheme.warningAmber, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                q.hint!,
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.warningAmber,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // Answer options
                    ...q.options.map(
                      (option) => _AnswerButton(
                        option: option,
                        onTap: () => _answer(option),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Always-visible 108 footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: AppTheme.criticalRed.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.phone_rounded,
                    color: AppTheme.primaryRed, size: 16),
                const SizedBox(width: 8),
                Text(
                  'When in doubt — call 108 immediately',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.primaryRed,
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
}

class _AnswerButton extends StatefulWidget {
  final String option;
  final VoidCallback onTap;

  const _AnswerButton({required this.option, required this.onTap});

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        transform: Matrix4.identity()
          ..scale(_pressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          color: _pressed
              ? AppTheme.primaryRed.withOpacity(0.15)
              : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _pressed
                ? AppTheme.primaryRed
                : AppTheme.borderDark,
            width: _pressed ? 2 : 1,
          ),
          boxShadow: _pressed ? AppTheme.cardShadow : [],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.option,
                style: AppTheme.titleLarge.copyWith(
                  color: _pressed
                      ? AppTheme.primaryRed
                      : AppTheme.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: _pressed
                  ? AppTheme.primaryRed
                  : AppTheme.textHint,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
