import '../providers/language_provider.dart';
import 'package:shared_core/shared_core.dart';

class ParentStrings {
  static String appName(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نبرة';
      case AppLanguage.algerian:
        return 'نبرة';
      default:
        return 'Nabra';
    }
  }

  // ── Dashboard & Monitoring ──────────────────────────────────────────────
  static String add(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إضافة';
      default:
        return 'Add';
    }
  }

  static String errorPrefix(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حدث خطأ: ';
      default:
        return 'Error: ';
    }
  }

  static String dashboardTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نظرة عامة على العائلة';
      default:
        return 'Family Overview';
    }
  }

  static String liveConnection(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اتصال مباشر';
      default:
        return 'Live Connection';
    }
  }

  static String monitoringChild(AppLanguage lang, String name) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مراقبة يوم $name بلطف.';
      default:
        return 'Monitoring $name\'s day gently.';
    }
  }

  static String primaryFocus(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التركيز الأساسي';
      default:
        return 'PRIMARY FOCUS';
    }
  }

  static String requestedTimes(AppLanguage lang, int count) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم الطلب $count مرات';
      default:
        return 'Requested $count times';
    }
  }

  static String patternAnalysis(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليل الأنماط السلوكية';
      default:
        return 'Pattern Analysis';
    }
  }

  static String analyzePatterns(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليل الأنماط السلوكية الأخيرة';
      default:
        return 'Analyze recent behavioral patterns';
    }
  }

  static String needsToday(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الاحتياجات اليوم';
      default:
        return 'Needs Today';
    }
  }

  static String needsBreakdown(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تفصيل الاحتياجات';
      default:
        return 'Needs Breakdown';
    }
  }

  static String lastRequested(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'آخر طلب في:';
      default:
        return 'Last requested at:';
    }
  }

  static String feelingsBreakdown(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تفصيل المشاعر';
      default:
        return 'Feelings Breakdown';
    }
  }

  static String lastShared(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'آخر مشاركة في:';
      default:
        return 'Last shared at:';
    }
  }

  static String cleared(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم مسح السجل';
      default:
        return 'Activity cleared';
    }
  }

  static String statusShared(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تمت مشاركة الحالة';
      default:
        return 'Status Shared';
    }
  }

  static String recentFeelings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'المشاعر الأخيرة';
      default:
        return 'Recent Feelings';
    }
  }

  static String needs(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الاحتياجات';
      default:
        return 'Needs';
    }
  }

  static String feelings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'المشاعر';
      default:
        return 'Feelings';
    }
  }

  static String allTime(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'كل الوقت';
      default:
        return 'All Time';
    }
  }

  static String solutions(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الحلول';
      default:
        return 'Solutions';
    }
  }

  static String remoteSupport(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الدعم عن بعد';
      default:
        return 'Remote Support';
    }
  }

  static String linkedDevices(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الأجهزة المرتبطة';
      default:
        return 'Linked Devices';
    }
  }

  static String monitoringTools(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أدوات المراقبة';
      default:
        return 'Monitoring Tools';
    }
  }

  static String reports(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التقارير';
      default:
        return 'Reports';
    }
  }

  static String settings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الإعدادات';
      default:
        return 'Settings';
    }
  }

  static String realTimeActivity(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'النشاط في الوقت الفعلي';
      default:
        return 'Real-time Activity';
    }
  }

  static String newActionTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إجراء جديد';
      default:
        return 'New Action';
    }
  }

  static String dailyOverview(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نظرة يومية';
      default:
        return 'Daily Overview';
    }
  }

  static String syncing(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'جاري المزامنة...';
      default:
        return 'Syncing...';
    }
  }

  // ── Pairing ──────────────────────────────────────────────────────────────
  static String pairTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ربط الجهاز';
      default:
        return 'Pair Device';
    }
  }

  static String pairSubtitle(AppLanguage lang) => switch (lang) {
    AppLanguage.english =>
      'Share this 6-digit code with your child\'s device to link it to your account.',
    AppLanguage.arabic =>
      'شارك هذا الرمز المكون من 6 أرقام مع جهاز طفلك لربطه بحسابك.',
    AppLanguage.algerian =>
      'شارك هذا الكود المكون من 6 أرقام مع جهاز ولدك باش تربطه بحسابك.',
  };

  static String pairingInstruction(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'يمكنك العثور على هذا الرمز في تطبيق الطفل تحت "إعدادات الاقتران".';
      default:
        return 'Find this code in the Child App under "Pairing Settings".';
    }
  }

  static String pairDevice(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ربط الآن';
      default:
        return 'Pair Now';
    }
  }

  static String noDeviceConnected(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'لا يوجد جهاز متصل';
      default:
        return 'No device connected';
    }
  }

  static String readyToConnect(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'جاهز للاتصال';
      default:
        return 'Ready to connect';
    }
  }

  static String renameDevice(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعادة تسمية الجهاز';
      default:
        return 'Rename Device';
    }
  }

  // ── Account & Settings ─────────────────────────────────────────────────────
  static String account(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الحساب';
      default:
        return 'Account';
    }
  }

  static String notificationPreferences(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تفضيلات الإشعارات';
      default:
        return 'Notification Preferences';
    }
  }

  static String legalSecurity(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'القانون والأمان';
      default:
        return 'Legal & Security';
    }
  }

  static String securitySettings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعدادات الأمان';
      default:
        return 'Security Settings';
    }
  }

  static String privacyPolicy(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'سياسة الخصوصية';
      default:
        return 'Privacy Policy';
    }
  }

  static String support(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الدعم والمساعدة';
      default:
        return 'Support';
    }
  }

  static String helpCenter(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مركز المساعدة';
      default:
        return 'Help Center';
    }
  }

  static String aboutLumina(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حول نبرة';
      default:
        return 'About Nabra';
    }
  }

  static String logOut(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تسجيل الخروج';
      default:
        return 'Log Out';
    }
  }

  static String deleteAccount(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حذف الحساب';
      default:
        return 'Delete Account';
    }
  }

  static String deleteAccountTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'هل أنت متأكد من حذف الحساب؟';
      default:
        return 'Are you sure you want to delete your account?';
    }
  }

  static String deleteAccountContent(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'سيؤدي هذا إلى حذف جميع بياناتك نهائياً.';
      default:
        return 'This will permanently delete all your data and cannot be undone.';
    }
  }

  static String chooseLanguage(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اختر اللغة';
      default:
        return 'Choose Language';
    }
  }

  static String appLanguage(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'لغة التطبيق';
      default:
        return 'App Language';
    }
  }

  static String comingSoonMessage(AppLanguage lang, String feature) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ميزة $feature قادمة قريباً.';
      default:
        return '$feature is coming soon.';
    }
  }

  static String sensoryAccessibility(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'سهولة الاستخدام الحسية';
      default:
        return 'Sensory Accessibility';
    }
  }

  static String reducedMotion(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تقليل الحركة';
      default:
        return 'Reduced Motion';
    }
  }

  static String highContrast(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تباين عالي';
      default:
        return 'High Contrast';
    }
  }

  // ── Tile Management ────────────────────────────────────────────────────────
  static String customizeBoard(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تخصيص اللوحة';
      default:
        return 'Customize Board';
    }
  }

  static String addTile(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إضافة لوحة';
      default:
        return 'Add Tile';
    }
  }

  static String editTile(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تعديل اللوحة';
      default:
        return 'Edit Tile';
    }
  }

  static String deleteTile(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حذف اللوحة';
      default:
        return 'Delete Tile';
    }
  }

  static String tileLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التسمية';
      default:
        return 'Label';
    }
  }

  static String labelHint(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أدخل التسمية هنا...';
      default:
        return 'Enter label here...';
    }
  }

  static String pickImage(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اختر صورة';
      default:
        return 'Pick Image';
    }
  }

  static String save(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حفظ';
      default:
        return 'Save';
    }
  }

  static String delete(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حذف';
      default:
        return 'Delete';
    }
  }

  static String cancel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إلغاء';
      default:
        return 'Cancel';
    }
  }

  static String deleteConfirm(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'هل أنت متأكد؟';
      default:
        return 'Are you sure you want to delete this?';
    }
  }

  static String catNeeds(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Needs',
    AppLanguage.arabic => 'الاحتياجات',
    AppLanguage.algerian => 'الاحتياجات',
  };

  static String catFeelings(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Feelings',
    AppLanguage.arabic => 'المشاعر',
    AppLanguage.algerian => 'المشاعر',
  };

  static String catSolutions(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Solutions',
    AppLanguage.arabic => 'الحلول',
    AppLanguage.algerian => 'الحلول',
  };

  static String catSupport(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Support',
    AppLanguage.arabic => 'الدعم',
    AppLanguage.algerian => 'الدعم',
  };

  // ── Reports & PDF ──────────────────────────────────────────────────────────
  static String reportHeader(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تقرير نبرة';
      default:
        return 'Nabra Report';
    }
  }

  static String reportFor(AppLanguage lang, String name) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تقرير سلوكي لـ $name';
      default:
        return 'Behavioral Report for $name';
    }
  }

  static String insightsAndPatterns(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الرؤى والأنماط';
      default:
        return 'Insights & Patterns';
    }
  }

  static String activityLog(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'سجل الأنشطة';
      default:
        return 'Activity Log';
    }
  }

  static String timeHeader(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الوقت';
      default:
        return 'Time';
    }
  }

  static String typeHeader(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'النوع';
      default:
        return 'Type';
    }
  }

  static String valueHeader(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'القيمة';
      default:
        return 'Value';
    }
  }

  static String generatedBy(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم إنشاؤه بواسطة نبرة';
      default:
        return 'Generated by Nabra App';
    }
  }

  static String exportReport(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تصدير التقرير';
      default:
        return 'Export Report';
    }
  }

  static String behaviorAnalysis(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليل السلوك';
      default:
        return 'Behavior Analysis';
    }
  }

  static String behavioralSummary(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ملخص السلوك';
      default:
        return 'Behavioral Summary';
    }
  }

  static String activityPatterns(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أنماط النشاط';
      default:
        return 'Activity Patterns';
    }
  }

  static String clinicalObservations(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الملاحظات السريرية';
      default:
        return 'Clinical Observations';
    }
  }

  static String clinicalOutlook(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'النظرة السريرية';
      default:
        return 'Clinical Outlook';
    }
  }

  static String engagement(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التفاعل';
      default:
        return 'Engagement';
    }
  }

  static String coreTrend(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الاتجاه الأساسي';
      default:
        return 'Core Trend';
    }
  }

  static String interactionMix(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مزيج التفاعلات';
      default:
        return 'Interaction Mix';
    }
  }

  static String learnedSchedule(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الجدول الزمني المكتشف';
      default:
        return 'Learned Schedule';
    }
  }

  static String detailedAnalysis(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليل مفصل';
      default:
        return 'Detailed Analysis';
    }
  }

  static String patternInsight(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليل الأنماط';
      default:
        return 'Pattern Insight';
    }
  }

  static String recommendedIntervention(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التدخل الموصى به';
      default:
        return 'Recommended Intervention';
    }
  }

  // ── Status & History ───────────────────────────────────────────────────────
  static String patternEngineActive(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'محرك الأنماط نشط';
      default:
        return 'Pattern Engine Active';
    }
  }

  static String online(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'متصل الآن';
      default:
        return 'Online';
    }
  }

  static String offline(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'غير متصل';
      default:
        return 'Offline';
    }
  }

  static String statusOnline(AppLanguage lang) {
    return online(lang);
  }

  static String statusOffline(AppLanguage lang) {
    return offline(lang);
  }

  static String historyTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'السجل';
      default:
        return 'Activity History';
    }
  }

  static String timelineTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الخط الزمني للنشاط';
      default:
        return 'Activity Timeline';
    }
  }

  static String noHistoryYet(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'لا يوجد سجل نشاط بعد';
      default:
        return 'No activity history yet';
    }
  }

  static String interactionsAppearHere(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ستظهر التفاعلات هنا.';
      default:
        return 'Interactions will appear here.';
    }
  }

  static String clearHistoryTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مسح السجل؟';
      default:
        return 'Clear History?';
    }
  }

  static String clearHistoryContent(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'هل تريد مسح كل السجل؟';
      default:
        return 'Do you want to clear all activity history?';
    }
  }

  static String clear(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مسح';
      default:
        return 'Clear';
    }
  }

  static String noData(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'لا توجد بيانات حالياً';
      default:
        return 'No data available yet';
    }
  }

  static String lastUpdatedJustNow(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم التحديث الآن';
      default:
        return 'Last updated just now';
    }
  }

  static String refreshingDashboard(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحديث اللوحة...';
      default:
        return 'Refreshing dashboard...';
    }
  }

  // ── Alerts & Notifications ─────────────────────────────────────────────────
  static String newNeedAlert(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'احتياج جديد';
      default:
        return 'New Need Detected';
    }
  }

  static String howTheyFeelAlert(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'بماذا يشعرون';
      default:
        return 'How they are feeling';
    }
  }

  static String solutionUsedAlert(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم استخدام حل';
      default:
        return 'Solution used';
    }
  }

  static String supportSentAlert(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم إرسال الدعم';
      default:
        return 'Support sent';
    }
  }

  static String sent(AppLanguage lang, [String? detail]) {
    final base = switch (lang) {
      AppLanguage.arabic => 'تم الإرسال',
      _ => 'Sent',
    };
    return detail != null ? '$base: $detail' : base;
  }

  static String failedToSend(AppLanguage lang, [String? error]) {
    final base = switch (lang) {
      AppLanguage.arabic => 'فشل في الإرسال',
      _ => 'Failed to send',
    };
    return error != null ? '$base: $error' : base;
  }

  static String goodJob(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'عمل رائع!';
      default:
        return 'Good Job!';
    }
  }

  // ── Errors & Loading ───────────────────────────────────────────────────────
  static String loading(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'جاري التحميل...';
      default:
        return 'Loading...';
    }
  }

  static String wait(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'انتظر قليلاً';
      default:
        return 'Wait a moment';
    }
  }

  static String errorOccurred(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حدث خطأ';
      default:
        return 'Error Occurred';
    }
  }

  // ── Analytics & Insights (Dynamic Keys) ────────────────────────────────────
  static String translateAnalysisKey(
    AppLanguage lang,
    String key, [
    dynamic param,
  ]) {
    switch (lang) {
      case AppLanguage.arabic:
        if (key == 'insight_peak') return 'ذروة النشاط في الساعة $param:00.';
        if (key == 'insight_sensory')
          return 'تم اكتشاف محفزات حسية ($param مرات).';
        if (key == 'insight_biological')
          return 'تركيز عالي على الاحتياجات البيولوجية.';
        if (key == 'insight_high_intensity')
          return 'تم اكتشاف نشاط عالي الكثافة الآن.';
        if (key == 'reason_occurs_every') return 'تتكرر كل $param دقيقة.';
        if (key == 'reason_frequent_around')
          return 'تحدث عادةً في الساعة $param:00.';
        if (key == 'reason_often_follows') return 'تتبع عادةً إجراء $param.';
        if (key == 'suggestion_sensory') return 'فكر في تقليل المثيرات الحسية.';
        if (key == 'suggestion_biological')
          return 'تأكد من تلبية الاحتياجات الأساسية.';
        if (key == 'suggestion_calm_down')
          return 'استخدم أحد حلول التهدئة المتاحة.';
        return 'تحليل سلوكي متاح.';
      default:
        if (key == 'insight_peak')
          return 'Peak activity observed at $param:00.';
        if (key == 'insight_sensory')
          return 'Sensory triggers detected ($param times).';
        if (key == 'insight_biological')
          return 'High focus on biological needs.';
        if (key == 'insight_high_intensity')
          return 'High intensity activity detected.';
        if (key == 'awaiting_data')
          return 'Waiting for more communication history.';
        if (key == 'reason_occurs_every')
          return 'Repeats every $param minutes.';
        if (key == 'reason_frequent_around')
          return 'Frequent around $param:00.';
        if (key == 'reason_often_follows') return 'Often follows $param.';
        if (key == 'suggestion_sensory')
          return 'Consider reducing environmental stimuli.';
        if (key == 'suggestion_biological')
          return 'Ensure basic biological needs are met.';
        if (key == 'suggestion_calm_down')
          return 'Consider using a calming strategy.';
        return 'Behavioral insight available.';
    }
  }

  static String translateCategory(AppLanguage lang, ActionCategory category) {
    switch (category) {
      case ActionCategory.need:
        return needs(lang);
      case ActionCategory.feeling:
        return feelings(lang);
      case ActionCategory.solution:
        return solutions(lang);
      case ActionCategory.support:
        return remoteSupport(lang);
    }
  }

  static String translateTrend(AppLanguage lang, AnalysisTrend trend) {
    switch (lang) {
      case AppLanguage.arabic:
        if (trend == AnalysisTrend.stable) return 'مستقر';
        if (trend == AnalysisTrend.improving) return 'يتحسن';
        if (trend == AnalysisTrend.sensory) return 'حساسية عالية';
        return trend.name;
      default:
        return trend.name;
    }
  }

  static String translateTileLabel(AppLanguage lang, String label) {
    switch (label) {
      case 'water':
        return lang == AppLanguage.english
            ? 'Water'
            : (lang == AppLanguage.arabic ? 'ماء' : 'ماء');
      case 'food':
        return lang == AppLanguage.english ? 'Food' : 'طعام';
      case 'toilet':
        return lang == AppLanguage.english ? 'Toilet' : 'حمام';
      case 'play':
        return lang == AppLanguage.english ? 'Play' : 'لعب';
      case 'happy':
        return lang == AppLanguage.english ? 'Happy' : 'سعيد';
      case 'sad':
        return lang == AppLanguage.english ? 'Sad' : 'حزين';
      case 'angry':
        return lang == AppLanguage.english ? 'Angry' : 'غاضب';
      case 'sleepy':
        return lang == AppLanguage.english ? 'Sleepy' : 'نعسان';
      default:
        return label;
    }
  }

  static String viewAll(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'عرض الكل';
      default:
        return 'View All';
    }
  }

  static String times(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مرات';
      default:
        return 'times';
    }
  }

  static String childRequested(AppLanguage lang, String child, String item) {
    switch (lang) {
      default:
        return '$child requested $item';
    }
  }

  static String childSharedFeel(AppLanguage lang, String child, String feel) {
    switch (lang) {
      default:
        return '$child feels $feel';
    }
  }

  static String childSelectedSolution(
    AppLanguage lang,
    String child,
    String solution,
  ) {
    switch (lang) {
      default:
        return '$child chose solution: $solution';
    }
  }

  static String parentIntervention(AppLanguage lang, String type) {
    switch (lang) {
      default:
        return 'Parent Intervention: $type';
    }
  }

  static String status(AppLanguage lang) {
    switch (lang) {
      default:
        return 'Status';
    }
  }

  static String likelyAround(AppLanguage lang, String time) {
    switch (lang) {
      default:
        return 'Likely around $time';
    }
  }

  static String patternCertainty(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'دقة النمط';
      default:
        return 'Pattern Certainty';
    }
  }

  static String confidence(AppLanguage lang, int percent) {
    return '${patternCertainty(lang)} $percent%';
  }

  static String frequentNeeds(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الاحتياجات المتكررة';
      default:
        return 'Frequent Needs';
    }
  }

  static String wasRequested(AppLanguage lang, String item) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم طلب $item';
      default:
        return '$item was requested';
    }
  }

  static String insightsTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الرؤى';
      default:
        return 'Behavioral Insights';
    }
  }

  static String catNeedLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'احتياج';
      default:
        return 'Need';
    }
  }

  static String catFeelingLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'شعور';
      default:
        return 'Feeling';
    }
  }

  static String catSolutionLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حل';
      default:
        return 'Solution';
    }
  }

  static String catSupportLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'دعم';
      default:
        return 'Support';
    }
  }

  static String analysisActive(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'التحليل نشط';
      default:
        return 'Analysis Active';
    }
  }

  static String awaitingData(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'في انتظار البيانات';
      default:
        return 'Awaiting Data';
    }
  }

  static String quietTime(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'وقت الهدوء';
      default:
        return 'Quiet Time';
    }
  }

  static String learningBehavior(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نحن نتعلم أنماط سلوك طفلك لتقديم رؤى أفضل...';
      default:
        return 'We are learning your child\'s behavior patterns to provide insights...';
    }
  }

  static String observation(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ملاحظة';
      default:
        return 'Observation';
    }
  }

  static String suggestion(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اقتراح';
      default:
        return 'Suggestion';
    }
  }

  static String aiInsights(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحليلات الذكاء الاصطناعي';
      default:
        return 'AI Insights';
    }
  }

  static String coming(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أنا قادم';
      default:
        return 'I\'m Coming';
    }
  }

  static String allCommunications(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'كل الاتصالات';
      default:
        return 'All Communications';
    }
  }

  static String cachedAnalytics(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'عرض التحليلات المحفوظة أثناء إعادة اتصال البيانات المباشرة.';
      default:
        return 'Showing saved analytics while live data reconnects.';
    }
  }

  static String howCalculationsWork(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'كيفية عمل الحسابات';
      default:
        return 'How Calculations Work';
    }
  }

  static String analyticsExplanation(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'يقوم نبرة بحساب كل طلب تم حفظه، وتجميع الاحتياجات والمشاعر حسب النوع، وتسجيل آخر مرة حدث فيها كل منها، والعثور على ساعات الذروة، واكتشاف الفترات المتكررة، والتنبؤ بالأيام الثلاثة القادمة عندما يظهر نفس النمط بشكل متكرر. تنبيهات التنبؤ تقوم فقط بجدولة الإشعارات لهذه الأنماط المتعلمة.';
      default:
        return 'Nabra counts every saved request, groups needs and feelings by type, records the last time each one happened, finds peak hours, detects repeated intervals, and forecasts the next 3 days when the same pattern appears often enough. Prediction alerts only schedule notifications for these learned patterns.';
    }
  }

  static String predictionAlerts(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تنبيهات التنبؤ';
      default:
        return 'Prediction Alerts';
    }
  }

  static String predictionAlertsDescription(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعلامك قبل احتمالية حدوث الاحتياجات المتعلمة خلال الأيام الثلاثة القادمة.';
      default:
        return 'Notify you before learned needs are likely to happen during the next 3 days.';
    }
  }

  static String predictionLine(
    AppLanguage lang,
    String childName,
    String label,
    String time,
  ) {
    switch (lang) {
      case AppLanguage.arabic:
        return '$childName قد يطلب $label في حوالي $time';
      default:
        return '$childName may ask for $label around $time';
    }
  }

  static String predictionNotificationTitle(
    AppLanguage lang,
    String childName,
  ) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تنبؤ نبرة لـ $childName';
      default:
        return 'Nabra prediction for $childName';
    }
  }

  static String predictionNotificationBody(
    AppLanguage lang,
    String childName,
    String label,
    String time,
    String reason,
  ) {
    switch (lang) {
      case AppLanguage.arabic:
        return '$childName قد يطلب $label في حوالي $time بسبب $reason';
      default:
        return '$childName may ask for $label around $time because $reason';
    }
  }

  static String predictionAlertsEnabled(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم تفعيل تنبيهات التنبؤ';
      default:
        return 'Prediction alerts enabled';
    }
  }

  static String predictionAlertsDisabled(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم تعطيل تنبيهات التنبؤ';
      default:
        return 'Prediction alerts disabled';
    }
  }

  static String customRange(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نطاق مخصص';
      default:
        return 'Custom Range';
    }
  }

  static String selectDateRange(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اختر النطاق الزمني';
      default:
        return 'Select date range';
    }
  }

  static String selectStartTime(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اختر وقت البدء';
      default:
        return 'Select start time';
    }
  }

  static String selectEndTime(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اختر وقت الانتهاء';
      default:
        return 'Select end time';
    }
  }

  static String apply(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تطبيق';
      default:
        return 'Apply';
    }
  }

  static String invalidRange(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'يجب أن يكون وقت الانتهاء بعد وقت البدء.';
      default:
        return 'End time must be after start time.';
    }
  }

  static String reportRange(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'النطاق';
      default:
        return 'Range';
    }
  }

  static String analyticsSummary(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ملخص';
      default:
        return 'Summary';
    }
  }

  static String totalInteractions(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إجمالي التفاعلات';
      default:
        return 'Total Interactions';
    }
  }

  static String intensityHeader(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الشدة';
      default:
        return 'Intensity';
    }
  }

  static String exportOptionsTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'خيارات التصدير';
      default:
        return 'Export options';
    }
  }

  static String sharePdf(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مشاركة PDF';
      default:
        return 'Share PDF';
    }
  }

  static String sharePdfDescription(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إرسال إلى تطبيق آخر، أو الحفظ في الملفات/Drive.';
      default:
        return 'Send to another app, or save to Files/Drive.';
    }
  }

  static String savePdf(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حفظ PDF';
      default:
        return 'Save PDF';
    }
  }

  static String savePdfDescription(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حفظ تقرير التحليلات الكامل كملف PDF.';
      default:
        return 'Save the full analytics report as a PDF file.';
    }
  }

  static String savePdfDialogTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حفظ تحليلات PDF';
      default:
        return 'Save analytics PDF';
    }
  }

  static String pdfSaved(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم حفظ PDF';
      default:
        return 'PDF saved';
    }
  }

  static String pdfSaveFailed(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تعذر حفظ PDF';
      default:
        return 'Could not save PDF';
    }
  }
  static String manageSolutions(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إدارة الحلول';
      default:
        return 'Manage Solutions';
    }
  }

  static String solutionsFor(AppLanguage lang, String feelingName) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'حلول لـ $feelingName';
      default:
        return 'Solutions for $feelingName';
    }
  }

  // ── Support Content ────────────────────────────────────────────────────────
  static String privacyPolicyTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Privacy Policy',
    AppLanguage.arabic => 'سياسة الخصوصية',
    AppLanguage.algerian => 'سياسة الخصوصية',
  };

  static String privacyPolicyContent(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Your privacy is our utmost priority. Nabra is designed with sensory safety and data sovereignty in mind. All communication events between parent and child apps are end-to-end encrypted. We do not sell your behavioral data to third parties. Our analysis engine runs locally on processed metadata to provide insights while keeping your personal life private.',
    AppLanguage.arabic => 'خصوصيتك هي أولويتنا القصوى. تم تصميم نبرة مع مراعاة السلامة الحسية وسيادة البيانات. جميع اتصالات التواصل بين تطبيقات الوالدين والطفل مشفرة من الطرفين. نحن لا نبيع بياناتك السلوكية لأطراف ثالثة. يعمل محرك التحليل الخاص بنا محلياً على البيانات الوصفية المعالجة لتقديم الرؤى مع الحفاظ على خصوصية حياتك الشخصية.',
    AppLanguage.algerian => 'خصوصيتك هي أولويتنا القصوى. تم تصميم نبرة مع مراعاة السلامة الحسية وسيادة البيانات. جميع اتصالات التواصل بين تطبيقات الوالدين والطفل مشفرة من الطرفين. نحن لا نبيع بياناتك السلوكية لأطراف ثالثة.',
  };

  static String helpCenterTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Help Center',
    AppLanguage.arabic => 'مركز المساعدة',
    AppLanguage.algerian => 'مركز المساعدة',
  };

  static String helpCenterContent(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Need assistance? Our help center is here to guide you through pairing devices, customizing communication tiles, and interpreting AI insights. If you encounter any technical issues, please reach out to support@nabra.app. We are committed to making your journey as smooth as possible.',
    AppLanguage.arabic => 'هل تحتاج إلى مساعدة؟ مركز المساعدة الخاص بنا هنا لإرشادك خلال ربط الأجهزة، وتخصيص لوحات التواصل، وتفسير رؤى الذكاء الاصطناعي. إذا واجهت أي مشاكل تقنية، يرجى التواصل مع support@nabra.app. نحن ملتزمون بجعل رحلتك سلسة قدر الإمكان.',
    AppLanguage.algerian => 'هل تحتاج إلى مساعدة؟ تواصل معنا على support@nabra.app. نحن ملتزمون بجعل رحلتك سلسة قدر الإمكان.',
  };

  static String aboutLuminaTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'About Nabra',
    AppLanguage.arabic => 'حول نبرة',
    AppLanguage.algerian => 'على نبرة',
  };

  static String aboutLuminaContent(AppLanguage lang) => switch (lang) {
    AppLanguage.english => 'Nabra was born from a vision to bridge the communication gap for children with autism. By providing a distraction-free, sensory-safe environment, we empower children to express their needs and feelings while giving parents deep, actionable insights into behavioral patterns. We believe in the power of every voice, no matter how it is expressed.',
    AppLanguage.arabic => 'ولدت نبرة من رؤية لسد فجوة التواصل للأطفال المصابين بالتوحد. من خلال توفير بيئة خالية من المشتتات وآمنة حسياً، نمكن الأطفال من التعبير عن احتياجاتهم ومشاعرهم مع تزويد الوالدين برؤى عميقة وقابلة للتنفيذ حول الأنماط السلوكية. نحن نؤمن بقوة كل صوت، بغض النظر عن كيفية التعبير عنه.',
    AppLanguage.algerian => 'ولدت نبرة من رؤية باش تسد الفجوة في التواصل للأطفال اللي عندهم التوحد. نؤمن بقوة كل صوت.',
  };
}
