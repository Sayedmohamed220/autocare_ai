import 'package:flutter/widgets.dart';

class AppLanguageScope extends InheritedWidget {
  final String languageCode;
  const AppLanguageScope({super.key, required this.languageCode, required super.child});

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLanguageScope>()?.languageCode ?? 'en';

  @override
  bool updateShouldNotify(AppLanguageScope oldWidget) => languageCode != oldWidget.languageCode;
}

extension AppTranslation on BuildContext {
  bool get isArabic => AppLanguageScope.of(this) == 'ar';

  String tr(String english, [String? arabic]) {
    if (!isArabic) return english;
    if (arabic != null) return arabic;
    return _translations[english] ?? _translateDynamic(english);
  }
}

String _translateDynamic(String value) {
  const words = <String, String>{
    'Engine Oil': 'زيت المحرك', 'Air Filter': 'فلتر الهواء', 'Brake Pads': 'تيل الفرامل',
    'Oil': 'الزيت', 'Filter': 'الفلتر', 'Brakes': 'الفرامل', 'Tires': 'الإطارات', 'Battery': 'البطارية',
  };
  var result = value;
  for (final entry in words.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  if (result == 'All good') return 'كل شيء على ما يرام';
  if (result == 'No data') return 'لا توجد بيانات';
  if (result == 'Add a record to start tracking') return 'أضف سجل صيانة لبدء المتابعة';
  if (result.startsWith('Next: ')) return result.replaceFirst('Next: ', 'التالي: ')
      .replaceFirst(' in ', ' خلال ').replaceFirst(' km', ' كم');
  if (result.endsWith(' is overdue')) return result.replaceFirst(' is overdue', ' متأخر عن موعده');
  if (result.endsWith(' overdue')) return result.replaceFirst(' overdue', ' متأخر');
  if (result.endsWith(' soon')) return result.replaceFirst(' soon', ' قريبًا');
  final due = RegExp(r'due in ([0-9,]+) km').firstMatch(result);
  if (due != null) return result.replaceFirst(due.group(0)!, 'موعده بعد ${due.group(1)} كم');
  final lastDone = RegExp(r'Last done ([0-9,]+) km / ([0-9]+) months ago \(interval ([0-9,]+) km / ([0-9]+) months\)').firstMatch(result);
  if (lastDone != null) {
    return 'آخر صيانة منذ ${lastDone.group(1)} كم / ${lastDone.group(2)} شهرًا '
        '(الفترة الموصى بها ${lastDone.group(3)} كم / ${lastDone.group(4)} شهرًا)';
  }
  if (result.startsWith('Error:')) return result.replaceFirst('Error:', 'خطأ:');
  return result;
}

const Map<String, String> _translations = {
  'Low': 'منخفض', 'RPM': 'عدد لفات المحرك', 'Speed': 'السرعة', 'Coolant': 'سائل التبريد',
  'Your car, always one step ahead': 'سيارتك دائمًا في خطوة متقدمة',
  'Welcome back': 'مرحبًا بعودتك', 'Log in to track your car': 'سجّل الدخول لمتابعة سيارتك',
  'New here? ': 'مستخدم جديد؟ ', 'Create account': 'إنشاء حساب', 'Email': 'البريد الإلكتروني',
  'Password': 'كلمة المرور', 'Forgot password?': 'نسيت كلمة المرور؟', 'Log in': 'تسجيل الدخول',
  'Continue with Google': 'المتابعة باستخدام Google',
  'Maintenance made simple': 'صيانة سيارتك أصبحت أسهل', 'Already have an account? ': 'لديك حساب بالفعل؟ ',
  'Full name': 'الاسم بالكامل', 'Your name': 'اسمك', 'At least 8 characters': '8 أحرف على الأقل',
  'Required': 'هذا الحقل مطلوب', 'Enter a valid email': 'أدخل بريدًا إلكترونيًا صحيحًا',
  'Password reset needs an online account (Firebase).': 'إعادة تعيين كلمة المرور تحتاج إلى حساب متصل (Firebase).',
  'Google sign-in needs Firebase setup.': 'تسجيل الدخول عبر Google يحتاج إلى إعداد Firebase.',
  'An account already exists on this device. Please log in.': 'يوجد حساب بالفعل على هذا الجهاز. يُرجى تسجيل الدخول.',
  'No account found. Create one first.': 'لم يتم العثور على حساب. أنشئ حسابًا أولًا.',
  'Wrong email or password.': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  'My Cars': 'سياراتي', 'No cars yet. Tap "+ Add car" to start.': 'لا توجد سيارات حتى الآن. اضغط على «إضافة سيارة» للبدء.',
  '+ Add car': '+ إضافة سيارة', 'Add car': 'إضافة سيارة', 'Edit car': 'تعديل السيارة',
  'Make': 'الشركة المصنعة', 'Model': 'الموديل', 'Year': 'سنة الصنع', 'Odometer (km)': 'عداد المسافة (كم)',
  'Last service (optional)': 'آخر صيانة (اختياري)', 'Helps us calculate your reminders from day one.': 'يساعدنا ذلك في حساب مواعيد الصيانة من البداية.',
  'Save changes': 'حفظ التغييرات', 'Save': 'حفظ', 'Not sure': 'غير متأكد', '~1 month ago': 'منذ شهر تقريبًا',
  '~3 months ago': 'منذ 3 أشهر تقريبًا', '~6 months ago': 'منذ 6 أشهر تقريبًا', '~1 year ago': 'منذ سنة تقريبًا',
  '2+ years ago': 'منذ سنتين أو أكثر', 'Enter a number': 'أدخل رقمًا', 'Enter a valid year': 'أدخل سنة صحيحة',
  'Must be positive': 'يجب أن تكون القيمة موجبة', 'Could not save:': 'تعذر الحفظ:',
  'Expenses': 'المصروفات', 'Monthly': 'شهري', 'Yearly': 'سنوي', 'Total · all time': 'الإجمالي · كل الفترات',
  'No expenses yet': 'لا توجد مصروفات حتى الآن', 'Live OBD': 'بيانات OBD المباشرة', 'Connected': 'متصل',
  'Cylinder 1 misfire detected': 'تم اكتشاف خلل احتراق في الأسطوانة 1',
  'Have the spark plug and ignition coil inspected': 'افحص شمعة الإشعال وملف الإشعال',
  'AI insight': 'تحليل الذكاء الاصطناعي',
  'This misfire pattern appeared 3 times this week. Book an inspection soon.': 'ظهر نمط خلل الاحتراق هذا 3 مرات هذا الأسبوع. يُفضّل حجز فحص قريبًا.',
  'Demo data — connect an OBD-II adapter to see real readings.': 'بيانات تجريبية — وصّل جهاز OBD-II لعرض القراءات الحقيقية.',
  'Profile': 'الملف الشخصي', 'Guest': 'زائر', 'Maintenance reminders': 'تذكيرات الصيانة',
  'Remind me before': 'ذكّرني قبل الموعد بـ', 'Send a test notification': 'إرسال إشعار تجريبي',
  'Schedule a test in 1 minute': 'جدولة إشعار تجريبي بعد دقيقة', 'Scheduled reminders': 'التذكيرات المجدولة',
  'Load demo data': 'تحميل بيانات تجريبية', 'Log out': 'تسجيل الخروج', 'Demo data loaded': 'تم تحميل البيانات التجريبية',
  'Language': 'اللغة', 'Arabic': 'العربية', 'English': 'الإنجليزية', 'days': 'أيام',
  'Update odometer': 'تحديث عداد المسافة', 'Cancel': 'إلغاء', 'Delete': 'حذف',
  'The car and all its maintenance records will be removed.': 'سيتم حذف السيارة وجميع سجلات الصيانة الخاصة بها.',
  'Odometer cannot be lower than the current value.': 'لا يمكن أن تكون قراءة العداد أقل من القراءة الحالية.',
  'Car not found': 'لم يتم العثور على السيارة', 'Export PDF report': 'تصدير تقرير PDF',
  'Could not create the report:': 'تعذر إنشاء التقرير:',
  'Predicted risks': 'المخاطر المتوقعة', 'Estimated from mileage, time since last service and car age.': 'تقدير بناءً على المسافة ووقت آخر صيانة وعمر السيارة.',
  'History': 'السجل', 'No records yet.': 'لا توجد سجلات حتى الآن.', '+ Add record': '+ إضافة سجل',
  'No risks detected. Your car is in good shape.': 'لم يتم اكتشاف مخاطر. سيارتك بحالة جيدة.',
  'Estimated cost': 'التكلفة التقديرية', 'No record yet': 'لا يوجد سجل سابق', 'High': 'مرتفع', 'Medium': 'متوسط',
  'Soon': 'قريبًا', 'Overdue': 'متأخر', 'OK': 'جيد', 'months': 'أشهر',
  'Edit maintenance': 'تعديل الصيانة', 'Add maintenance': 'إضافة صيانة', 'Type': 'النوع', 'Date': 'التاريخ',
  'Cost (EGP, optional)': 'التكلفة (جنيه، اختياري)', 'Enter a valid odometer value': 'أدخل قراءة عداد صحيحة',
  'Enter a valid cost': 'أدخل تكلفة صحيحة', 'Engine Oil': 'زيت المحرك', 'Air Filter': 'فلتر الهواء',
  'Brake Pads': 'تيل الفرامل', 'Tires': 'الإطارات', 'Battery': 'البطارية',
  'Oil': 'الزيت', 'Filter': 'الفلتر', 'Brakes': 'الفرامل',
  'Error:': 'خطأ:', 'No service record. Estimated from car age and mileage': 'لا يوجد سجل صيانة. تم التقدير حسب عمر السيارة والمسافة المقطوعة',
  'Total': 'الإجمالي', 'Cars': 'السيارات', 'AI Assistant': 'مساعد الذكاء الاصطناعي',
};
