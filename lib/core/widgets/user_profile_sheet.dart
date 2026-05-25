import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../theme/app_theme.dart';
import 'glass_container.dart';
import '../providers/data_providers.dart';


class UserProfileSheet extends ConsumerStatefulWidget {
  const UserProfileSheet({super.key});

  @override
  ConsumerState<UserProfileSheet> createState() => _UserProfileSheetState();
}

class _UserProfileSheetState extends ConsumerState<UserProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(demoStateProvider).profile;
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email ?? '');
    _phoneController = TextEditingController(text: profile.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets.bottom;
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;
    final isAr = language == 'ar';
    final profile = demoState.profile;

    // Calculate metrics
    final totalTransactions = demoState.transactions.length;
    final totalWallets = demoState.wallets.length;
    final netWorth = demoState.wallets.fold<int>(0, (sum, w) {
      if (w.currencyOrUnit == profile.preferences.defaultCurrency) {
        return sum + w.currentBalance;
      }
      return sum;
    });

    final currencyFormatter = NumberFormat.currency(
      locale: 'en',
      symbol: '${profile.preferences.defaultCurrency} ',
      decimalDigits: 0,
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

                // Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.neonPurple.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_rounded, color: AppColors.neonPurple),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isAr ? 'الملف الشخصي' : 'User Profile',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // Photo Banner
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.neonPurple, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonPurple.withOpacity(0.3),
                              blurRadius: 15,
                            ),
                          ],
                          image: const DecorationImage(
                            image: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ).animate().scale(curve: Curves.easeOutBack, duration: 400.ms),
                      const SizedBox(height: 10),
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        profile.email ?? 'mohamed@sidekick.dev',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontFamily: 'Outfit',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Statistics Metrics row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.account_balance_wallet_rounded, color: AppColors.neonMint, size: 20),
                            const SizedBox(height: 6),
                            Text(
                              isAr ? 'صافي الأصول' : 'Net Assets',
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currencyFormatter.format(netWorth / 100),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.receipt_long_rounded, color: AppColors.neonPurple, size: 20),
                            const SizedBox(height: 6),
                            Text(
                              isAr ? 'معاملات مسجلة' : 'Ledger Entries',
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalTransactions',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppColors.cardBorder.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.dashboard_rounded, color: AppColors.neonPink, size: 20),
                            const SizedBox(height: 6),
                            Text(
                              isAr ? 'المحافظ الفعالة' : 'Active Wallets',
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$totalWallets',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Form fields
                Text(
                  isAr ? 'البيانات الشخصية' : 'Personal Details',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.neonPurple),
                ),
                const SizedBox(height: 12),

                // Name Input
                TextFormField(
                  controller: _nameController,
                  validator: (value) => value == null || value.trim().isEmpty ? (isAr ? 'الاسم مطلوب' : 'Name is required') : null,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    labelText: isAr ? 'الاسم بالكامل' : 'Full Name',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.badge_rounded, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                // Email Input
                TextFormField(
                  controller: _emailController,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final emailReg = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      if (!emailReg.hasMatch(value)) {
                        return isAr ? 'البريد الإلكتروني غير صالح' : 'Invalid email address';
                      }
                    }
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: isAr ? 'البريد الإلكتروني' : 'Email Address',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.email_rounded, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone Input
                TextFormField(
                  controller: _phoneController,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: isAr ? 'رقم الهاتف' : 'Phone Number',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.phone_rounded, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.cardBorder.withOpacity(0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 30),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          _isSaving = true;
                        });
                        
                        // Simulate network save latency
                        await Future.delayed(const Duration(milliseconds: 700));
                        
                        ref.read(demoStateProvider.notifier).updateProfileDetails(
                          _nameController.text.trim(),
                          _emailController.text.trim(),
                          _phoneController.text.trim(),
                        );
                        
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded, color: AppColors.neonGreen),
                                  const SizedBox(width: 10),
                                  Text(isAr 
                                    ? 'تم حفظ بيانات الملف الشخصي بنجاح!' 
                                    : 'Profile details saved successfully!'),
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
                      elevation: 4,
                    ),
                    child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isAr ? 'حفظ التعديلات' : 'Save Changes',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
