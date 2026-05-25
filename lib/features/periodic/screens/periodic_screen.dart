import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/models/periodic_blueprint.dart';
import '../../../core/models/wallet.dart';
import '../../../core/models/space.dart';
import '../../../core/localization/l10n.dart';

class PeriodicScreen extends ConsumerWidget {
  const PeriodicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;
    final blueprints = demoState.periodicBlueprints;

    final currencyFormatter = NumberFormat.currency(locale: 'en', symbol: '$defaultCurrency ', decimalDigits: 0);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(

          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.translate('periodic_title', language),
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  L10n.translate('periodic_subtitle', language),
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 35),

                if (blueprints.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        isAr ? 'لا توجد اشتراكات مجدولة حالياً.' : 'No periodic schedules configured yet.',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: blueprints.length,
                    itemBuilder: (context, index) {
                      final bp = blueprints[index];
                      
                      // Find associated wallet
                      final wallet = demoState.wallets.firstWhere(
                        (w) => w.id == bp.walletId,
                        orElse: () => Wallet(id: '', name: 'عام', type: WalletType.CASH, currencyOrUnit: defaultCurrency, currentBalance: 0, createdAt: DateTime.now()),
                      );

                      // Match localization metadata
                      String title = isAr ? 'اشتراك دوري مخصص' : 'Custom Periodic Subscription';
                      String cronDesc = isAr ? 'تكرار مخصص: ${bp.cronExpression}' : 'Custom cron: ${bp.cronExpression}';

                      if (bp.id == 'pr_1') {
                        title = L10n.translate('internet_bill', language);
                        cronDesc = L10n.translate('internet_bill_cron', language);
                      } else if (bp.id == 'pr_2') {
                        title = L10n.translate('netflix_sub', language);
                        cronDesc = L10n.translate('netflix_sub_cron', language);
                      } else if (bp.id == 'pr_3') {
                        title = L10n.translate('laptop_installment', language);
                        cronDesc = L10n.translate('laptop_installment_cron', language);
                      }

                      return _buildPeriodicCard(
                        context,
                        ref,
                        bp: bp,
                        title: title,
                        cronDesc: cronDesc,
                        walletName: getLocalizedWalletName(wallet.name, language),
                        formatter: currencyFormatter,
                        language: language,
                        index: index,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodicCard(
    BuildContext context,
    WidgetRef ref, {
    required PeriodicBlueprint bp,
    required String title,
    required String cronDesc,
    required String walletName,
    required NumberFormat formatter,
    required String language,
    required int index,
  }) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => PeriodicBlueprintDetailsSheet(bp: bp, title: title, cronDesc: cronDesc),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GlassContainer(
          margin: const EdgeInsets.only(bottom: 20),
          borderColor: AppColors.neonPurple.withOpacity(0.15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    formatter.format(bp.amount / 100),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.neonPink,
                      fontFamily: 'Outfit',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.cardBorder, height: 1),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, color: AppColors.neonMint, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            cronDesc,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Icon(Icons.account_balance_rounded, color: AppColors.textSecondary, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            walletName,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        bp.autoCommit ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                        color: bp.autoCommit ? AppColors.neonGreen : AppColors.neonGold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        bp.autoCommit
                            ? L10n.translate('auto_commit_status', language)
                            : L10n.translate('manual_commit_status', language),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: bp.autoCommit ? AppColors.neonGreen : AppColors.neonGold,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.settings_rounded, color: AppColors.textMuted, size: 18),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms, duration: 400.ms).scale(begin: const Offset(0.96, 0.96), curve: Curves.easeOutBack);
  }
}

class PeriodicBlueprintDetailsSheet extends ConsumerStatefulWidget {
  final PeriodicBlueprint bp;
  final String title;
  final String cronDesc;
  const PeriodicBlueprintDetailsSheet({
    super.key,
    required this.bp,
    required this.title,
    required this.cronDesc,
  });

  @override
  ConsumerState<PeriodicBlueprintDetailsSheet> createState() => _PeriodicBlueprintDetailsSheetState();
}

class _PeriodicBlueprintDetailsSheetState extends ConsumerState<PeriodicBlueprintDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late bool _autoCommit;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: (widget.bp.amount / 100).toStringAsFixed(2));
    _autoCommit = widget.bp.autoCommit;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets.bottom;
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    final defaultCurrency = demoState.profile.preferences.defaultCurrency;

    final wallet = demoState.wallets.firstWhere(
      (w) => w.id == widget.bp.walletId,
      orElse: () => Wallet(id: '', name: 'عام', type: WalletType.CASH, currencyOrUnit: defaultCurrency, currentBalance: 0, createdAt: DateTime.now()),
    );

    final space = demoState.spaces.firstWhere(
      (s) => s.id == widget.bp.spaceId,
      orElse: () => Space(id: '', name: 'شخصي', icon: 'person_rounded', color: '#888', createdAt: DateTime.now()),
    );

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: GlassContainer(
        borderRadius: 30,
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + padding),
        borderColor: AppColors.neonPurple.withOpacity(0.3),
        gradientColors: [
          AppColors.cardBackground.withOpacity(0.95),
          AppColors.background.withOpacity(0.98),
        ],
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.neonPurple.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.settings_suggest_rounded, color: AppColors.neonPurple),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isAr ? 'تعديل جدول الاشتراك' : 'Edit Billing Schedule',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    widget.title,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 25),

                // Amount Text Field
                TextFormField(
                  controller: _amountController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return isAr ? 'المبلغ مطلوب' : 'Amount is required';
                    }
                    if (double.tryParse(val) == null) {
                      return isAr ? 'رقم غير صحيح' : 'Invalid number';
                    }
                    return null;
                  },
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: isAr ? 'قيمة الاشتراك / القسط' : 'Subscription / Installment Value',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.payments_rounded, color: AppColors.textSecondary),
                    suffixText: wallet.currencyOrUnit,
                    suffixStyle: const TextStyle(color: AppColors.neonPink, fontWeight: FontWeight.bold),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 20),

                // Auto Commit switch list tile
                SwitchListTile(
                  title: Text(
                    isAr ? 'الدفع والتأكيد التلقائي' : 'Auto-Commit / Auto-Pay',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  subtitle: Text(
                    isAr 
                        ? 'سيقوم التطبيق بتسجيل المعاملة تلقائياً في التاريخ المحدد دون الحاجة لموافقتك.' 
                        : 'The app will record the transaction automatically on the scheduled date without asking.',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  value: _autoCommit,
                  onChanged: (val) {
                    setState(() {
                      _autoCommit = val;
                    });
                  },
                  activeColor: AppColors.neonPurple,
                  activeTrackColor: AppColors.neonPurple.withOpacity(0.3),
                  inactiveThumbColor: AppColors.textMuted,
                  inactiveTrackColor: AppColors.cardBorder.withOpacity(0.3),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 20),

                // Schedule Details List
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        isAr ? 'التكرار والجدولة' : 'Frequency', 
                        widget.cronDesc, 
                        Icons.calendar_month_rounded,
                      ),
                      const Divider(color: AppColors.cardBorder, height: 20),
                      _buildInfoRow(
                        isAr ? 'الحساب الممول' : 'Funding Wallet', 
                        getLocalizedWalletName(wallet.name, language), 
                        Icons.account_balance_wallet_rounded,
                      ),
                      const Divider(color: AppColors.cardBorder, height: 20),
                      _buildInfoRow(
                        isAr ? 'مساحة الميزانية' : 'Space Context', 
                        getLocalizedSpaceName(space.id, space.name, language), 
                        space.id == 'sp_1' ? Icons.person_rounded : Icons.people_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                // Actions: Save & Delete Row
                Row(
                  children: [
                    // Delete Button
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(demoStateProvider.notifier).deletePeriodicBlueprint(widget.bp.id);
                            Navigator.pop(context);
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.delete_forever_rounded, color: AppColors.neonRed),
                                    const SizedBox(width: 10),
                                    Text(isAr 
                                        ? 'تم إلغاء وحذف جدولة الاشتراك بنجاح!' 
                                        : 'Billing schedule canceled and deleted!'),
                                  ],
                                ),
                                backgroundColor: AppColors.cardBackground,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.neonRed.withOpacity(0.1),
                            foregroundColor: AppColors.neonRed,
                            side: const BorderSide(color: AppColors.neonRed, width: 1.2),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.delete_forever_rounded, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                isAr ? 'إلغاء' : 'Delete',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Save Button
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : () async {
                            if (_formKey.currentState!.validate()) {
                              setState(() {
                                _isSaving = true;
                              });

                              // Simulate minor network save latency
                              await Future.delayed(const Duration(milliseconds: 500));

                              final doubleVal = double.parse(_amountController.text.trim());
                              final amountCents = (doubleVal * 100).toInt();

                              ref.read(demoStateProvider.notifier).updatePeriodicBlueprint(
                                widget.bp.id,
                                amount: amountCents,
                                autoCommit: _autoCommit,
                              );

                              if (mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: AppColors.neonMint),
                                        const SizedBox(width: 10),
                                        Text(isAr 
                                            ? 'تم حفظ وتحديث الاشتراك بنجاح!' 
                                            : 'Subscription schedule saved!'),
                                      ],
                                    ),
                                    backgroundColor: AppColors.cardBackground,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: BorderSide(color: AppColors.neonPurple.withOpacity(0.4)),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.neonPurple,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.neonPurple.withOpacity(0.4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _isSaving
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  isAr ? 'حفظ التغييرات' : 'Save Changes',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }
}
