import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/section_band.dart';
import 'auth_screen.dart';
import 'order_confirmation_screen.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.state.profile.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    await widget.state.updateProfile(name: name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showBrutalistConfirmDialog(
      context: context,
      title: 'Log Out',
      message: 'Are you sure you want to log out of this account?',
      confirmLabel: 'Log Out',
      isDanger: true,
    );
    if (!confirmed) return;

    await widget.state.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => AuthScreen(state: widget.state)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final profile = widget.state.profile;
        final orderHistory = widget.state.orderHistory;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Settings')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BrutalistCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: BrutalistColors.softSurface,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          profile.firstName.substring(0, 1),
                          style: const TextStyle(
                            color: BrutalistColors.espresso,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name.isEmpty
                                  ? 'Cafe Bliss Member'
                                  : profile.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email.isEmpty
                                  ? 'No email saved'
                                  : profile.email,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionBand(title: 'Account Details'),
                BrutalistCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Display Name',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Hem Eamsocheat',
                        ),
                      ),
                      const SizedBox(height: 16),
                      BrutalistButton(
                        label: 'Save Changes',
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SectionBand(
                  title: 'Recent Orders',
                  trailing: '${orderHistory.length}',
                ),
                if (orderHistory.isEmpty)
                  BrutalistCard(
                    child: Text(
                      'No orders placed yet. Your pickup receipts will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  Column(
                    children: orderHistory.take(5).map((order) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => OrderConfirmationScreen(
                                  state: widget.state,
                                  order: order,
                                ),
                              ),
                            );
                          },
                          child: BrutalistCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Order ${order.id} • ${order.totalItems} items',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        BrutalistFormatters.orderDate(
                                          order.createdAt,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    BrutalistBadge.forTag(order.status.label),
                                    const SizedBox(height: 4),
                                    Text(
                                      BrutalistFormatters.price(order.total),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelLarge,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 20),
                BrutalistButton(
                  label: 'Log Out',
                  variant: BrutalistButtonVariant.danger,
                  onPressed: _logout,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
