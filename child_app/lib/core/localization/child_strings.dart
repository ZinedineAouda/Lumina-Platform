import '../providers/language_provider.dart';

class ChildStrings {
  static String appTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'نبرة';
      case AppLanguage.algerian:
        return 'نبرة';
      default:
        return 'Nabra';
    }
  }

  static String needs(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'احتياجاتي';
      case AppLanguage.algerian:
        return 'واش نحتاج';
      default:
        return 'Needs';
    }
  }

  static String feelings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مشاعري';
      case AppLanguage.algerian:
        return 'واش راني نحس';
      default:
        return 'Feelings';
    }
  }

  static String sensorySettings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الإعدادات الحسية';
      case AppLanguage.algerian:
        return 'إعدادات حسية';
      default:
        return 'Sensory Settings';
    }
  }

  static String language(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'اللغة';
      case AppLanguage.algerian:
        return 'اللغة';
      default:
        return 'Language';
    }
  }

  static String highContrast(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'وضع التباين العالي';
      case AppLanguage.algerian:
        return 'ألوان واضحة';
      default:
        return 'High Contrast Mode';
    }
  }

  static String highContrastDesc(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ألوان أوضح وحدود مميزة';
      case AppLanguage.algerian:
        return 'ألوان باينة كتر و حدود واضحة';
      default:
        return 'Sharper colors and distinct borders';
    }
  }

  static String reducedMotion(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تقليل الحركة';
      case AppLanguage.algerian:
        return 'نقص الحركة';
      default:
        return 'Reduced Motion';
    }
  }

  static String reducedMotionDesc(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'رسوم متحركة بسيطة للراحة الحسية';
      case AppLanguage.algerian:
        return 'تحركات بسيطة باش تريح';
      default:
        return 'Minimal animations for sensory comfort';
    }
  }

  static String done(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم';
      case AppLanguage.algerian:
        return 'خلاص';
      default:
        return 'Done';
    }
  }

  static String settings(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعدادات';
      case AppLanguage.algerian:
        return 'إعدادات';
      default:
        return 'Settings';
    }
  }

  static String solutionsFor(AppLanguage lang, String feeling) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ماذا أفعل عندما أكون $feeling';
      case AppLanguage.algerian:
        return 'واش ندير كي نكون $feeling';
      default:
        return 'What to do when $feeling';
    }
  }

  static String pickAFilling(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'بماذا تشعر؟';
      case AppLanguage.algerian:
        return 'واش راك تحس؟';
      default:
        return 'How are you feeling?';
    }
  }

  static String pickANeed(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ماذا تحتاج؟';
      case AppLanguage.algerian:
        return 'واش راك محتاج؟';
      default:
        return 'What do you need?';
    }
  }

  static String loading(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'جاري التحميل...';
      case AppLanguage.algerian:
        return 'رانا نشارجيو...';
      default:
        return 'Loading...';
    }
  }

  static String canDo(AppLanguage lang, String feeling) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أشعر بـ $feeling، يمكنني...';
      case AppLanguage.algerian:
        return 'راني $feeling، نقدر...';
      default:
        return 'I am $feeling, I can...';
    }
  }

  static String welcome(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'مرحباً بكم في\nنبرة';
      case AppLanguage.algerian:
        return 'مرحبا بيكم في\nنبرة';
      default:
        return 'Welcome to\nNabra';
    }
  }

  static String pairingInstruction(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'يرجى طلب رمز الاقتران المكون من 6 أرقام من والدك للبدء في استخدام التطبيق.';
      case AppLanguage.algerian:
        return 'سقسي والديك على الكود تاع 6 نيميروات باش تبدا.';
      default:
        return 'Please ask your parent for the 6-digit pairing code to start using the app.';
    }
  }

  static String connected(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم الاتصال!';
      case AppLanguage.algerian:
        return 'رانا كونيكتي!';
      default:
        return 'Connected!';
    }
  }

  static String successMessage(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تم ربط جهازك اللوحي بنجاح بلوحة تحكم والديك.';
      case AppLanguage.algerian:
        return 'الطابليت تاعك راهي مربوطة مع والديك.';
      default:
        return 'Your tablet has been successfully linked to your parent\'s dashboard.';
    }
  }

  static String startPlaying(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'ابدأ اللعب';
      case AppLanguage.algerian:
        return 'ابدا تلعب';
      default:
        return 'Start Playing';
    }
  }

  static String invalidCode(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الرمز غير صحيح';
      case AppLanguage.algerian:
        return 'الكود ماشي صحيح';
      default:
        return 'Invalid code';
    }
  }

  static String cancel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إلغاء';
      case AppLanguage.algerian:
        return 'أنيلّي';
      default:
        return 'Cancel';
    }
  }

  static String goHome(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الرئيسية';
      case AppLanguage.algerian:
        return 'الرئيسية';
      default:
        return 'Go Home';
    }
  }

  static String messageFromParent(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'رسالة من الوالدين';
      case AppLanguage.algerian:
        return 'ميساج من عند والديك';
      default:
        return 'Message from Parent';
    }
  }

  static String adminAccess(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'دخول المشرف';
      case AppLanguage.algerian:
        return 'دخول الوالدين';
      default:
        return 'Admin Access';
    }
  }

  static String enterAdminPin(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'أدخل رمز المشرف';
      case AppLanguage.algerian:
        return 'دخل الكود تاع الوالدين';
      default:
        return 'Enter Admin PIN';
    }
  }

  static String parentAdminCode(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'رمز الوالدين/المشرف';
      case AppLanguage.algerian:
        return 'الكود تاع الوالدين';
      default:
        return 'Parent/admin code';
    }
  }

  static String verify(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تحقق';
      case AppLanguage.algerian:
        return 'تحقق';
      default:
        return 'Verify';
    }
  }

  static String invalidPin(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'الرمز غير صحيح';
      case AppLanguage.algerian:
        return 'الكود ماشي صحيح';
      default:
        return 'Invalid PIN';
    }
  }

  static String connectionError(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'خطأ في الاتصال';
      case AppLanguage.algerian:
        return 'كاين مشكل فالتوصيل';
      default:
        return 'Connection error';
    }
  }

  static String adminTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إدارة النظام';
      case AppLanguage.algerian:
        return 'إدارة السيستام';
      default:
        return 'System Administration';
    }
  }

  static String networkConfig(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعدادات الشبكة';
      case AppLanguage.algerian:
        return 'كونفيغوراسيون تاع اليزو';
      default:
        return 'Network Configuration';
    }
  }

  static String networkConfigDesc(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إدارة الواي فاي والاتصال بالإنترنت';
      case AppLanguage.algerian:
        return 'سقم الويفي والكونيكسيون';
      default:
        return 'Manage Wi-Fi and internet connectivity';
    }
  }

  static String removeDeviceOwner(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إزالة مدير الجهاز';
      case AppLanguage.algerian:
        return 'نحي التحكم تاع الوالدين';
      default:
        return 'Remove Device Owner';
    }
  }

  static String removeDeviceOwnerDesc(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'تعطيل التحكم الإداري بالكامل';
      case AppLanguage.algerian:
        return 'نحي قاع التحكم تاع الوالدين باش تقدر تخدم بالطابليت نورمال';
      default:
        return 'Completely disable administrative control';
    }
  }

  static String reEnableKiosk(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إعادة تفعيل وضع الكشك';
      case AppLanguage.algerian:
        return 'عاود قفل الطابليت';
      default:
        return 'Re-enable Kiosk Mode';
    }
  }

  static String kioskPaused(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'وضع الكشك متوقف مؤقتاً';
      case AppLanguage.algerian:
        return 'القفل راهو محبس شوية';
      default:
        return 'Kiosk mode is currently PAUSED';
    }
  }

  static String adminPrivilegesActive(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'صلاحيات المشرف نشطة';
      case AppLanguage.algerian:
        return 'راك عندك قاع التحكم دروك';
      default:
        return 'Admin Privileges Active';
    }
  }

  static String removeConfirmTitle(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'إزالة مدير الجهاز؟';
      case AppLanguage.algerian:
        return 'راك حاب تنحي التحكم؟';
      default:
        return 'Remove Device Owner?';
    }
  }

  static String removeConfirmDesc(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.arabic:
        return 'سيؤدي هذا إلى إزالة التحكم الإداري بشكل دائم. ستتمكن بعدها من إلغاء تثبيت التطبيق أو الخروج من وضع الكشك.\n\nسيعيد الجهاز تشغيل واجهة النظام.';
      case AppLanguage.algerian:
        return 'هادي راح تنحي التحكم تاع الوالدين قاع. تقدر مباعد تمحي لابليكاسيون ولا تخرج نورمال.\n\nالطابليت راح تعاود تولي كيما كانت.';
      default:
        return 'This will permanently remove administrative control from this app. You will then be able to uninstall the app or exit kiosk mode forever.\n\nThe device will restart the launcher.';
    }
  }
}