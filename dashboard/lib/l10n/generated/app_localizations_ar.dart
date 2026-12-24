// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get add => 'إضافة';

  @override
  String get allFilter => 'الكل';

  @override
  String get announcementPublished => 'الإعلان اتنشر';

  @override
  String get announcements => 'الإعلانات';

  @override
  String get appearance => 'المظهر';

  @override
  String get approvals => 'الموافقات';

  @override
  String get askAnAdministratorToFinishTheAccountSetup =>
      'اطلب من الأدمن يكمل إعداد الحساب.';

  @override
  String get assignments => 'الواجبات';

  @override
  String get attendance => 'الحضور';

  @override
  String get authInvalidCredentials => 'البريد الإلكتروني أو كلمة المرور غلط';

  @override
  String get authInvalidEmail => 'اكتب بريد إلكتروني صحيح';

  @override
  String get authLoginFailed => 'تسجيل الدخول فشل. جرب تاني.';

  @override
  String get authMissingRole => 'الحساب ده ناقصه الصلاحية. كلم الإدارة.';

  @override
  String get authNetworkError => 'مشكلة في الشبكة. اتأكد من اتصالك وجرب تاني.';

  @override
  String get authNotSetUp => 'الحساب ده لسه متظبطش في التطبيق. كلم الإدارة.';

  @override
  String get authProfileMissing => 'ملفك الشخصي مش موجود. كلم الإدارة.';

  @override
  String get authResetFailed =>
      'مش قادر أبعت لينك الاستعادة. اتأكد من البريد الإلكتروني.';

  @override
  String authResetSent(String email) {
    return 'لينك استعادة كلمة المرور اتبعت على $email';
  }

  @override
  String get authTooManyRequests => 'محاولات كتير. استنى شوية وجرب تاني.';

  @override
  String get authUserDisabled => 'الحساب ده متوقف. كلم الإدارة.';

  @override
  String get banned => 'محظور';

  @override
  String get cancel => 'إلغاء';

  @override
  String get category => 'التصنيف';

  @override
  String get changeStatus => 'تغيير الحالة';

  @override
  String get close => 'إغلاق';

  @override
  String get content => 'المحتوى';

  @override
  String get conversation => 'المحادثة';

  @override
  String get course => 'المادة';

  @override
  String get courses => 'المواد';

  @override
  String get createACourseBeforeSchedulingAnExam =>
      'اعمل مادة الأول قبل ما تجدول امتحان.';

  @override
  String get dashboardSetupBody =>
      'لوحة التحكم محتاجة تسجيل Firebase Web App خاص بيها قبل ما تقدر تدخل أي حد.';

  @override
  String get dashboardStaffAndStudentsSignInWithThe =>
      'لوحة التحكم - الدكاترة والطلبة بيدخلوا بنفس حساب التطبيق.';

  @override
  String get dateYYYYMMDD => 'التاريخ (سنة-شهر-يوم)';

  @override
  String get delete => 'حذف';

  @override
  String get deleteAnnouncement => 'تحذف الإعلان؟';

  @override
  String get deleteExam => 'حذف الامتحان';

  @override
  String get durationEG2Hours => 'المدة (مثال: ساعتين)';

  @override
  String get edit => 'تعديل';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get everythingElseAuthRolesAndTheQueriesIs =>
      'كل حاجة تانية - الدخول والصلاحيات والاستعلامات - متظبطة.';

  @override
  String get examDeleted => 'الامتحان اتحذف';

  @override
  String get examSchedule2 => 'جدول الامتحانات';

  @override
  String get exams => 'الامتحانات';

  @override
  String get importStudents => 'استيراد الطلبة';

  @override
  String get instructors => 'الدكاترة';

  @override
  String get itDisappearsFromTheAppForEveryone => 'هيختفي من التطبيق عند الكل.';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'نفس لغة الموبايل';

  @override
  String get markAsUrgent2 => 'تعيين كعاجل';

  @override
  String get module => 'الموديول';

  @override
  String get myAttendanceRecords => 'سجل حضوري';

  @override
  String get myPublishedResults => 'نتائجي المنشورة';

  @override
  String get myRecords => 'سجلاتي';

  @override
  String get newAnnouncement => 'إعلان جديد';

  @override
  String get newExam => 'امتحان جديد';

  @override
  String get noActiveRegistrationsForThisCourse =>
      'مفيش تسجيلات نشطة للمادة دي.';

  @override
  String get noAnnouncementsYet => 'مفيش إعلانات لحد دلوقتي.';

  @override
  String get noAssignmentsInThisCourseYet =>
      'مفيش واجبات في المادة دي لحد دلوقتي.';

  @override
  String get noCoursesYet => 'مفيش مواد لحد دلوقتي.';

  @override
  String get noExamsScheduledYet => 'مفيش امتحانات متجدولة لحد دلوقتي.';

  @override
  String get noMaterials => 'مفيش مواد علمية.';

  @override
  String get noModulesInThisCourseYet =>
      'مفيش موديولات في المادة دي لحد دلوقتي.';

  @override
  String get noPublishedResultsYet => 'مفيش نتائج منشورة لحد دلوقتي.';

  @override
  String get noRepliesYet => 'مفيش ردود لحد دلوقتي.';

  @override
  String get noStudentsMatch => 'مفيش طلبة مطابقين.';

  @override
  String get nothingWaiting => 'مفيش حاجة مستنية. ';

  @override
  String get oneStepLeft => 'فاضل خطوة';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get password => 'كلمة المرور';

  @override
  String get publish => 'نشر';

  @override
  String get publishThisResult => 'تنشر النتيجة دي؟';

  @override
  String get publishingHereIsTheSameActionAsApproving =>
      'النشر من هنا زي الموافقة من الموبايل بالظبط.';

  @override
  String get registerFirstHint =>
      'انت لسه مسجلش في أي مادة. سجل في مادة الأول وارجع هنا.';

  @override
  String get registrations => 'التسجيلات';

  @override
  String get reload => 'إعادة تحميل';

  @override
  String get replySent => 'الرد اتبعت';

  @override
  String get replyToTheStudent => 'الرد على الطالب';

  @override
  String get resourcesAccessBody =>
      'تقدر توصل للمصادر دي من خلال حسابك الجامعي. سجل دخول برقمك الجامعي وكلمة المرور عشان تتصفح المكتبة كاملة.';

  @override
  String get resultPublished => 'النتيجة اتنشرت';

  @override
  String get resultsWaitingForApproval => 'نتائج مستنية الموافقة';

  @override
  String get room => 'القاعة';

  @override
  String get save => 'حفظ';

  @override
  String get searchByNameOrEmail => 'دوّر بالاسم أو البريد';

  @override
  String get semesterFall => 'الخريف';

  @override
  String get semesterSpring => 'الربيع';

  @override
  String get semesterSummer => 'الصيف';

  @override
  String get sendReply => 'ابعت الرد';

  @override
  String get settings => 'الإعدادات';

  @override
  String get signIn2 => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get status => 'الحالة';

  @override
  String get statusClosed => 'مقفولة';

  @override
  String get statusInProgress => 'جاري العمل عليها';

  @override
  String get statusOpen => 'مفتوحة';

  @override
  String get statusResolved => 'اتحلت';

  @override
  String get studentRole => 'طالب';

  @override
  String get students => 'الطلبة';

  @override
  String get supportTickets => 'تذاكر الدعم';

  @override
  String get theDashboardNeedsItsOwnFirebaseWebApp =>
      'لوحة التحكم محتاجة تسجيل Firebase Web App خاص بيها ';

  @override
  String get theStudentWillSeeThisGradeInThe =>
      'الطالب هيشوف الدرجة في التطبيق على طول.';

  @override
  String get themeDark => 'غامق';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'حسب إعداد الموبايل';

  @override
  String get tickets => 'التذاكر';

  @override
  String get timeHHMM => 'الوقت (ساعة:دقيقة)';

  @override
  String get title => 'العنوان';

  @override
  String get validationEnterEmail => 'اكتب بريدك الإلكتروني';

  @override
  String get validationEnterPassword => 'اكتب كلمة المرور';

  @override
  String get validationEnterValidEmail => 'اكتب بريد إلكتروني صحيح';

  @override
  String get yourAccountHasBeenBannedPleaseContactAdmin =>
      'حسابك اتحظر. كلم الأدمن.';
}
