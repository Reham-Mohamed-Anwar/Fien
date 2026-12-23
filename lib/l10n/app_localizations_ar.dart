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
  String get messageSent => 'أُرسلت';

  @override
  String get messageDelivered => 'وصلت';

  @override
  String get messageSeen => 'شوهدت';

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
  String get title => 'اسم الغرض';

  @override
  String get description => 'وصف الغرض';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get area => 'المنطقة';

  @override
  String get postDetails => 'تفاصيل المنشور';

  @override
  String get postUnavailable => 'هذا المنشور لم يعد متاحاً.';

  @override
  String get keys => 'المفاتيح';

  @override
  String get other => 'أخرى';

  @override
  String get sensitiveItem => 'غرض حساس';

  @override
  String get statusMatched => 'تم التطابق';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get sensitiveWarningTitle => 'احمِ المعلومات الشخصية';

  @override
  String get sensitiveWarning =>
      'الصور غير متاحة. لا تكتب أرقام الهوية أو الأسماء الكاملة الموجودة في المستندات أو أي بيانات شخصية.';

  @override
  String get sensitivePublic => 'سيظهر هذا المنشور للجميع.';

  @override
  String get sensitivePendingTitle => 'لم يُنشر بعد';

  @override
  String get sensitivePendingHint => 'عدّل هذا المنشور واحفظه لنشره.';

  @override
  String get sensitiveVerifyHint =>
      'تحقق من الغرض في المحادثة ولا تشارك أرقام الهوية.';

  @override
  String get conversationUnavailable => 'هذه المحادثة لم تعد متاحة.';

  @override
  String get itemImageOptional => 'صورة الغرض (اختياري)';

  @override
  String get photoUnavailable => 'غير متاحة لهذا التصنيف';

  @override
  String get editPost => 'تعديل المنشور';

  @override
  String get deletePost => 'حذف المنشور';

  @override
  String get deletePostTitle => 'حذف المنشور؟';

  @override
  String confirmDeletePost(String title) {
    return 'سيُحذف \"$title\" نهائيًا مع الإعجابات والمطابقات الخاصة به.';
  }

  @override
  String get postDeleted => 'تم حذف المنشور.';

  @override
  String get couldNotDeletePost =>
      'تعذر حذف المنشور. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get savingChanges => 'جارٍ الحفظ…';

  @override
  String get postUpdated => 'تم تحديث المنشور.';

  @override
  String get postUpdateFailed =>
      'تعذر حفظ التغييرات. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get notYourPost => 'يمكنك تعديل منشوراتك فقط.';

  @override
  String get completedPostNotEditable => 'لا يمكن تعديل منشور مكتمل.';

  @override
  String get couldNotLoadPost => 'تعذر تحميل المنشور.';

  @override
  String get matchDetails => 'تفاصيل التطابق';

  @override
  String get reviewMatch => 'مراجعة التطابق';

  @override
  String get possibleMatch => 'تطابق محتمل';

  @override
  String get checkBeforeHandover => 'تحقق قبل التسليم';

  @override
  String get checkBeforeHandoverHint =>
      'التطابق ليس دليلاً على الملكية. تحقق من إحدى التفاصيل في المحادثة. تظل المنشورات نشطة حتى يؤكد الطرفان التسليم.';

  @override
  String get confirmMatch => 'نعم، متطابقان';

  @override
  String get rejectMatch => 'غير متطابقين';

  @override
  String get confirmMatchQuestion =>
      'هل تؤكد أن المنشورين عن نفس الغرض؟ لا يمكن تغيير هذه الإجابة.';

  @override
  String get rejectMatchQuestion =>
      'هل تريد إغلاق هذا التطابق؟ لا يمكن التراجع. سيظل المنشوران نشطين.';

  @override
  String get matchClosed => 'هذا التطابق مغلق';

  @override
  String get matchClosedHint => 'لم يعد المنشوران مرتبطين ببعضهما.';

  @override
  String get you => 'أنت';

  @override
  String get confirmedLabel => 'تم التأكيد';

  @override
  String get awaitingConfirmation => 'في انتظار التأكيد';

  @override
  String get awaitingYourDecision => 'في انتظار قرارك';

  @override
  String get confirmHandover => 'تأكيد التسليم';

  @override
  String get confirmAfterReturn => 'أكّد بعد إرجاع الغرض';

  @override
  String get confirmAfterReturnHint =>
      'تابع فقط إذا كنت قد سلّمت الغرض بالفعل. يُعد طلبك تأكيداً منك.';

  @override
  String get sendHandoverRequest => 'تأكيد وإرسال الطلب';

  @override
  String get sendHandoverQuestion => 'هل سلّمت الغرض بالفعل؟';

  @override
  String get waitingForConfirmation => 'في انتظار التأكيد';

  @override
  String get pendingPostsActive => 'قيد الانتظار · تظل المنشورات نشطة';

  @override
  String get handoverRequest => 'طلب تأكيد التسليم';

  @override
  String get didYouReceive => 'هل استلمت الغرض؟';

  @override
  String get didYouReceiveHint =>
      'أكّد فقط إذا عاد إليك الغرض بأمان. إذا رفضت، سيظل المنشوران نشطين.';

  @override
  String get confirmReceipt => 'تأكيد الاستلام';

  @override
  String get rejectRequest => 'رفض الطلب';

  @override
  String get confirmReceiptQuestion =>
      'هل تؤكد أن الغرض عاد إليك؟ سيكتمل المنشوران ولا يمكن التراجع.';

  @override
  String get rejectRequestQuestion =>
      'هل تريد رفض الطلب؟ يعني ذلك أنك لم تستلم الغرض. سيظل المنشوران نشطين.';

  @override
  String get itemReturned => 'تم إرجاع الغرض';

  @override
  String get itemReturnedHint =>
      'أكّد الطرفان التسليم. اكتمل المنشوران ولن يظهرا في التصفح.';

  @override
  String get requestRejected => 'تم رفض الطلب';

  @override
  String get requestRejectedHint =>
      'يظل المنشوران نشطين. ناقشا الخطوات التالية في المحادثة.';

  @override
  String get handoverBusy => 'يوجد طلب تسليم آخر جارٍ لهذا الغرض.';

  @override
  String get openConversation => 'فتح المحادثة';

  @override
  String get backToConversation => 'العودة إلى المحادثة';

  @override
  String get seeMyPosts => 'عرض منشوراتي';

  @override
  String get requestHandoverConfirmation => 'طلب تأكيد التسليم';

  @override
  String get matchUpdated => 'تم التحديث بنجاح.';

  @override
  String get actionNotAllowed => 'غير مسموح لك بهذا الإجراء.';

  @override
  String get actionOutdated => 'تغيرت الحالة. يتم الآن عرض أحدث حالة.';

  @override
  String get actionFailed => 'حدث خطأ. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get couldNotLoadMatch => 'تعذر تحميل التطابق.';

  @override
  String otherConfirms(String name) {
    return 'يؤكد $name';
  }

  @override
  String handoverWith(String name) {
    return 'التسليم مع $name';
  }

  @override
  String waitForOther(String name) {
    return 'سنخطرك عندما يرد $name.';
  }

  @override
  String receiverWaits(String name) {
    return 'بعد استلام الغرض، سيرسل لك $name طلب تأكيد هنا.';
  }
}
