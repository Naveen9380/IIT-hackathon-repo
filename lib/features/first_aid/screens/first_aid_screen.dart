// ============================================================
// RoadSoS — Offline First Aid Library Screen
// Member 5 owns design; content loaded from bundled JSON
// ============================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/models.dart';

class FirstAidScreen extends StatefulWidget {
  final String? initialCategory;

  const FirstAidScreen({super.key, this.initialCategory});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  List<FirstAidArticle> _articles = [];
  bool _loading = true;
  String _language = 'en';
  String? _expandedId;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    try {
      final raw = await rootBundle
          .loadString('assets/data/first_aid_library.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _articles = data
            .map((e) => FirstAidArticle.fromJson(e as Map<String, dynamic>))
            .toList();
        _loading = false;
        if (widget.initialCategory != null) {
          _expandedId = _articles
              .firstWhere(
                (a) => a.category == widget.initialCategory,
                orElse: () => _articles.first,
              )
              .id;
        }
      });
    } catch (e) {
      setState(() {
        _articles = _fallbackArticles;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('First Aid Library'),
        backgroundColor: AppTheme.surfaceDark,
        actions: [
          // Language toggle
          TextButton(
            onPressed: () {
              setState(() {
                _language = _language == 'en' ? 'hi' : 'en';
              });
            },
            child: Text(
              _language == 'en' ? 'हिंदी' : 'English',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.primaryRed,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryRed))
          : Column(
              children: [
                // Offline indicator
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 8),
                  color: AppTheme.safeGreen.withOpacity(0.1),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off_rounded,
                          color: AppTheme.safeGreen, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        '100% available offline — no internet required',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.safeGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _articles.length,
                    itemBuilder: (_, i) {
                      final article = _articles[i];
                      final isExpanded = _expandedId == article.id;
                      final title = _language == 'en'
                          ? article.title
                          : article.titleHi;
                      final steps = _language == 'en'
                          ? article.steps
                          : article.stepsHi;

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? AppTheme.primaryRed.withOpacity(0.08)
                              : AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isExpanded
                                ? AppTheme.primaryRed.withOpacity(0.4)
                                : AppTheme.borderDark,
                          ),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: Text(
                                _categoryIcon(article.category),
                                style: const TextStyle(fontSize: 28),
                              ),
                              title: Text(title,
                                  style: AppTheme.titleLarge),
                              subtitle: article.requiresAmbulance
                                  ? Text(
                                      '🚑 Requires ambulance',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.criticalRed,
                                      ),
                                    )
                                  : null,
                              trailing: Icon(
                                isExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                color: AppTheme.textHint,
                              ),
                              onTap: () {
                                setState(() {
                                  _expandedId =
                                      isExpanded ? null : article.id;
                                });
                              },
                            ),
                            if (isExpanded) ...[
                              const Divider(color: AppTheme.borderDark),
                              if (article.urgencyNote != null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 0, 16, 8),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.criticalRed
                                          .withOpacity(0.1),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '⚠️ ${article.urgencyNote}',
                                      style:
                                          AppTheme.bodySmall.copyWith(
                                        color: AppTheme.criticalRed,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: steps.asMap().entries.map(
                                    (e) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            margin: const EdgeInsets.only(
                                                right: 10, top: 2),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color:
                                                  AppTheme.primaryRed
                                                      .withOpacity(0.2),
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${e.key + 1}',
                                                style: AppTheme.bodySmall
                                                    .copyWith(
                                                  color: AppTheme.primaryRed,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Text(
                                              e.value,
                                              style: AppTheme.bodyLarge
                                                  .copyWith(height: 1.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  String _categoryIcon(String category) {
    const icons = {
      'unconscious_victim': '😴',
      'bleeding': '🩸',
      'fractures': '🦴',
      'burns': '🔥',
      'choking': '😮',
      'cardiac_arrest': '🫀',
      'shock': '⚡',
      'spinal_injury': '🏥',
    };
    return icons[category] ?? '🩺';
  }
}

// Fallback data when JSON asset not available
final _fallbackArticles = [
  FirstAidArticle(
    id: '1',
    category: 'unconscious_victim',
    title: 'Unconscious Victim',
    titleHi: 'बेहोश पीड़ित',
    steps: [
      'Check for response — call name, tap shoulder',
      'Call 108 or ask someone else to call',
      'Open airway — tilt head back, lift chin',
      'Check for breathing — look, listen, feel (10 seconds)',
      'If not breathing — start CPR immediately',
      'Place in recovery position if breathing normally',
      'Do NOT leave the victim alone',
      'Reassure them until ambulance arrives',
    ],
    stepsHi: [
      'प्रतिक्रिया जाँचें — नाम बुलाएं, कंधा थपथपाएं',
      '108 पर कॉल करें',
      'वायुमार्ग खोलें — सिर पीछे झुकाएं',
      'श्वास जाँचें — देखें, सुनें, महसूस करें',
      'यदि सांस नहीं — तुरंत CPR शुरू करें',
      'यदि सांस है — रिकवरी पोजिशन में रखें',
    ],
    urgencyNote: 'Call 108 immediately. Do NOT move victim if spine injury suspected.',
    requiresAmbulance: true,
  ),
  FirstAidArticle(
    id: '2',
    category: 'bleeding',
    title: 'Heavy Bleeding',
    titleHi: 'भारी रक्तस्राव',
    steps: [
      'Apply firm direct pressure with clean cloth',
      'Do NOT remove cloth — add more on top if needed',
      'Raise the injured limb above heart level',
      'Maintain pressure for at least 10 minutes',
      'Do NOT apply tourniquet unless trained',
      'Call 108 if bleeding is severe or doesn\'t stop',
      'Keep victim calm — panic increases blood flow',
      'Monitor for signs of shock — pale skin, rapid pulse',
    ],
    stepsHi: [
      'साफ कपड़े से सीधा दबाव लगाएं',
      'कपड़ा न हटाएं — ऊपर और लगाएं',
      'घायल अंग को दिल से ऊपर उठाएं',
      '10 मिनट तक दबाव बनाए रखें',
    ],
    urgencyNote: 'If blood soaks through multiple cloths, call 108 immediately.',
    requiresAmbulance: true,
  ),
  FirstAidArticle(
    id: '3',
    category: 'cardiac_arrest',
    title: 'Cardiac Arrest / CPR',
    titleHi: 'हृदयाघात / CPR',
    steps: [
      'Call 108 immediately — do this FIRST',
      'Place heel of hand on center of chest',
      'Push hard and fast — 100-120 times per minute',
      'Allow chest to fully recoil between compressions',
      'Give 30 compressions then 2 rescue breaths',
      'Continue until help arrives or victim responds',
      'For children: use 2 fingers, gentler compressions',
      'Do NOT stop CPR — keep going until 108 arrives',
    ],
    stepsHi: [
      'तुरंत 108 पर कॉल करें',
      'हथेली छाती के केंद्र पर रखें',
      'जोर से और तेज दबाएं — 100-120 बार/मिनट',
      '30 दबाव, फिर 2 सांसें',
    ],
    urgencyNote: 'CPR must start within 4 minutes of cardiac arrest.',
    requiresAmbulance: true,
  ),
];
