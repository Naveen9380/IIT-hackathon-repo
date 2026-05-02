// ============================================================
// RoadSoS — Emergency Contacts Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/providers.dart';
import '../../../data/models/models.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactsProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: Column(
        children: [
          // Info banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppTheme.primaryRed.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppTheme.primaryRed, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'These contacts receive SMS + WhatsApp alerts when you press SOS. '
                    'Max ${AppConstants.maxEmergencyContacts} contacts.',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Contacts list
          Expanded(
            child: contacts.isEmpty
                ? _EmptyContactsState(
                    onAdd: () => _showAddDialog(context, ref))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: contacts.length,
                    itemBuilder: (_, i) => _ContactCard(
                      contact: contacts[i],
                      onDelete: () => ref
                          .read(contactsProvider.notifier)
                          .remove(contacts[i].id),
                      onTest: () => _testAlert(contacts[i]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: contacts.length < AppConstants.maxEmergencyContacts
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context, ref),
              backgroundColor: AppTheme.primaryRed,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Add Contact'),
            )
          : null,
    );
  }

  Future<void> _testAlert(EmergencyContact contact) async {
    const testMsg = '🔔 TEST ALERT from RoadSoS — '
        'This is a test message to verify your emergency contact is set up correctly. '
        'No action required. If received, your setup is working!';
    final uri = Uri(
      scheme: 'sms',
      path: contact.phone,
      queryParameters: {'body': testMsg},
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relationCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Emergency Contact',
                style: AppTheme.headlineLarge),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_rounded),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(
                labelText: 'Phone Number *',
                prefixIcon: Icon(Icons.phone_rounded),
                hintText: '+91 XXXXXXXXXX',
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: relationCtrl,
              decoration: const InputDecoration(
                labelText: 'Relation (optional)',
                prefixIcon: Icon(Icons.favorite_rounded),
                hintText: 'e.g. Father, Spouse, Friend',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
                  final contact = EmergencyContact(
                    id: const Uuid().v4(),
                    name: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    relation: relationCtrl.text.trim().isEmpty
                        ? null
                        : relationCtrl.text.trim(),
                  );
                  try {
                    await ref
                        .read(contactsProvider.notifier)
                        .add(contact);
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  }
                }
              },
              child: const Text('Save Contact'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final EmergencyContact contact;
  final VoidCallback onDelete;
  final VoidCallback onTest;

  const _ContactCard({
    required this.contact,
    required this.onDelete,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryRed.withOpacity(0.2),
                child: Text(
                  contact.name[0].toUpperCase(),
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: AppTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(contact.phone, style: AppTheme.bodySmall),
                    if (contact.relation != null)
                      Text(
                        contact.relation!,
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.primaryRed,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppTheme.textHint),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _chip(
                contact.smsEnabled ? '✅ SMS' : '❌ SMS',
                contact.smsEnabled,
              ),
              const SizedBox(width: 8),
              _chip(
                contact.whatsAppEnabled ? '✅ WhatsApp' : '❌ WhatsApp',
                contact.whatsAppEnabled,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onTest,
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Test Alert'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                  textStyle: AppTheme.bodySmall
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active
              ? AppTheme.safeGreen.withOpacity(0.1)
              : AppTheme.borderDark,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: active ? AppTheme.safeGreen : AppTheme.textHint,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _EmptyContactsState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyContactsState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts_rounded,
                size: 80,
                color: AppTheme.textHint.withOpacity(0.5)),
            const SizedBox(height: 20),
            Text(
              'No Emergency Contacts',
              style: AppTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Add contacts who should be notified\nwhen you press SOS.',
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Add First Contact'),
            ),
          ],
        ),
      ),
    );
  }
}
