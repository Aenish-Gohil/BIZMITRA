import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/voice_button.dart';
import '../controllers/voice_controller.dart';
import '../models/voice_model.dart';

class VoiceAssistantModal extends ConsumerStatefulWidget {
  const VoiceAssistantModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceAssistantModal(),
    );
  }

  @override
  ConsumerState<VoiceAssistantModal> createState() => _VoiceAssistantModalState();
}

class _VoiceAssistantModalState extends ConsumerState<VoiceAssistantModal> {
  final List<String> _samplePrompts = [
    'Ramesh ne 5 biscuit na packet ₹250 ma vechya',
    'Today ₹1500 electricity bill pay karyo',
    'Biscuit na 20 packet stock ma add karo',
    'Ramesh pase ketla baki che?',
  ];

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceControllerProvider);

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderDark,
              borderRadius: AppRadius.radiusFull,
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.aiGradientStart.withOpacity(0.12),
                  borderRadius: AppRadius.radiusSm,
                ),
                child: const Icon(Icons.auto_awesome, color: AppColors.aiGradientStart, size: 18),
              ),
              const SizedBox(width: 8),
              Text(
                'BizMitra Voice Assistant',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () {
                  ref.read(voiceControllerProvider.notifier).reset();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Center Voice Button with Glow
          VoiceButton(
            isListening: voiceState.isListening,
            size: 72,
            onTap: () {
              ref.read(voiceControllerProvider.notifier).startListening();
            },
          ),
          const SizedBox(height: 16),

          // Status & Transcript Box
          Text(
            voiceState.isListening
                ? 'Listening... Speak in Gujarati, Hindi or English'
                : voiceState.isProcessing
                    ? 'Processing your business command...'
                    : 'Tap mic or pick a quick command below:',
            style: AppTypography.bodySmall.copyWith(
              color: voiceState.isListening ? AppColors.primary : AppColors.textSecondary,
              fontWeight: voiceState.isListening ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          if (voiceState.currentTranscript.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.radiusMd,
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Text(
                '“${voiceState.currentTranscript}”',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Confirmation View before executing financial updates
          if (voiceState.isConfirmation && voiceState.parsedCommand != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.radiusLg,
                border: Border.all(color: AppColors.primaryLight, width: 1.5),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Confirm Business Action',
                        style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    voiceState.parsedCommand!.explanation,
                    style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Cancel',
                          variant: AppButtonVariant.outline,
                          height: 42,
                          onPressed: () {
                            ref.read(voiceControllerProvider.notifier).reset();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          text: 'Confirm & Save',
                          height: 42,
                          onPressed: () async {
                            final ok = await ref.read(voiceControllerProvider.notifier).executeConfirmedAction();
                            if (ok && mounted) {
                              Future.delayed(const Duration(milliseconds: 1200), () {
                                if (mounted) Navigator.of(context).pop();
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else if (voiceState.status == VoiceState.success) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: AppRadius.radiusMd,
                border: Border.all(color: AppColors.success.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.successDark, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      voiceState.successMessage ?? 'Action completed successfully!',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.successDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (voiceState.status == VoiceState.error) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorSoft,
                borderRadius: AppRadius.radiusMd,
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Text(
                voiceState.errorMessage ?? 'Command not recognized',
                style: AppTypography.bodySmall.copyWith(color: AppColors.errorDark),
                textAlign: TextAlign.center,
              ),
            ),
          ],

          // Quick Suggestion Chips (Gujarati / Hindi / English)
          if (!voiceState.isConfirmation && voiceState.status != VoiceState.success) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _samplePrompts.map((prompt) {
                return ActionChip(
                  label: Text(
                    prompt,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: AppColors.surfaceVariant,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.radiusFull,
                    side: const BorderSide(color: AppColors.border),
                  ),
                  onPressed: () {
                    ref.read(voiceControllerProvider.notifier).startListening(samplePrompt: prompt);
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
