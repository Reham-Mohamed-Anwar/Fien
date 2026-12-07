// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'F!en';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get systemDefault => 'حسب إعدادات الجهاز';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get home => 'الرئيسية';

  @override
  String get browse => 'تصفح';

  @override
  String get chats => 'المحادثات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get welcome => 'مرحبًا';

  @override
  String get lost => 'مفقود';

  @override
  String get found => 'معثور عليه';

  @override
  String get search => 'بحث';

  @override
  String get myPosts => 'منشوراتي';

  @override
  String get changeName => 'تغيير الاسم';

  @override
  String get goToHome => 'الذهاب للرئيسية';

  @override
  String get openChat => 'فتح المحادثات';

  @override
  String welcomeTo(String userName) {
    return 'مرحبًا، $userName';
  }

  @override
  String get settingsTooltip => 'الإعدادات';

  @override
  String get notificationsTooltip => 'الإشعارات';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get couldNotLoadNotifications => 'تعذر تحميل الإشعارات';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات حتى الآن';

  @override
  String unreadNotifications(int count) {
    return '$count إشعارات غير مقروءة';
  }

  @override
  String failedUpdateNotification(String error) {
    return 'فشل تحديث الإشعار: $error';
  }

  @override
  String get messagesTitle => 'الرسائل';

  @override
  String get hideConversation => 'إخفاء المحادثة';

  @override
  String get deleteConversation => 'حذف المحادثة';

  @override
  String get deleteConversationTitle => 'حذف المحادثة؟';

  @override
  String get confirmDeleteConversation =>
      'هل أنت متأكد أنك تريد حذف هذه المحادثة؟';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get deleteAction => 'حذف';

  @override
  String get conversationHiddenSuccess => 'تم إخفاء المحادثة بنجاح';

  @override
  String get conversationDeletedSuccess => 'تم حذف المحادثة بنجاح';

  @override
  String couldNotHideConversation(String error) {
    return 'تعذر إخفاء المحادثة: $error';
  }

  @override
  String couldNotDeleteConversation(String error) {
    return 'تعذر حذف المحادثة: $error';
  }

  @override
  String get conversationOptionsTooltip => 'خيارات المحادثة';

  @override
  String get hiddenConversationsTooltip => 'المحادثات المخفية';

  @override
  String get messagesRefreshTooltip => 'تحديث';

  @override
  String get couldNotLoadConversations => 'تعذر تحميل المحادثات';

  @override
  String get noConversationsYet => 'لا توجد محادثات حتى الآن';

  @override
  String get noMessagesYet => 'لا توجد رسائل حتى الآن';

  @override
  String userLabel(int id) {
    return 'المستخدم $id';
  }

  @override
  String get editMessage => 'تعديل الرسالة';

  @override
  String get deleteMessage => 'حذف الرسالة';

  @override
  String get editMessageHint => 'أدخل رسالتك الجديدة';

  @override
  String get saveAction => 'حفظ';

  @override
  String get deleteMessageTitle => 'حذف الرسالة؟';

  @override
  String get confirmDeleteMessage => 'سيتم حذف هذه الرسالة من المحادثة.';

  @override
  String get messageUpdatedSuccess => 'تم تعديل الرسالة بنجاح';

  @override
  String get messageDeletedSuccess => 'تم حذف الرسالة بنجاح';

  @override
  String couldNotSendMessage(String error) {
    return 'تعذر إرسال الرسالة: $error';
  }

  @override
  String couldNotEditMessage(String error) {
    return 'تعذر تعديل الرسالة: $error';
  }

  @override
  String couldNotDeleteMessage(String error) {
    return 'تعذر حذف الرسالة: $error';
  }

  @override
  String get messageEditedLabel => 'تم التعديل';

  @override
  String get deletedMessageLabel => 'تم حذف هذه الرسالة';

  @override
  String get chatTitle => 'المحادثة';

  @override
  String get couldNotLoadMessages => 'تعذر تحميل الرسائل';

  @override
  String get noMessagesGreeting => 'لا توجد رسائل حتى الآن. ابدأ بالترحيب!';

  @override
  String get typeMessageHint => 'اكتب رسالة...';

  @override
  String get hiddenConversationsTitle => 'المحادثات المخفية';

  @override
  String get restoreConversation => 'استعادة المحادثة';

  @override
  String get conversationRestoredSuccess => 'تمت استعادة المحادثة بنجاح';

  @override
  String couldNotRestoreConversation(String error) {
    return 'تعذرت استعادة المحادثة: $error';
  }

  @override
  String get couldNotLoadHiddenConversations => 'تعذر تحميل المحادثات المخفية';

  @override
  String get noHiddenConversations => 'لا توجد محادثات مخفية';

  @override
  String get newMessageNotification => 'لديك رسالة جديدة';

  @override
  String get aiMatchNotification => 'لديك تطابق محتمل جديد';

  @override
  String get all => 'الكل';

  @override
  String resultsCount(int count) {
    return '$count نتيجة';
  }

  @override
  String get filters => 'الفلاتر';

  @override
  String get governorate => 'المحافظة';

  @override
  String get city => 'المدينة';

  @override
  String get date => 'التاريخ';

  @override
  String get category => 'التصنيف';

  @override
  String get applyFilters => 'تطبيق الفلاتر';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get noPostsFound => 'لا توجد منشورات';

  @override
  String get noPostsHint => 'جرّب منطقة مختلفة أو قلّل الفلاتر';

  @override
  String get couldNotLoadPosts => 'تعذر تحميل المنشورات';

  @override
  String get loadingPosts => 'جارٍ البحث عن المنشورات…';

  @override
  String get bags => 'الحقائب';

  @override
  String get electronics => 'الإلكترونيات';

  @override
  String get accessories => 'الإكسسوارات';

  @override
  String get clothing => 'الملابس';

  @override
  String get booksAndStationery => 'الكتب والأدوات المكتبية';

  @override
  String get keysAndOthers => 'المفاتيح وأغراض أخرى';

  @override
  String get identification => 'إثبات الهوية';

  @override
  String get officialDocuments => 'المستندات الرسمية';

  @override
  String get fromDate => 'من';

  @override
  String get toDate => 'إلى';

  @override
  String get selectDateRange => 'اختر الفترة الزمنية';

  @override
  String get welcomeBack => 'أهلاً بعودتك!';

  @override
  String get homeIntro => 'خلينا نساعد المفقودات ترجع لأصحابها.';

  @override
  String get searchHomeHint => 'ابحث عن الأشياء المفقودة أو المعثور عليها...';

  @override
  String get lostItems => 'أشياء مفقودة';

  @override
  String get foundItems => 'أشياء تم العثور عليها';

  @override
  String get categories => 'التصنيفات';

  @override
  String get recentPosts => 'أحدث المنشورات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get createPost => 'إنشاء منشور';

  @override
  String get createLostPost => 'فقدت شيئاً';

  @override
  String get createFoundPost => 'وجدت شيئاً';

  @override
  String get title => 'Item title';

  @override
  String get description => 'Item description';

  @override
  String get requiredField => 'This field is required';

  @override
  String get area => 'المنطقة';
}
