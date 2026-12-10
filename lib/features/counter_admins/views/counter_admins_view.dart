// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/counter_admins_controller.dart';
import 'add_counter_admin_dialog.dart';
import 'counter_admin_card.dart';

class CounterAdminsView extends StatelessWidget {
  const CounterAdminsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CounterAdminsController>()) {
      Get.put(CounterAdminsController());
    }
    return GetBuilder<CounterAdminsController>(
      autoRemove: false,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            onAdd: () => Get.dialog(AddCounterAdminDialog(controller: c)),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 860) {
                return Column(
                  children: [
                    for (int i = 0; i < c.admins.length; i++) ...[
                      CounterAdminCard(
                        key: ValueKey(c.admins[i].id),
                        admin: c.admins[i],
                        onToggleActive: () => c.toggleActive(c.admins[i]),
                        onSave: (name, email, pass) => c.saveCredentials(
                          c.admins[i],
                          counterName: name,
                          email: email,
                          password: pass,
                        ),
                      ),
                      if (i < c.admins.length - 1) const SizedBox(height: 16),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < c.admins.length; i += 2) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CounterAdminCard(
                            key: ValueKey(c.admins[i].id),
                            admin: c.admins[i],
                            onToggleActive: () => c.toggleActive(c.admins[i]),
                            onSave: (name, email, pass) => c.saveCredentials(
                              c.admins[i],
                              counterName: name,
                              email: email,
                              password: pass,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: i + 1 < c.admins.length
                              ? CounterAdminCard(
                                  key: ValueKey(c.admins[i + 1].id),
                                  admin: c.admins[i + 1],
                                  onToggleActive: () =>
                                      c.toggleActive(c.admins[i + 1]),
                                  onSave: (name, email, pass) =>
                                      c.saveCredentials(
                                        c.admins[i + 1],
                                        counterName: name,
                                        email: email,
                                        password: pass,
                                      ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    if (i + 2 < c.admins.length) const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 740;
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                const Text(
                  'Counter Admins',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    letterSpacing: -0.2,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Main Admin Only',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.amber,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Create and manage counter login credentials. Sub-admins sign in with their counter email and password to open their counter panel.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );

        final addBtn = FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.person_add, size: 18),
          label: const Text('Add Counter Admin'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: AppColors.text,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 14), addBtn],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 16),
            addBtn,
          ],
        );
      },
    );
  }
}
