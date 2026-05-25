
class L10n {
  static String translate(String key, String lang) {
    final Map<String, Map<String, String>> localized = {
      // Common / General
      'welcome': {'ar': 'أهلاً بك،', 'en': 'Welcome,'},
      'personal': {'ar': 'شخصي', 'en': 'Personal'},
      'family': {'ar': 'عائلي', 'en': 'Family'},
      'updated_now': {'ar': 'محدّث الآن', 'en': 'Updated Now'},
      
      // Bottom Navigation Bar
      'nav_home': {'ar': 'الرئيسية', 'en': 'Home'},
      'nav_assets': {'ar': 'الأصول', 'en': 'Assets'},
      'nav_transactions': {'ar': 'المعاملات', 'en': 'Transactions'},
      'nav_periodic': {'ar': 'الجدولة', 'en': 'Schedules'},

      // Dashboard Screen
      'net_worth': {'ar': 'صافي الثروة', 'en': 'Net Worth'},
      'monthly_spent': {'ar': 'مصاريف المساحة', 'en': 'Space Expenses'},
      'month_change': {'ar': '+2.4% هذا الشهر', 'en': '+2.4% this month'},
      'budget_total': {'ar': 'من إجمالي الميزانية', 'en': 'of total budget'},
      'pending_bills_title': {'ar': 'قسط أو فاتورة مستحقة الدفع!', 'en': 'Due bill or subscription!'},
      'pending_bill_desc': {'ar': 'فاتورة الإنترنت WE - بقيمة 145', 'en': 'WE Internet bill - Value of 145'},
      'confirm_payment': {'ar': 'تأكيد الدفع', 'en': 'Confirm Payment'},
      'bill_paid_success': {'ar': 'تم خصم الفاتورة وتحديث الأرصدة بنجاح!', 'en': 'Bill deducted and balances updated successfully!'},
      'weekly_analytics': {'ar': 'تحليلات المصاريف الأسبوعية', 'en': 'Weekly Expense Analytics'},
      'assigned_budgets': {'ar': 'الميزانيات المحددة للإنفاق', 'en': 'Assigned Budgets'},
      'quick_record': {'ar': 'سجل معاملة سريعة', 'en': 'Quick Record Transaction'},
      'change_currency_desc': {
        'ar': 'سيتم تغيير العملة الافتراضية للتطبيق وإعادة حساب الميزانيات والمدخرات فوراً بناءً على اختيارك.',
        'en': 'The app\'s default currency will be changed and budgets/savings recalculated immediately.'
      },
      'select_country_title': {
        'ar': 'اختر الدولة والعملة الافتراضية',
        'en': 'Select Country & Default Currency'
      },
      'change_currency_success': {
        'ar': 'تم تغيير العملة الافتراضية بنجاح!',
        'en': 'Default currency updated successfully!'
      },
      'add_tx_title': {'ar': 'سجل معاملة مالية جديدة', 'en': 'Record New Financial Transaction'},
      'expense': {'ar': 'مصاريف', 'en': 'Expense'},
      'income': {'ar': 'دخل', 'en': 'Income'},
      'amount': {'ar': 'المبلغ', 'en': 'Amount'},
      'wallet_source': {'ar': 'محفظة الدفع / الإيداع', 'en': 'Funding / Deposit Wallet'},
      'category': {'ar': 'تصنيف المعاملة والكاتيجوري', 'en': 'Transaction Tag & Category'},
      'note_hint': {'ar': 'اكتب تفاصيل أو ملاحظة المعاملة...', 'en': 'Write transaction details or notes...'},
      'confirm_record': {'ar': 'تسجيل وإضافة المعاملة', 'en': 'Record & Add Transaction'},
      'manual_tx': {'ar': 'معاملة يدوية', 'en': 'Manual Transaction'},
      'add_tx_success': {
        'ar': 'تم تسجيل المعاملة وتعديل الميزانيات فوراً!',
        'en': 'Transaction recorded and budgets adjusted instantly!'
      },
      'toast_tx_note': {'ar': 'دفع فاتورة الإنترنت WE (تأكيد تلقائي)', 'en': 'WE Internet bill payment (auto-confirm)'},
      'no_budgets': {'ar': 'لا توجد ميزانيات مضافة لهذه المساحة.', 'en': 'No budgets configured for this space.'},
      'target_space': {'ar': 'المساحة المستهدفة', 'en': 'Target Space'},

      // Accounts & Assets Screen (WalletsScreen)
      'wallets_title': {'ar': 'الحسابات والأصول', 'en': 'Accounts & Assets'},
      'wallets_subtitle': {'ar': 'تتبع أصولك المالية والكمية بشكل فوري ولحظي', 'en': 'Track your financial and quantitative assets in real-time'},

      // Transactions Screen
      'transactions_title': {'ar': 'دفتر المعاملات اليومية', 'en': 'Daily Transactions Ledger'},
      'transactions_subtitle': {'ar': 'اسحب أي معاملة لليسار لحذفها فوراً وإعادة الأموال للمحفظة والميزانية', 'en': 'Swipe any transaction left to delete it instantly and restore funds to wallet and budget'},
      'no_transactions': {'ar': 'لا توجد معاملات مسجلة بعد.', 'en': 'No transactions recorded yet.'},
      'tx_deleted_success': {'ar': 'تم حذف المعاملة وتعديل الحسابات تلقائياً!', 'en': 'Transaction deleted and accounts adjusted automatically!'},

      // Periodic Screen
      'periodic_title': {'ar': 'الجدولة والاشتراكات الدورية', 'en': 'Schedules & Subscriptions'},
      'periodic_subtitle': {'ar': 'إدارة اشتراكاتك الدورية وأقساطك المستمرة بنظام جدولة ذكي', 'en': 'Manage your recurring subscriptions and ongoing installments with an intelligent scheduling system'},
      'internet_bill': {'ar': 'فاتورة الإنترنت المنزلي WE', 'en': 'WE Home Internet Bill'},
      'internet_bill_cron': {'ar': 'تتكرر يوم 1 من كل شهر ميلادي', 'en': 'Repeats on day 1 of every calendar month'},
      'netflix_sub': {'ar': 'اشتراك منصة Netflix Premium', 'en': 'Netflix Premium Subscription'},
      'netflix_sub_cron': {'ar': 'تتكرر يوم 18 من كل شهر', 'en': 'Repeats on day 18 of every month'},
      'laptop_installment': {'ar': 'قسط تمويل شراء اللابتوب', 'en': 'Laptop Purchase Installment'},
      'laptop_installment_cron': {'ar': 'قسط ربع سنوي - يتكرر كل 3 أشهر', 'en': 'Quarterly installment - repeats every 3 months'},
      'auto_commit_status': {'ar': 'دفع تلقائي (Auto-Commit)', 'en': 'Automatic payment (Auto-Commit)'},
      'manual_commit_status': {'ar': 'دفع يدوي يتطلب تأكيدك', 'en': 'Manual payment requires your confirmation'},

      // Category Tag Localization
      'tag_food': {'ar': 'طعام ومطاعم', 'en': 'Food & Dining'},
      'tag_bills': {'ar': 'فواتير واشتراكات', 'en': 'Bills & Subscriptions'},
      'tag_investment': {'ar': 'استثمار ومدخرات', 'en': 'Investment & Savings'},
      'tag_general': {'ar': 'عام', 'en': 'General'},

      // Wallet Localization
      'wallet_cash': {'ar': 'كاش محفظة الجيب', 'en': 'Pocket Cash'},
      'wallet_bank': {'ar': 'الحساب الجاري CIB', 'en': 'CIB Current Account'},
      'wallet_gold': {'ar': 'مخزون سبائك الذهب', 'en': 'Gold Stash'},
      'wallet_crypto': {'ar': 'محفظة Binance (BTC)', 'en': 'Binance BTC Wallet'},
      'wallet_type_cash': {'ar': 'كاش', 'en': 'Cash'},
      'wallet_type_bank': {'ar': 'حساب بنكي', 'en': 'Bank Account'},
      'wallet_type_custom': {'ar': 'أصل مخصص', 'en': 'Custom Asset'},
      'wallet_type_investment': {'ar': 'استثمار', 'en': 'Investment'},
    };
    return localized[key]?[lang] ?? key;
  }
}

String getLocalizedTagName(String name, String language) {
  if (name == 'طعام ومطاعم') return L10n.translate('tag_food', language);
  if (name == 'فواتير واشتراكات') return L10n.translate('tag_bills', language);
  if (name == 'استثمار ومدخرات') return L10n.translate('tag_investment', language);
  if (name == 'عام') return L10n.translate('tag_general', language);
  return name;
}

String getLocalizedWalletName(String name, String language) {
  if (name == 'كاش محفظة الجيب') return L10n.translate('wallet_cash', language);
  if (name == 'الحساب الجاري CIB') return L10n.translate('wallet_bank', language);
  if (name == 'مخزون سبائك الذهب') return L10n.translate('wallet_gold', language);
  if (name == 'محفظة Binance (BTC)') return L10n.translate('wallet_crypto', language);
  return name;
}

String getLocalizedWalletTypeName(String typeName, String language) {
  if (typeName == 'CASH') return L10n.translate('wallet_type_cash', language);
  if (typeName == 'BANK') return L10n.translate('wallet_type_bank', language);
  if (typeName == 'CUSTOM_ASSET') return L10n.translate('wallet_type_custom', language);
  if (typeName == 'INVESTMENT') return L10n.translate('wallet_type_investment', language);
  return typeName;
}

String getLocalizedSpaceName(String id, String name, String language) {
  if (id == 'sp_1' || name == 'شخصي' || name == 'Personal') return L10n.translate('personal', language);
  if (id == 'sp_2' || name == 'عائلي' || name == 'Family') return L10n.translate('family', language);
  return name;
}
