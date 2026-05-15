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

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    try {
      final raw = await rootBundle.loadString('assets/data/first_aid_library.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _articles = data.map((e) => FirstAidArticle.fromJson(e as Map<String, dynamic>)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: Text(
          _language == 'en' ? 'First Aid Library' : 'प्राथमिक चिकित्सा',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppTheme.surfaceDark,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _language = _language == 'en' ? 'hi' : 'en';
              });
            },
            child: Text(
              _language == 'en' ? 'हिंदी' : 'English',
              style: const TextStyle(
                color: AppTheme.primaryRed,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _articles.length,
              itemBuilder: (context, index) {
                final article = _articles[index];
                final title = _language == 'en' ? article.title : article.titleHi;
                final steps = _language == 'en' ? article.steps : article.stepsHi;

                return Card(
                  color: AppTheme.cardDark,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent, // Remove line
                    ),
                    child: ExpansionTile(
                      iconColor: AppTheme.primaryRed,
                      collapsedIconColor: Colors.white70,
                      initiallyExpanded: widget.initialCategory == article.category,
                      title: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      children: [
                        if (article.urgencyNote != null)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.criticalRed.withOpacity(0.2), // Red-tinted box
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.criticalRed),
                            ),
                            child: Text(
                              '⚠️ ${article.urgencyNote}',
                              style: const TextStyle(
                                color: AppTheme.criticalRed, // High contrast text
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: steps.map((step) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Text(
                                  step,
                                  style: const TextStyle(
                                    color: Colors.white, // High contrast text
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
