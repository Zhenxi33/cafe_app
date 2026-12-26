import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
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
        const SnackBar(content: Text('NAME CANNOT BE EMPTY')),
      );
      return;
    }

    await widget.state.updateProfile(name: name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PROFILE SAVED')),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showBrutalistConfirmDialog(
      context: context,
      title: 'LOG OUT',
      message: 'Are you sure you want to log out of this account?',
      confirmLabel: '[ LOG OUT ]',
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
          appBar: AppBar(title: const Text('PROFILE & SETTINGS')),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: BrutalistColors.concrete,
                    border: Border(
                      bottom: BorderSide(
                        color: BrutalistColors.black,
                        width: BrutalistTheme.borderWidth,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        color: BrutalistColors.black,
                        alignment: Alignment.center,
                        child: Text(
                          profile.firstName.substring(0, 1),
                          style: const TextStyle(
                            fontFamily: BrutalistTheme.monoFont,
                            color: BrutalistColors.background,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (profile.name.isEmpty
                                      ? 'CAFE BLISS MEMBER'
                                      : profile.name)
                                  .toUpperCase(),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email.isEmpty
                                  ? 'NO EMAIL SAVED'
                                  : profile.email,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionBand(
                  title: 'ACCOUNT DETAILS',
                  topBorder: false,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISPLAY NAME',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your name...',
                        ),
                      ),
                      const SizedBox(height: 16),
                      BrutalistButton(
                        label: '[ SAVE CHANGES ]',
                        onPressed: _saveProfile,
                      ),
                    ],
                  ),
                ),
                SectionBand(title: 'RECENT ORDERS (${orderHistory.length})'),
                if (orderHistory.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No orders placed yet. Your receipts will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  Column(
                    children: orderHistory.take(5).map((order) {
                      return InkWell(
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
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: BrutalistColors.black,
                                width: BrutalistTheme.borderWidth,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ORDER ${order.id} • ${order.totalItems} ITEMS',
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
                                          ?.copyWith(fontSize: 11.5),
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
                      );
                    }).toList(),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: BrutalistButton(
                    label: '[ LOG OUT ]',
                    variant: BrutalistButtonVariant.danger,
                    onPressed: _logout,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
