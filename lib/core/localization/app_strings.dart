import 'package:flutter/material.dart';

abstract class AppStrings {

  static AppStrings of(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final languageCode = locale.languageCode;
    
    switch (languageCode) {
      case 'ar':
        return const AppStringsArabic();
      case 'ur':
        return const AppStringsUrdu();
      case 'de':
        return const AppStringsGerman();
      case 'fr':
        return const AppStringsFrench();
      case 'es':
        return const AppStringsSpanish();
      case 'zh':
        return const AppStringsChinese();
      default:
        return const AppStringsEnglish();
    }
  }
  
  String get appName;
  String get welcome;
  String get startDay;
  String get close;
  String get save;
  String get cancel;
  String get ok;
  
  String get howCanWeHelp;
  String get quickLinks;
  String get typeYourQuestion;
  
  String get home;
  String get askQuestion;
  String get askNow;
  String get faq;
  String get savedAnswers;
  String get replies;
  String get questionsAwaitingAnswer;
  String get scholarDirectory;
  String get scholarPanel;
  String get adminPanel;
  String get settings;
  
  String get faqSubtitle;
  String get savedAnswersSubtitle;
  
  String get darkMode;
  String get language;
  String get account;
  String get about;
  String get aboutApp;
  String get underDevelopment;
  String get logout;
  String get confirmLogout;
  String get selectLanguage;
  String get appVersion;
  String get appDescription;
  
  String get login;
  String get signup;
  String get email;
  String get password;
  String get fullName;
  String get welcomeBack;
  
  String get noFAQs;
  String get search;
  String get searchForQuestion;
  String get summarize;
  String get resummarize;
  String get noResultsFound;
  String get summary;
  String get fullAnswer;
  String get topics;
  String get savedStatus;
  String get noSavedAnswers;
  String get failedToGenerateSummary;
  
  String get answerQuestion;
  String get submitAnswer;
  String get answerSubmitted;
  String get noScholarsAvailable;
  String get errorLoadingScholars;
  
  String get users;
  String get scholars;
  String get faqs;
  String get pending;
  String get noUsers;
  String get noScholars;
  String get noFAQsAdmin;
  String get noPendingQuestions;
  String get searchUsers;
  String get searchScholars;
  String get searchFAQs;
  String get answered;
  String get pendingStatus;
  String get loading;
  String get error;
  
  String get noRepliesYet;
  String get unknownScholar;
  
  String get noPermission;
  String get statistics;
  String get retry;
  String get totalUsers;
  String get totalScholars;
  String get totalFAQs;
  String get totalQuestions;
  String get roleLabel;
  String get statusLabel;
  
  // Scholar Panel
  String get refresh;
  String get questionLabel;
  String get yourAnswer;
  String get writeAnswerHint;
}

class AppStringsEnglish implements AppStrings {
  const AppStringsEnglish();
  // Common
  String get appName => 'Islamic Chatbot';
  String get welcome => 'Welcome';
  String get startDay => 'Start Your Day with Bismillah';
  String get close => 'Close';
  String get save => 'Save';
  String get cancel => 'Cancel';
  String get ok => 'OK';
  
  // General UI
  String get howCanWeHelp => 'How can we help you today?';
  String get quickLinks => 'Quick Links';
  String get typeYourQuestion => 'Type your question...';
  
  // Home
  String get home => 'Home';
  String get askQuestion => 'Ask a Question';
  String get askNow => 'Ask Now';
  String get faq => 'Frequently Asked Questions';
  String get savedAnswers => 'My Saved Answers';
  String get replies => 'Replies from Scholars';
  String get questionsAwaitingAnswer => 'Questions Awaiting Answer';
  String get scholarDirectory => 'Scholar Directory';
  String get scholarPanel => 'Scholar Panel';
  String get adminPanel => 'Admin Panel';
  String get settings => 'Settings';
  
  // Quick Links
  String get faqSubtitle => 'Most important questions and answers';
  String get savedAnswersSubtitle => 'Your favorite answers';
  
  // Settings
  String get darkMode => 'Dark Mode';
  String get language => 'Language';
  String get account => 'Account';
  String get about => 'About';
  String get aboutApp => 'About App';
  String get underDevelopment => 'Under Development';
  String get logout => 'Logout';
  String get confirmLogout => 'Are you sure you want to logout?';
  String get selectLanguage => 'Select Language';
  String get appVersion => 'Version 1.0.0';
  String get appDescription => 'An app that helps users ask Islamic questions and get verified answers from scholars.';
  
  // Auth
  String get login => 'Login';
  String get signup => 'Sign Up';
  String get email => 'Email';
  String get password => 'Password';
  String get fullName => 'Full Name';
  String get welcomeBack => 'Welcome Back';
  
  // FAQ
  String get noFAQs => 'No FAQs available yet';
  String get search => 'Search';
  String get searchForQuestion => 'Search for a question';
  String get summarize => 'Summarize';
  String get resummarize => 'Resummarize';
  String get noResultsFound => 'No results found';
  String get summary => 'Summary:';
  String get fullAnswer => 'Full Answer:';
  String get topics => 'Topics:';
  String get savedStatus => 'Saved';
  String get noSavedAnswers => 'No saved answers';
  String get failedToGenerateSummary => 'Failed to generate summary';
  
  // Scholar
  String get answerQuestion => 'Answer';
  String get submitAnswer => 'Submit Answer';
  String get answerSubmitted => 'Answer submitted successfully';
  String get noScholarsAvailable => 'No scholars available';
  String get errorLoadingScholars => 'Error loading scholars';
  
  // Admin
  String get users => 'Users';
  String get scholars => 'Scholars';
  String get faqs => 'FAQs';
  String get pending => 'Pending Questions';
  String get noUsers => 'No users yet';
  String get noScholars => 'No scholars yet';
  String get noFAQsAdmin => 'No FAQs yet';
  String get noPendingQuestions => 'No pending questions';
  String get searchUsers => 'Search users...';
  String get searchScholars => 'Search scholars...';
  String get searchFAQs => 'Search FAQs...';
  String get answered => 'Answered';
  String get pendingStatus => 'Pending';
  String get loading => 'Loading...';
  String get error => 'Error';
  
  // Replies
  String get noRepliesYet => 'No replies yet';
  String get unknownScholar => 'Unknown Scholar';
  
  // Admin Panel
  String get noPermission => 'You do not have permission to access this page';
  String get statistics => 'Statistics';
  String get retry => 'Retry';
  String get totalUsers => 'Total Users';
  String get totalScholars => 'Total Scholars';
  String get totalFAQs => 'Total FAQs';
  String get totalQuestions => 'Total Questions';
  String get roleLabel => 'Role:';
  String get statusLabel => 'Status:';
  
  // Scholar Panel
  String get refresh => 'Refresh';
  String get questionLabel => 'Question';
  String get yourAnswer => 'Your Answer';
  String get writeAnswerHint => 'Write your answer here...';
}

class AppStringsArabic implements AppStrings {
  const AppStringsArabic();
  // Common
  String get appName => 'المساعد الإسلامي';
  String get welcome => 'مرحباً';
  String get startDay => 'ابدأ يومك ببسم الله';
  String get close => 'إغلاق';
  String get save => 'حفظ';
  String get cancel => 'إلغاء';
  String get ok => 'حسناً';
  
  // General UI
  String get howCanWeHelp => 'كيف نساعدك اليوم؟';
  String get quickLinks => 'روابط سريعة';
  String get typeYourQuestion => 'اكتب سؤالك هنا...';
  
  // Home
  String get home => 'الرئيسية';
  String get askQuestion => 'اطرح سؤالاً';
  String get askNow => 'أسئل الآن';
  String get faq => 'الأسئلة الشائعة';
  String get savedAnswers => 'إجاباتي المحفوظة';
  String get replies => 'الردود الواردة';
  String get questionsAwaitingAnswer => 'أسئلة بانتظار الإجابة';
  String get scholarDirectory => 'دليل المشايخ';
  String get scholarPanel => 'لوحة الشيخ';
  String get adminPanel => 'لوحة الإدارة';
  String get settings => 'الإعدادات';
  
  // Quick Links
  String get faqSubtitle => 'أهم الأسئلة والإجابات';
  String get savedAnswersSubtitle => 'إجاباتك المفضلة';
  
  // Settings
  String get darkMode => 'الوضع الليلي';
  String get language => 'اللغة';
  String get account => 'الحساب';
  String get about => 'حول';
  String get aboutApp => 'حول التطبيق';
  String get underDevelopment => 'قيد التطوير';
  String get logout => 'تسجيل الخروج';
  String get confirmLogout => 'هل أنت متأكد من تسجيل الخروج؟';
  String get selectLanguage => 'اختر اللغة';
  String get appVersion => 'الإصدار 1.0.0';
  String get appDescription => 'تطبيق يساعد المستخدمين في طرح الأسئلة الإسلامية والحصول على إجابات موثقة من المشايخ.';
  
  // Auth
  String get login => 'تسجيل الدخول';
  String get signup => 'إنشاء حساب';
  String get email => 'البريد الإلكتروني';
  String get password => 'كلمة المرور';
  String get fullName => 'الاسم الكامل';
  String get welcomeBack => 'مرحباً بعودتك';
  
  // FAQ
  String get noFAQs => 'لا توجد أسئلة شائعة بعد';
  String get search => 'بحث';
  String get searchForQuestion => 'ابحث عن سؤال';
  String get summarize => 'ملخص';
  String get resummarize => 'إعادة الملخص';
  String get noResultsFound => 'لا توجد نتائج';
  String get summary => 'ملخص:';
  String get fullAnswer => 'النص الكامل:';
  String get topics => 'المواضيع:';
  String get savedStatus => 'محفوظ';
  String get noSavedAnswers => 'لا توجد إجابات محفوظة';
  String get failedToGenerateSummary => 'فشل إنشاء الملخص';
  
  // Scholar
  String get answerQuestion => 'أجب';
  String get submitAnswer => 'إرسال الإجابة';
  String get answerSubmitted => 'تم إرسال الإجابة بنجاح';
  String get noScholarsAvailable => 'لا توجد مشايخ متاحة';
  String get errorLoadingScholars => 'حدث خطأ في تحميل المشايخ';
  
  // Admin
  String get users => 'المستخدمون';
  String get scholars => 'المشايخ';
  String get faqs => 'الأسئلة الشائعة';
  String get pending => 'الأسئلة المعلقة';
  String get noUsers => 'لا يوجد مستخدمون بعد';
  String get noScholars => 'لا يوجد مشايخ بعد';
  String get noFAQsAdmin => 'لا توجد أسئلة شائعة بعد';
  String get noPendingQuestions => 'لا توجد أسئلة معلقة';
  String get searchUsers => 'ابحث عن مستخدم...';
  String get searchScholars => 'ابحث عن شيخ...';
  String get searchFAQs => 'ابحث عن سؤال...';
  String get answered => 'معتمد';
  String get pendingStatus => 'قيد الانتظار';
  String get loading => 'جارٍ التحميل...';
  String get error => 'خطأ';
  
  // Replies
  String get noRepliesYet => 'لا توجد ردود';
  String get unknownScholar => 'شيخ غير معروف';
  
  // Admin Panel
  String get noPermission => 'ليس لديك صلاحية للوصول إلى هذه الصفحة';
  String get statistics => 'الإحصائيات';
  String get retry => 'إعادة المحاولة';
  String get totalUsers => 'إجمالي المستخدمين';
  String get totalScholars => 'إجمالي المشايخ';
  String get totalFAQs => 'إجمالي الأسئلة الشائعة';
  String get totalQuestions => 'إجمالي الأسئلة';
  String get roleLabel => 'الدور:';
  String get statusLabel => 'الحالة:';
  
  // Scholar Panel
  String get refresh => 'تحديث';
  String get questionLabel => 'السؤال';
  String get yourAnswer => 'إجابتك';
  String get writeAnswerHint => 'اكتب إجابتك هنا...';
}

class AppStringsUrdu implements AppStrings {
  const AppStringsUrdu();
  
  // Common
  String get appName => 'اسلامی چیٹ بوٹ';
  String get welcome => 'خوش آمدید';
  String get startDay => 'اپنا دن بسم اللہ کے ساتھ شروع کریں';
  String get close => 'بند کریں';
  String get save => 'محفوظ کریں';
  String get cancel => 'منسوخ کریں';
  String get ok => 'ٹھیک ہے';
  
  // General UI
  String get howCanWeHelp => 'ہم آج آپ کی کیسے مدد کر سکتے ہیں؟';
  String get quickLinks => 'فوری روابط';
  String get typeYourQuestion => 'اپنا سوال یہاں لکھیں...';
  
  // Home
  String get home => 'ہوم';
  String get askQuestion => 'سوال پوچھیں';
  String get askNow => 'ابھی پوچھیں';
  String get faq => 'عمومی سوالات';
  String get savedAnswers => 'محفوظ جوابات';
  String get replies => 'علماء کے جوابات';
  String get questionsAwaitingAnswer => 'جواب کا انتظار کرنے والے سوالات';
  String get scholarDirectory => 'علماء کی ڈائریکٹری';
  String get scholarPanel => 'عالم پینل';
  String get adminPanel => 'ایڈمن پینل';
  String get settings => 'ترتیبات';
  
  // Quick Links
  String get faqSubtitle => 'اہم سوالات اور جوابات';
  String get savedAnswersSubtitle => 'آپ کے پسندیدہ جوابات';
  
  // Settings
  String get darkMode => 'ڈارک موڈ';
  String get language => 'زبان';
  String get account => 'اکاؤنٹ';
  String get about => 'ایپ کے بارے میں';
  String get aboutApp => 'ایپ کے بارے میں';
  String get underDevelopment => 'تطوير کے تحت';
  String get logout => 'لاگ آؤٹ';
  String get confirmLogout => 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟';
  String get selectLanguage => 'زبان منتخب کریں';
  String get appVersion => 'ورژن 1.0.0';
  String get appDescription => 'ایک ایپ جو صارفین کو اسلامی سوالات پوچھنے اور علماء سے تصدیق شدہ جوابات حاصل کرنے میں مدد کرتی ہے۔';
  
  // Auth
  String get login => 'لاگ ان کریں';
  String get signup => 'سائن اپ کریں';
  String get email => 'ای میل';
  String get password => 'پاس ورڈ';
  String get fullName => 'پورا نام';
  String get welcomeBack => 'واپس آنے پر خوش آمدید';
  
  // FAQ
  String get noFAQs => 'ابھی تک کوئی عمومی سوالات دستیاب نہیں ہیں';
  String get search => 'تلاش';
  String get searchForQuestion => 'سوال تلاش کریں';
  String get summarize => 'خلاصہ بنائیں';
  String get resummarize => 'دوبارہ خلاصہ بنائیں';
  String get noResultsFound => 'کوئی نتائج نہیں ملے';
  String get summary => 'خلاصہ:';
  String get fullAnswer => 'مکمل جواب:';
  String get topics => 'موضوعات:';
  String get savedStatus => 'محفوظ';
  String get noSavedAnswers => 'کوئی محفوظ جوابات نہیں';
  String get failedToGenerateSummary => 'خلاصہ بنانے میں ناکام';
  
  // Scholar
  String get answerQuestion => 'جواب دیں';
  String get submitAnswer => 'جواب جمع کریں';
  String get answerSubmitted => 'جواب کامیابی سے جمع ہو گیا';
  String get noScholarsAvailable => 'کوئی علماء دستیاب نہیں';
  String get errorLoadingScholars => 'علماء لوڈ کرنے میں خرابی';
  
  // Admin
  String get users => 'صارفین';
  String get scholars => 'علماء';
  String get faqs => 'عمومی سوالات';
  String get pending => 'زیر التواء سوالات';
  String get noUsers => 'ابھی تک کوئی صارف نہیں';
  String get noScholars => 'ابھی تک کوئی عالم نہیں';
  String get noFAQsAdmin => 'ابھی تک کوئی عمومی سوالات نہیں';
  String get noPendingQuestions => 'کوئی زیر التواء سوالات نہیں';
  String get searchUsers => 'صارفین تلاش کریں...';
  String get searchScholars => 'علماء تلاش کریں...';
  String get searchFAQs => 'سوالات تلاش کریں...';
  String get answered => 'جواب دیا';
  String get pendingStatus => 'زیر التواء';
  String get loading => 'لوڈ ہو رہا ہے...';
  String get error => 'خرابی';
  
  // Replies
  String get noRepliesYet => 'ابھی تک کوئی جوابات نہیں';
  String get unknownScholar => 'نامعلوم عالم';
  
  // Admin Panel
  String get noPermission => 'آپ کے پاس اس صفحے تک رسائی کی اجازت نہیں ہے';
  String get statistics => 'اعداد و شمار';
  String get retry => 'دوبارہ کوشش کریں';
  String get totalUsers => 'کل صارفین';
  String get totalScholars => 'کل علماء';
  String get totalFAQs => 'کل عمومی سوالات';
  String get totalQuestions => 'کل سوالات';
  String get roleLabel => 'کردار:';
  String get statusLabel => 'حالت:';
  
  // Scholar Panel
  String get refresh => 'تازہ کریں';
  String get questionLabel => 'سوال';
  String get yourAnswer => 'آپ کا جواب';
  String get writeAnswerHint => 'اپنا جواب یہاں لکھیں...';
}

class AppStringsGerman implements AppStrings {
  const AppStringsGerman();
  
  // Common
  String get appName => 'Islamischer Chatbot';
  String get welcome => 'Willkommen';
  String get startDay => 'Beginnen Sie Ihren Tag mit Bismillah';
  String get close => 'Schließen';
  String get save => 'Speichern';
  String get cancel => 'Abbrechen';
  String get ok => 'OK';
  
  // General UI
  String get howCanWeHelp => 'Wie können wir Ihnen heute helfen?';
  String get quickLinks => 'Schnellzugriffe';
  String get typeYourQuestion => 'Ihre Frage eingeben...';
  
  // Home
  String get home => 'Startseite';
  String get askQuestion => 'Eine Frage stellen';
  String get askNow => 'Jetzt fragen';
  String get faq => 'Häufig gestellte Fragen';
  String get savedAnswers => 'Meine gespeicherten Antworten';
  String get replies => 'Antworten von Gelehrten';
  String get questionsAwaitingAnswer => 'Auf Antwort wartende Fragen';
  String get scholarDirectory => 'Gelehrten-Verzeichnis';
  String get scholarPanel => 'Gelehrten-Panel';
  String get adminPanel => 'Admin-Panel';
  String get settings => 'Einstellungen';
  
  // Quick Links
  String get faqSubtitle => 'Wichtigste Fragen und Antworten';
  String get savedAnswersSubtitle => 'Ihre bevorzugten Antworten';
  
  // Settings
  String get darkMode => 'Dunkler Modus';
  String get language => 'Sprache';
  String get account => 'Konto';
  String get about => 'Über';
  String get aboutApp => 'Über die App';
  String get underDevelopment => 'In Entwicklung';
  String get logout => 'Abmelden';
  String get confirmLogout => 'Sind Sie sicher, dass Sie sich abmelden möchten?';
  String get selectLanguage => 'Sprache auswählen';
  String get appVersion => 'Version 1.0.0';
  String get appDescription => 'Eine App, die Benutzern hilft, islamische Fragen zu stellen und verifizierte Antworten von Gelehrten zu erhalten.';
  
  // Auth
  String get login => 'Anmelden';
  String get signup => 'Registrieren';
  String get email => 'E-Mail';
  String get password => 'Passwort';
  String get fullName => 'Vollständiger Name';
  String get welcomeBack => 'Willkommen zurück';
  
  // FAQ
  String get noFAQs => 'Noch keine FAQs verfügbar';
  String get search => 'Suchen';
  String get searchForQuestion => 'Nach einer Frage suchen';
  String get summarize => 'Zusammenfassen';
  String get resummarize => 'Neu zusammenfassen';
  String get noResultsFound => 'Keine Ergebnisse gefunden';
  String get summary => 'Zusammenfassung:';
  String get fullAnswer => 'Vollständige Antwort:';
  String get topics => 'Themen:';
  String get savedStatus => 'Gespeichert';
  String get noSavedAnswers => 'Keine gespeicherten Antworten';
  String get failedToGenerateSummary => 'Zusammenfassung konnte nicht erstellt werden';
  
  // Scholar
  String get answerQuestion => 'Antworten';
  String get submitAnswer => 'Antwort absenden';
  String get answerSubmitted => 'Antwort erfolgreich übermittelt';
  String get noScholarsAvailable => 'Keine Gelehrten verfügbar';
  String get errorLoadingScholars => 'Fehler beim Laden der Gelehrten';
  
  // Admin
  String get users => 'Benutzer';
  String get scholars => 'Gelehrte';
  String get faqs => 'FAQs';
  String get pending => 'Ausstehende Fragen';
  String get noUsers => 'Noch keine Benutzer';
  String get noScholars => 'Noch keine Gelehrten';
  String get noFAQsAdmin => 'Noch keine FAQs';
  String get noPendingQuestions => 'Keine ausstehenden Fragen';
  String get searchUsers => 'Benutzer suchen...';
  String get searchScholars => 'Gelehrte suchen...';
  String get searchFAQs => 'FAQs suchen...';
  String get answered => 'Beantwortet';
  String get pendingStatus => 'Ausstehend';
  String get loading => 'Wird geladen...';
  String get error => 'Fehler';
  
  // Replies
  String get noRepliesYet => 'Noch keine Antworten';
  String get unknownScholar => 'Unbekannter Gelehrter';
  
  // Admin Panel
  String get noPermission => 'Sie haben keine Berechtigung, auf diese Seite zuzugreifen';
  String get statistics => 'Statistiken';
  String get retry => 'Wiederholen';
  String get totalUsers => 'Gesamtbenutzer';
  String get totalScholars => 'Gesamtgelehrte';
  String get totalFAQs => 'Gesamt-FAQs';
  String get totalQuestions => 'Gesamtfragen';
  String get roleLabel => 'Rolle:';
  String get statusLabel => 'Status:';
  
  // Scholar Panel
  String get refresh => 'Aktualisieren';
  String get questionLabel => 'Frage';
  String get yourAnswer => 'Ihre Antwort';
  String get writeAnswerHint => 'Schreiben Sie Ihre Antwort hier...';
}

class AppStringsFrench implements AppStrings {
  const AppStringsFrench();
  
  // Common
  String get appName => 'Chatbot Islamique';
  String get welcome => 'Bienvenue';
  String get startDay => 'Commencez votre journée avec Bismillah';
  String get close => 'Fermer';
  String get save => 'Enregistrer';
  String get cancel => 'Annuler';
  String get ok => 'OK';
  
  // General UI
  String get howCanWeHelp => 'Comment pouvons-nous vous aider aujourd\'hui ?';
  String get quickLinks => 'Liens rapides';
  String get typeYourQuestion => 'Saisissez votre question...';
  
  // Home
  String get home => 'Accueil';
  String get askQuestion => 'Poser une question';
  String get askNow => 'Demander maintenant';
  String get faq => 'Questions fréquentes';
  String get savedAnswers => 'Mes réponses sauvegardées';
  String get replies => 'Réponses des érudits';
  String get questionsAwaitingAnswer => 'Questions en attente de réponse';
  String get scholarDirectory => 'Répertoire des érudits';
  String get scholarPanel => 'Panneau érudit';
  String get adminPanel => 'Panneau d\'administration';
  String get settings => 'Paramètres';
  
  // Quick Links
  String get faqSubtitle => 'Questions et réponses les plus importantes';
  String get savedAnswersSubtitle => 'Vos réponses préférées';
  
  // Settings
  String get darkMode => 'Mode sombre';
  String get language => 'Langue';
  String get account => 'Compte';
  String get about => 'À propos';
  String get aboutApp => 'À propos de l\'application';
  String get underDevelopment => 'En développement';
  String get logout => 'Déconnexion';
  String get confirmLogout => 'Êtes-vous sûr de vouloir vous déconnecter ?';
  String get selectLanguage => 'Sélectionner la langue';
  String get appVersion => 'Version 1.0.0';
  String get appDescription => 'Une application qui aide les utilisateurs à poser des questions islamiques et à obtenir des réponses vérifiées de la part des érudits.';
  
  // Auth
  String get login => 'Connexion';
  String get signup => 'S\'inscrire';
  String get email => 'E-mail';
  String get password => 'Mot de passe';
  String get fullName => 'Nom complet';
  String get welcomeBack => 'Bon retour';
  
  // FAQ
  String get noFAQs => 'Aucune FAQ disponible pour le moment';
  String get search => 'Rechercher';
  String get searchForQuestion => 'Rechercher une question';
  String get summarize => 'Résumer';
  String get resummarize => 'Résumer à nouveau';
  String get noResultsFound => 'Aucun résultat trouvé';
  String get summary => 'Résumé:';
  String get fullAnswer => 'Réponse complète:';
  String get topics => 'Sujets:';
  String get savedStatus => 'Enregistré';
  String get noSavedAnswers => 'Aucune réponse enregistrée';
  String get failedToGenerateSummary => 'Échec de la génération du résumé';
  
  // Scholar
  String get answerQuestion => 'Répondre';
  String get submitAnswer => 'Soumettre la réponse';
  String get answerSubmitted => 'Réponse soumise avec succès';
  String get noScholarsAvailable => 'Aucun érudit disponible';
  String get errorLoadingScholars => 'Erreur lors du chargement des érudits';
  
  // Admin
  String get users => 'Utilisateurs';
  String get scholars => 'Érudits';
  String get faqs => 'FAQs';
  String get pending => 'Questions en attente';
  String get noUsers => 'Aucun utilisateur pour le moment';
  String get noScholars => 'Aucun érudit pour le moment';
  String get noFAQsAdmin => 'Aucune FAQ pour le moment';
  String get noPendingQuestions => 'Aucune question en attente';
  String get searchUsers => 'Rechercher des utilisateurs...';
  String get searchScholars => 'Rechercher des érudits...';
  String get searchFAQs => 'Rechercher des FAQs...';
  String get answered => 'Répondu';
  String get pendingStatus => 'En attente';
  String get loading => 'Chargement...';
  String get error => 'Erreur';
  
  // Replies
  String get noRepliesYet => 'Aucune réponse pour le moment';
  String get unknownScholar => 'Érudit inconnu';
  
  // Admin Panel
  String get noPermission => 'Vous n\'avez pas la permission d\'accéder à cette page';
  String get statistics => 'Statistiques';
  String get retry => 'Réessayer';
  String get totalUsers => 'Total des utilisateurs';
  String get totalScholars => 'Total des érudits';
  String get totalFAQs => 'Total des FAQs';
  String get totalQuestions => 'Total des questions';
  String get roleLabel => 'Rôle:';
  String get statusLabel => 'Statut:';
  
  // Scholar Panel
  String get refresh => 'Actualiser';
  String get questionLabel => 'Question';
  String get yourAnswer => 'Votre réponse';
  String get writeAnswerHint => 'Écrivez votre réponse ici...';
}

class AppStringsSpanish implements AppStrings {
  const AppStringsSpanish();
  
  // Common
  String get appName => 'Chatbot Islámico';
  String get welcome => 'Bienvenido';
  String get startDay => 'Comienza tu día con Bismillah';
  String get close => 'Cerrar';
  String get save => 'Guardar';
  String get cancel => 'Cancelar';
  String get ok => 'OK';
  
  // General UI
  String get howCanWeHelp => '¿Cómo podemos ayudarte hoy?';
  String get quickLinks => 'Accesos rápidos';
  String get typeYourQuestion => 'Escribe tu pregunta...';
  
  // Home
  String get home => 'Inicio';
  String get askQuestion => 'Hacer una pregunta';
  String get askNow => 'Preguntar ahora';
  String get faq => 'Preguntas frecuentes';
  String get savedAnswers => 'Mis respuestas guardadas';
  String get replies => 'Respuestas de eruditos';
  String get questionsAwaitingAnswer => 'Preguntas esperando respuesta';
  String get scholarDirectory => 'Directorio de eruditos';
  String get scholarPanel => 'Panel de eruditos';
  String get adminPanel => 'Panel de administración';
  String get settings => 'Configuración';
  
  // Quick Links
  String get faqSubtitle => 'Preguntas y respuestas más importantes';
  String get savedAnswersSubtitle => 'Tus respuestas favoritas';
  
  // Settings
  String get darkMode => 'Modo oscuro';
  String get language => 'Idioma';
  String get account => 'Cuenta';
  String get about => 'Acerca de';
  String get aboutApp => 'Acerca de la aplicación';
  String get underDevelopment => 'En desarrollo';
  String get logout => 'Cerrar sesión';
  String get confirmLogout => '¿Está seguro de que desea cerrar sesión?';
  String get selectLanguage => 'Seleccionar idioma';
  String get appVersion => 'Versión 1.0.0';
  String get appDescription => 'Una aplicación que ayuda a los usuarios a hacer preguntas islámicas y obtener respuestas verificadas de eruditos.';
  
  // Auth
  String get login => 'Iniciar sesión';
  String get signup => 'Registrarse';
  String get email => 'Correo electrónico';
  String get password => 'Contraseña';
  String get fullName => 'Nombre completo';
  String get welcomeBack => 'Bienvenido de nuevo';
  
  // FAQ
  String get noFAQs => 'No hay preguntas frecuentes disponibles aún';
  String get search => 'Buscar';
  String get searchForQuestion => 'Buscar una pregunta';
  String get summarize => 'Resumir';
  String get resummarize => 'Resumir de nuevo';
  String get noResultsFound => 'No se encontraron resultados';
  String get summary => 'Resumen:';
  String get fullAnswer => 'Respuesta completa:';
  String get topics => 'Temas:';
  String get savedStatus => 'Guardado';
  String get noSavedAnswers => 'No hay respuestas guardadas';
  String get failedToGenerateSummary => 'Error al generar el resumen';
  
  // Scholar
  String get answerQuestion => 'Responder';
  String get submitAnswer => 'Enviar respuesta';
  String get answerSubmitted => 'Respuesta enviada exitosamente';
  String get noScholarsAvailable => 'No hay eruditos disponibles';
  String get errorLoadingScholars => 'Error al cargar eruditos';
  
  // Admin
  String get users => 'Usuarios';
  String get scholars => 'Eruditos';
  String get faqs => 'Preguntas frecuentes';
  String get pending => 'Preguntas pendientes';
  String get noUsers => 'No hay usuarios aún';
  String get noScholars => 'No hay eruditos aún';
  String get noFAQsAdmin => 'No hay preguntas frecuentes aún';
  String get noPendingQuestions => 'No hay preguntas pendientes';
  String get searchUsers => 'Buscar usuarios...';
  String get searchScholars => 'Buscar eruditos...';
  String get searchFAQs => 'Buscar preguntas frecuentes...';
  String get answered => 'Respondido';
  String get pendingStatus => 'Pendiente';
  String get loading => 'Cargando...';
  String get error => 'Error';
  
  // Replies
  String get noRepliesYet => 'Aún no hay respuestas';
  String get unknownScholar => 'Erudito desconocido';
  
  // Admin Panel
  String get noPermission => 'No tienes permiso para acceder a esta página';
  String get statistics => 'Estadísticas';
  String get retry => 'Reintentar';
  String get totalUsers => 'Total de usuarios';
  String get totalScholars => 'Total de eruditos';
  String get totalFAQs => 'Total de preguntas frecuentes';
  String get totalQuestions => 'Total de preguntas';
  String get roleLabel => 'Rol:';
  String get statusLabel => 'Estado:';
  
  // Scholar Panel
  String get refresh => 'Actualizar';
  String get questionLabel => 'Pregunta';
  String get yourAnswer => 'Tu respuesta';
  String get writeAnswerHint => 'Escribe tu respuesta aquí...';
}

class AppStringsChinese implements AppStrings {
  const AppStringsChinese();
  
  // Common
  String get appName => '伊斯兰聊天机器人';
  String get welcome => '欢迎';
  String get startDay => '以真主之名开始您的一天';
  String get close => '关闭';
  String get save => '保存';
  String get cancel => '取消';
  String get ok => '确定';
  
  // General UI
  String get howCanWeHelp => '我们今天如何帮助您？';
  String get quickLinks => '快速链接';
  String get typeYourQuestion => '在此输入您的问题...';
  
  // Home
  String get home => '首页';
  String get askQuestion => '提问';
  String get askNow => '立即提问';
  String get faq => '常见问题';
  String get savedAnswers => '我保存的答案';
  String get replies => '学者的回复';
  String get questionsAwaitingAnswer => '等待回答的问题';
  String get scholarDirectory => '学者目录';
  String get scholarPanel => '学者面板';
  String get adminPanel => '管理员面板';
  String get settings => '设置';
  
  // Quick Links
  String get faqSubtitle => '最重要的问题和答案';
  String get savedAnswersSubtitle => '您最喜欢的答案';
  
  // Settings
  String get darkMode => '深色模式';
  String get language => '语言';
  String get account => '账户';
  String get about => '关于';
  String get aboutApp => '关于应用';
  String get underDevelopment => '开发中';
  String get logout => '退出登录';
  String get confirmLogout => '您确定要退出登录吗？';
  String get selectLanguage => '选择语言';
  String get appVersion => '版本 1.0.0';
  String get appDescription => '一个帮助用户提出伊斯兰问题并从学者那里获得验证答案的应用程序。';
  
  // Auth
  String get login => '登录';
  String get signup => '注册';
  String get email => '电子邮件';
  String get password => '密码';
  String get fullName => '全名';
  String get welcomeBack => '欢迎回来';
  
  // FAQ
  String get noFAQs => '暂无常见问题';
  String get search => '搜索';
  String get searchForQuestion => '搜索问题';
  String get summarize => '总结';
  String get resummarize => '重新总结';
  String get noResultsFound => '未找到结果';
  String get summary => '摘要:';
  String get fullAnswer => '完整答案:';
  String get topics => '主题:';
  String get savedStatus => '已保存';
  String get noSavedAnswers => '没有保存的答案';
  String get failedToGenerateSummary => '生成摘要失败';
  
  // Scholar
  String get answerQuestion => '回答';
  String get submitAnswer => '提交答案';
  String get answerSubmitted => '答案提交成功';
  String get noScholarsAvailable => '没有可用的学者';
  String get errorLoadingScholars => '加载学者时出错';
  
  // Admin
  String get users => '用户';
  String get scholars => '学者';
  String get faqs => '常见问题';
  String get pending => '待处理问题';
  String get noUsers => '暂无用户';
  String get noScholars => '暂无学者';
  String get noFAQsAdmin => '暂无常见问题';
  String get noPendingQuestions => '没有待处理问题';
  String get searchUsers => '搜索用户...';
  String get searchScholars => '搜索学者...';
  String get searchFAQs => '搜索常见问题...';
  String get answered => '已回答';
  String get pendingStatus => '待处理';
  String get loading => '加载中...';
  String get error => '错误';
  
  // Replies
  String get noRepliesYet => '暂无回复';
  String get unknownScholar => '未知学者';
  
  // Admin Panel
  String get noPermission => '您无权访问此页面';
  String get statistics => '统计数据';
  String get retry => '重试';
  String get totalUsers => '总用户数';
  String get totalScholars => '总学者数';
  String get totalFAQs => '总常见问题数';
  String get totalQuestions => '总问题数';
  String get roleLabel => '角色:';
  String get statusLabel => '状态:';
  
  // Scholar Panel
  String get refresh => '刷新';
  String get questionLabel => '问题';
  String get yourAnswer => '您的答案';
  String get writeAnswerHint => '在此写下您的答案...';
}

