// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Serhil Calendar';

  @override
  String get appTagline => 'Akıllı takvim, hedefler ve görevler';

  @override
  String get navToday => 'Bugün';

  @override
  String get navCalendar => 'Takvim';

  @override
  String get navTasks => 'Görevler';

  @override
  String get navGoals => 'Hedefler';

  @override
  String get navInsights => 'Analiz';

  @override
  String get menu => 'Menü';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get add => 'Ekle';

  @override
  String get done => 'Tamam';

  @override
  String get close => 'Kapat';

  @override
  String get undo => 'Geri al';

  @override
  String get apply => 'Uygula';

  @override
  String get previous => 'Önceki';

  @override
  String get next => 'Sonraki';

  @override
  String get untitled => 'Başlıksız';

  @override
  String get today => 'Bugün';

  @override
  String get tomorrow => 'Yarın';

  @override
  String get allDay => 'Tüm gün';

  @override
  String get noEvents => 'Planlanmış bir şey yok';

  @override
  String minutesShort(Object minutes) {
    return '$minutes dk';
  }

  @override
  String hoursShort(Object hours) {
    return '$hours sa';
  }

  @override
  String daysLeft(Object count) {
    return '$count gün kaldı';
  }

  @override
  String dueOn(Object date) {
    return 'Son tarih $date';
  }

  @override
  String get overdue => 'Gecikti';

  @override
  String get dragHint => 'Yeniden planlamak için basılı tutup sürükleyin';

  @override
  String movedTo(Object time) {
    return '$time saatine taşındı';
  }

  @override
  String get quickAdd => 'Hızlı ekle';

  @override
  String get quickAddHint => 'örn. Yarın saat 15’te doktor';

  @override
  String get voiceListening => 'Dinleniyor…';

  @override
  String get voiceUnavailable => 'Bu cihazda sesli giriş kullanılamıyor';

  @override
  String get voiceTip => 'Mikrofona dokunup konuşun';

  @override
  String get parsedWhen => 'Ne zaman';

  @override
  String get parsedNoDate => 'Tarih yok — görev olarak eklenecek';

  @override
  String get createEvent => 'Takvime ekle';

  @override
  String get createTask => 'Görev olarak ekle';

  @override
  String eventAdded(Object title) {
    return '“$title” eklendi';
  }

  @override
  String get viewDay => 'Gün';

  @override
  String get viewWeek => 'Hafta';

  @override
  String get viewTimetable => 'Ders programı';

  @override
  String get viewMonth => 'Ay';

  @override
  String get viewAgenda => 'Ajanda';

  @override
  String get viewYear => 'Yıl';

  @override
  String period(Object number) {
    return '$number. ders';
  }

  @override
  String get addClass => 'Ders ekle';

  @override
  String weekNumber(Object number) {
    return '$number. hafta';
  }

  @override
  String get newEvent => 'Yeni etkinlik';

  @override
  String get editEvent => 'Etkinliği düzenle';

  @override
  String get title => 'Başlık';

  @override
  String get notes => 'Notlar';

  @override
  String get starts => 'Başlangıç';

  @override
  String get ends => 'Bitiş';

  @override
  String get category => 'Kategori';

  @override
  String get eventType => 'Tür';

  @override
  String get repeat => 'Tekrar';

  @override
  String get reminders => 'Hatırlatıcılar';

  @override
  String get alarmSound => 'Alarm sesi';

  @override
  String get persistentAlarm => 'Kalıcı alarm';

  @override
  String get persistentAlarmHint => 'Kapatana ya da erteleyene kadar çalar';

  @override
  String get location => 'Konum';

  @override
  String get useCurrentLocation => 'Mevcut konumumu kullan';

  @override
  String get travelBy => 'Ulaşım';

  @override
  String get calendar => 'Takvim';

  @override
  String get personalCalendar => 'Kişisel';

  @override
  String get catWork => 'İş';

  @override
  String get catStudy => 'Eğitim';

  @override
  String get catFamily => 'Aile';

  @override
  String get catHealth => 'Sağlık';

  @override
  String get catRest => 'Dinlenme';

  @override
  String get catPersonal => 'Kişisel';

  @override
  String get kindGeneral => 'Etkinlik';

  @override
  String get kindMeeting => 'Toplantı';

  @override
  String get kindMedication => 'İlaç';

  @override
  String get kindBirthday => 'Doğum günü';

  @override
  String get kindBill => 'Fatura / ödeme';

  @override
  String get kindClass => 'Ders';

  @override
  String get kindExam => 'Sınav';

  @override
  String get kindPrayer => 'Namaz';

  @override
  String get repeatNone => 'Tekrarlanmaz';

  @override
  String get repeatDaily => 'Her gün';

  @override
  String get repeatWeekdays => 'Hafta içi her gün';

  @override
  String get repeatWeekly => 'Her hafta';

  @override
  String get repeatMonthly => 'Her ay';

  @override
  String get repeatYearly => 'Her yıl';

  @override
  String minutesBefore(Object minutes) {
    return '$minutes dk önce';
  }

  @override
  String get atStart => 'Başlangıçta';

  @override
  String get hourBefore => '1 saat önce';

  @override
  String get dayBefore => '1 gün önce';

  @override
  String get soundSystem => 'Sistem varsayılanı';

  @override
  String get soundChime => 'Çan';

  @override
  String get soundBell => 'Zil';

  @override
  String get soundAlarm => 'Alarm';

  @override
  String get soundAdhan => 'Ezan';

  @override
  String get travelDriving => 'Araba';

  @override
  String get travelTransit => 'Toplu taşıma';

  @override
  String get travelWalking => 'Yürüyüş';

  @override
  String get travelCycling => 'Bisiklet';

  @override
  String get conflictTitle => 'Zaman çakışması';

  @override
  String conflictBody(Object titles) {
    return 'Şununla çakışıyor: $titles';
  }

  @override
  String get saveAnyway => 'Yine de kaydet';

  @override
  String get findFreeSlot => 'Boş zaman bul';

  @override
  String get noFreeSlot => 'Bu hafta boş zaman bulunamadı';

  @override
  String get editRecurringTitle => 'Tekrarlayan etkinliği değiştir';

  @override
  String get thisEventOnly => 'Yalnızca bu etkinlik';

  @override
  String get allEvents => 'Serideki tüm etkinlikler';

  @override
  String get readOnlyCalendar => 'Bu takvimi yalnızca görüntüleyebilirsiniz';

  @override
  String get newTask => 'Yeni görev';

  @override
  String get editTask => 'Görevi düzenle';

  @override
  String get dueDate => 'Son tarih';

  @override
  String get noDueDate => 'Son tarih yok';

  @override
  String get estimate => 'Tahmini süre';

  @override
  String get priority => 'Öncelik';

  @override
  String get priorityLow => 'Düşük';

  @override
  String get priorityMedium => 'Orta';

  @override
  String get priorityHigh => 'Yüksek';

  @override
  String get priorityCritical => 'Kritik';

  @override
  String get important => 'Önemli';

  @override
  String get urgent => 'Acil';

  @override
  String get assignee => 'Atanan kişi';

  @override
  String get goal => 'Hedef';

  @override
  String get noGoal => 'Hedef yok';

  @override
  String get noTasks => 'Görev yok — tadını çıkarın';

  @override
  String get listTab => 'Liste';

  @override
  String get matrixTab => 'Matris';

  @override
  String get completedTab => 'Bitenler';

  @override
  String get swipeComplete => 'Tamamla';

  @override
  String get swipeTomorrow => 'Yarına';

  @override
  String get taskCompleted => 'Görev tamamlandı';

  @override
  String get taskMovedTomorrow => 'Yarına taşındı';

  @override
  String get autoSchedule => 'Otomatik planla';

  @override
  String get autoScheduleTitle => 'Önerilen plan';

  @override
  String get autoScheduleBody =>
      'Bekleyen görevler önceliğe ve son tarihe göre boş zamanınıza yerleştirildi.';

  @override
  String get autoScheduleEmpty => 'Şu an planlanacak bir şey yok';

  @override
  String unplacedTasks(Object count) {
    return '$count görev son tarihten önce sığmadı';
  }

  @override
  String get planApplied => 'Plan zaman çizelgenize eklendi';

  @override
  String get unschedule => 'Zaman çizelgesinden kaldır';

  @override
  String get qDoNow => 'Hemen yap';

  @override
  String get qDoNowSub => 'Acil ve önemli';

  @override
  String get qSchedule => 'Planla';

  @override
  String get qScheduleSub => 'Önemli, acil değil';

  @override
  String get qDelegate => 'Devret';

  @override
  String get qDelegateSub => 'Acil, önemli değil';

  @override
  String get qEliminate => 'Ele';

  @override
  String get qEliminateSub => 'İkisi de değil';

  @override
  String get focusTimer => 'Odak zamanlayıcı';

  @override
  String get focusSession => 'Odak';

  @override
  String get shortBreak => 'Mola';

  @override
  String get start => 'Başlat';

  @override
  String get pause => 'Duraklat';

  @override
  String get reset => 'Sıfırla';

  @override
  String sessionsToday(Object count) {
    return 'Bugün $count odak seansı';
  }

  @override
  String get focusDone => 'Odak seansı bitti — mola verin!';

  @override
  String focusOn(Object title) {
    return 'Üzerinde çalışılan: $title';
  }

  @override
  String get newGoal => 'Yeni hedef';

  @override
  String get goalTitle => 'Neyi başarmak istiyorsunuz?';

  @override
  String get description => 'Açıklama';

  @override
  String get targetDate => 'Hedef tarih';

  @override
  String get milestones => 'Kilometre taşları';

  @override
  String get addMilestone => 'Kilometre taşı ekle';

  @override
  String get milestoneTitle => 'Kilometre taşı';

  @override
  String progressPercent(Object percent) {
    return '%$percent tamamlandı';
  }

  @override
  String get noGoals => 'İlk hedefinizi belirleyin ve adımlara bölün';

  @override
  String get scheduleNextStep => 'Sonraki adımı planla';

  @override
  String nextStepScheduled(Object time) {
    return 'Sonraki adım $time için planlandı';
  }

  @override
  String get linkedTasks => 'Bağlı görevler';

  @override
  String get yearGoalsHeading => 'Bu yıl ulaşmak istediğim hedefler';

  @override
  String get yearPlanner => 'Yıllık planlayıcı';

  @override
  String get projects => 'Projeler ve hedefler';

  @override
  String get habits => 'Alışkanlıklar';

  @override
  String get newHabit => 'Yeni alışkanlık';

  @override
  String get habitName => 'Alışkanlık adı';

  @override
  String get dailyTarget => 'Günde kaç kez';

  @override
  String streakDays(Object count) {
    return '$count günlük seri';
  }

  @override
  String get habitsToday => 'Bugünün alışkanlıkları';

  @override
  String get insightsTitle => 'Zaman analizi';

  @override
  String get plannedVsCompleted =>
      'Planlanan ve tamamlanan görevler · son 7 gün';

  @override
  String get planned => 'Planlanan';

  @override
  String get completed => 'Tamamlanan';

  @override
  String get timeByCategory => 'Kategoriye göre zaman · bu hafta';

  @override
  String get goalProgress => 'Hedef ilerlemesi';

  @override
  String get habitCompletion => 'Alışkanlık tamamlama · son 7 gün';

  @override
  String get completionRate => 'Tamamlama oranı';

  @override
  String get scheduledHours => 'Planlanan süre';

  @override
  String get focusSessionsStat => 'Odak seansları';

  @override
  String get showTable => 'Tablo olarak göster';

  @override
  String get showChart => 'Grafik olarak göster';

  @override
  String get day => 'Gün';

  @override
  String get hours => 'Saat';

  @override
  String leaveBy(Object time) {
    return '$time’de çıkın';
  }

  @override
  String travelMinutes(Object minutes) {
    return '$minutes dk yol';
  }

  @override
  String weatherDelay(Object minutes) {
    return 'Hava için +$minutes dk';
  }

  @override
  String get timeToLeave => 'Çıkma zamanı';

  @override
  String timeToLeaveBody(Object title, Object minutes) {
    return '$title için şimdi çıkın — yaklaşık $minutes dk yol.';
  }

  @override
  String get wxClear => 'Açık';

  @override
  String get wxCloudy => 'Bulutlu';

  @override
  String get wxFog => 'Sisli';

  @override
  String get wxDrizzle => 'Çisenti';

  @override
  String get wxRain => 'Yağmurlu';

  @override
  String get wxSnow => 'Karlı';

  @override
  String get wxStorm => 'Fırtına';

  @override
  String get prayerTimes => 'Namaz vakitleri';

  @override
  String get fajr => 'İmsak';

  @override
  String get sunrise => 'Güneş';

  @override
  String get dhuhr => 'Öğle';

  @override
  String get asr => 'İkindi';

  @override
  String get maghrib => 'Akşam';

  @override
  String get isha => 'Yatsı';

  @override
  String nextPrayer(Object name, Object time) {
    return 'Sıradaki: $name $time';
  }

  @override
  String get calculationMethod => 'Hesaplama yöntemi';

  @override
  String get asrHanafi => 'Hanefi ikindi';

  @override
  String get adhanReminders => 'Ezan hatırlatıcıları';

  @override
  String qibla(Object degrees) {
    return 'Kıble kuzeyden $degrees°';
  }

  @override
  String get hijriCalendar => 'Hicri takvim';

  @override
  String get showHijri => 'Hicri tarihleri göster';

  @override
  String get holidays => 'Tatiller';

  @override
  String get holNewYear => 'Yılbaşı';

  @override
  String get holWomensDay => 'Dünya Kadınlar Günü';

  @override
  String get holNowruz => 'Nevruz';

  @override
  String get holLabourDay => 'Emek ve Dayanışma Günü';

  @override
  String get holTrSovereignty => 'Ulusal Egemenlik ve Çocuk Bayramı';

  @override
  String get holTrYouth => 'Gençlik ve Spor Bayramı';

  @override
  String get holTrDemocracy => 'Demokrasi ve Milli Birlik Günü';

  @override
  String get holTrVictory => 'Zafer Bayramı';

  @override
  String get holTrRepublic => 'Cumhuriyet Bayramı';

  @override
  String get holIslamicNewYear => 'Hicri Yılbaşı';

  @override
  String get holAshura => 'Aşure Günü';

  @override
  String get holMawlid => 'Mevlid Kandili';

  @override
  String get holRamadanStart => 'Ramazan başlangıcı';

  @override
  String get holLaylatAlQadr => 'Kadir Gecesi';

  @override
  String get holEidAlFitr => 'Ramazan Bayramı';

  @override
  String get holArafah => 'Arefe';

  @override
  String get holEidAlAdha => 'Kurban Bayramı';

  @override
  String get sharedCalendars => 'Paylaşılan takvimler';

  @override
  String get newSharedCalendar => 'Yeni paylaşılan takvim';

  @override
  String get calFamily => 'Aile';

  @override
  String get calClassroom => 'Sınıf';

  @override
  String get calDepartment => 'Departman';

  @override
  String get members => 'Üyeler';

  @override
  String get roleOwner => 'Sahip';

  @override
  String get roleEditor => 'Düzenleyebilir';

  @override
  String get roleViewer => 'Yalnızca görüntüler';

  @override
  String get invite => 'Davet et';

  @override
  String get inviteHint => 'Ad veya e-posta';

  @override
  String get syncNow => 'Şimdi eşitle';

  @override
  String lastSynced(Object time) {
    return 'Son eşitleme $time';
  }

  @override
  String get neverSynced => 'Henüz eşitlenmedi';

  @override
  String syncUpdates(Object count) {
    return 'Paylaşılan takvimlerden $count güncelleme';
  }

  @override
  String get syncUpToDate => 'Her şey güncel';

  @override
  String get cloudNotConfigured =>
      'Demo eşitleme (cihaz üzerinde). Cihazlar arası paylaşım için Supabase veya Firebase bağlayın.';

  @override
  String get integrations => 'Entegrasyonlar';

  @override
  String get deviceCalendar => 'Cihaz takvimleri';

  @override
  String get deviceCalendarDesc =>
      'Bu telefondaki Google, iCloud ve Outlook takvimleriyle çift yönlü eşitleme';

  @override
  String get importEvents => 'Etkinlikleri içe aktar';

  @override
  String get exportEvents => 'Etkinlikleri dışa aktar';

  @override
  String get importBirthdays => 'Kişilerden doğum günlerini al';

  @override
  String birthdayOf(Object name) {
    return '$name doğum günü';
  }

  @override
  String get shareIcs => '.ics dosyası olarak paylaş';

  @override
  String get emailAgenda => 'Bugünün ajandasını e-postayla gönder';

  @override
  String importedCount(Object count) {
    return '$count öğe içe aktarıldı';
  }

  @override
  String exportedCount(Object count) {
    return '$count etkinlik dışa aktarıldı';
  }

  @override
  String get permissionDenied => 'İzin verilmedi';

  @override
  String get settings => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Cihaz dili';

  @override
  String get theme => 'Görünüm';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'OLED koyu';

  @override
  String get myRole => 'Çalışma alanım';

  @override
  String get roleManager => 'Yönetici';

  @override
  String get roleEmployee => 'Çalışan';

  @override
  String get roleTeacher => 'Öğretmen';

  @override
  String get roleStudent => 'Öğrenci';

  @override
  String get roleManagerDesc =>
      'Kilometre taşları, görev devri, ekip takvimleri';

  @override
  String get roleEmployeeDesc =>
      'Öncelikler, odak zamanlayıcı, son tarihler, yol';

  @override
  String get roleTeacherDesc =>
      'Ders programı, ders hazırlığı, sınavlar, veliler';

  @override
  String get roleStudentDesc =>
      'Dersler, ödev geri sayımları, çalışma serileri';

  @override
  String get homeLocation => 'Ev konumu';

  @override
  String get workHours => 'Planlama saatleri';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get enableNotifications => 'Hatırlatıcıları ve alarmları etkinleştir';

  @override
  String get testNotification => 'Test hatırlatıcısı gönder';

  @override
  String get snooze => '10 dk ertele';

  @override
  String get dismiss => 'Kapat';

  @override
  String get resetDemo => 'Örnek verileri yeniden yükle';

  @override
  String get about => 'Hakkında';

  @override
  String get welcome => 'Serhil Calendar’a hoş geldiniz';

  @override
  String get welcomeBody =>
      'Hedeflerinizi planlayın, zamanınızı düzenleyin ve işlerinizi bitirin — Uygurca, İngilizce veya Türkçe.';

  @override
  String get chooseLanguage => 'Dilinizi seçin';

  @override
  String get chooseRole => 'Kimin için planlıyorsunuz?';

  @override
  String get getStarted => 'Başla';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get nextUp => 'Sıradaki';

  @override
  String get todayAgenda => 'Bugünün ajandası';

  @override
  String get teamMilestones => 'Proje kilometre taşları';

  @override
  String get delegated => 'Devredilen görevler';

  @override
  String conflictsToday(Object count) {
    return 'Bugün $count zaman çakışması';
  }

  @override
  String get resolve => 'Çöz';

  @override
  String conflictResolved(Object title, Object time) {
    return '“$title” $time saatine taşındı';
  }

  @override
  String get teamLoad => 'Ekip iş yükü';

  @override
  String get topPriorities => 'Bugünün en önemlileri';

  @override
  String get startFocus => 'Odaklan';

  @override
  String get classesToday => 'Bugünkü dersler';

  @override
  String get noClassesToday => 'Bugün ders yok';

  @override
  String get lessonPrep => 'Ders hazırlığı';

  @override
  String get examsGrading => 'Sınavlar ve notlandırma';

  @override
  String get classAnnouncements => 'Sınıf ve veli takvimi';

  @override
  String get countdowns => 'Son tarihler ve sınavlar';

  @override
  String get studyStreak => 'Çalışma serisi';

  @override
  String inDays(Object count) {
    return '$count gün sonra';
  }

  @override
  String get commute => 'Yol';

  @override
  String get dailyPlanner => 'Günlük planlayıcı';

  @override
  String get todaysProgress => 'Bugünkü ilerleme';

  @override
  String get dayProgress => 'İlerleme';

  @override
  String progressDoneOf(Object done, Object total) {
    return '$total işten $done tanesi tamam';
  }

  @override
  String get dailyVerse => 'Günün ayeti ve duası';

  @override
  String get anotherVerse => 'Başka bir tane göster';

  @override
  String get dailyInsight => 'Günün bilgisi';

  @override
  String get insightVerse => 'Ayet ve dua';

  @override
  String get insightMath => 'Matematik';

  @override
  String get insightScience => 'Fen';

  @override
  String get insightEnglish => 'İngilizce';

  @override
  String get wordSynonyms => 'Eş anlamlılar';

  @override
  String get wordAntonyms => 'Zıt anlamlılar';

  @override
  String get wordExample => 'Örnek cümle';

  @override
  String get posNoun => 'isim';

  @override
  String get posVerb => 'fiil';

  @override
  String get posAdj => 'sıfat';

  @override
  String get posAdv => 'zarf';

  @override
  String get installApp => 'Uygulamayı yükle';

  @override
  String get installAppBody =>
      'Serhil Calendar\'ı ana ekranınıza ya da masaüstünüze ekleyin. Normal bir uygulama gibi kendi penceresinde açılır.';

  @override
  String get installNow => 'Yükle';

  @override
  String get installDone =>
      'Uygulama yüklendi. Ana ekranınızdan açabilirsiniz.';

  @override
  String get installIosStep1 =>
      'Safari\'de Paylaş düğmesine (ok işaretli kare) dokunun.';

  @override
  String get installIosStep2 => '“Ana Ekrana Ekle”yi seçin.';

  @override
  String get installIosStep3 =>
      '“Ekle”ye dokunun. Serhil Calendar simgesi ana ekranınızda belirir.';

  @override
  String get installManual =>
      'Tarayıcınızın menüsünü (⋮ veya ⋯) açın ve “Uygulamayı yükle” ya da “Ana ekrana ekle”yi seçin.';

  @override
  String get downloadApk => 'Android için indir (APK)';

  @override
  String get downloadApkHint =>
      'İndirdikten sonra dosyayı açın. Android sorarsa bu kaynaktan uygulama yüklemeye izin verin.';

  @override
  String priorityHint(Object n) {
    return '$n. en önemli iş…';
  }

  @override
  String get addLine => 'Satır ekle';

  @override
  String get removeLine => 'Satırı sil';

  @override
  String get gratitude => 'Şükür';

  @override
  String get gratitudeHint => 'Bugün şükrettiğim bir şey…';

  @override
  String get dontForget => 'Unutma';

  @override
  String get notesHint => 'Hatırlatmalar ve serbest notlar…';

  @override
  String get learningSummary => 'Bugün öğrendiklerim';

  @override
  String get learningHint => 'Önemli noktalar, yeni kelimeler, kısa özet…';

  @override
  String get water => 'Su';

  @override
  String glasses(Object count, Object target) {
    return '$count / $target bardak';
  }

  @override
  String get waterHint =>
      'Bardak eklemek için şişeye dokun, çıkarmak için basılı tut';

  @override
  String get waterGoalReached => 'Su hedefine ulaştın!';

  @override
  String get allPrioritiesDone => 'Tüm öncelikler tamam — harika!';

  @override
  String get dailyMotto =>
      'Her gün atılan küçük adımlar büyük değişimlere yol açar';

  @override
  String get showDailyVerse => 'Günün bilgisi kartı';

  @override
  String get showDailyVerseBody =>
      'Her gün bir ayet veya dua, bir matematik formülü, bir fen bilgisi ve bir İngilizce kelime';

  @override
  String get openPlanner => 'Planlayıcıyı aç';

  @override
  String focusMinutesPreset(Object minutes) {
    return '$minutes dk';
  }

  @override
  String focusCelebrate(Object minutes) {
    return '$minutes dakikalık odak tamamlandı!';
  }

  @override
  String get backup => 'Yedekleme';

  @override
  String get exportBackup => 'Yedeği dışa aktar (JSON)';

  @override
  String get importBackup => 'Yedeği içe aktar';

  @override
  String backupImported(Object count) {
    return '$count öğe geri yüklendi';
  }

  @override
  String get backupInvalid => 'Bu dosya bir Serhil Calendar yedeği değil';

  @override
  String get account => 'Hesap ve eşitleme';

  @override
  String get accountIntro =>
      'Telefon, tablet ve web arasında eşitlemek ve takvim paylaşmak için giriş yapın. Hesap olmadan her şey bu cihazda kalır.';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get yourName => 'Adınız';

  @override
  String get serverAddress => 'Sunucu adresi';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String signedInAs(Object email) {
    return '$email olarak giriş yapıldı';
  }

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountBody =>
      'Bu işlem hesabınızı ve sunucudaki eşitlenmiş verilerinizi kalıcı olarak siler. Bu cihazdaki veriler korunur.';

  @override
  String get changePassword => 'Şifreyi değiştir';

  @override
  String get currentPassword => 'Mevcut şifre';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get passwordRule => 'En az 8 karakter';

  @override
  String get passwordChanged => 'Şifre değiştirildi';

  @override
  String get accountDeleted => 'Hesap silindi';

  @override
  String get errInvalidCredentials => 'E-posta veya şifre hatalı';

  @override
  String get errEmailTaken => 'Bu e-postayla bir hesap zaten var';

  @override
  String get errWeakPassword => 'Şifre en az 8 karakter olmalı';

  @override
  String get errInvalidEmail => 'Geçerli bir e-posta girin';

  @override
  String get errRegistrationClosed => 'Bu sunucuda yeni kayıt kapalı';

  @override
  String get errTooMany => 'Çok fazla deneme — bir dakika sonra tekrar deneyin';

  @override
  String get errNetwork =>
      'Sunucuya ulaşılamıyor. Adresi ve bağlantınızı kontrol edin.';

  @override
  String get existingDataTitle => 'Bu hesapta zaten veri var';

  @override
  String get existingDataBody => 'Bu cihazdaki veriler ne olsun?';

  @override
  String get useAccountData =>
      'Hesap verilerini kullan (bu cihazdakileri değiştir)';

  @override
  String get mergeData => 'İkisini birleştir';

  @override
  String get syncOffline => 'Çevrimdışı — değişiklikler sonra eşitlenecek';

  @override
  String get sessionExpired => 'Oturum sona erdi — lütfen tekrar giriş yapın';

  @override
  String get signInToShare =>
      'Takvim paylaşmak ve cihazlarınızı eşitlemek için giriş yapın';

  @override
  String get privacyNote =>
      'Verileriniz kendi sunucunuzda saklanır; asla satılmaz veya paylaşılmaz.';

  @override
  String get inviteByEmailHint =>
      'Üyeler bu e-postayla giriş yaptıklarında takvimi görür';

  @override
  String get startWithSamples => 'Örnek verilerle başla';

  @override
  String get startWithSamplesBody =>
      'Keşfetmek için hazır bir hafta. Sonra Ayarlar\'dan temizleyebilirsiniz.';

  @override
  String get clearAllData => 'Tüm verilerimi sil';

  @override
  String get clearAllDataBody =>
      'Bu cihazdaki ve giriş yaptıysanız diğer cihazlarınızdaki tüm etkinlik, görev, hedef, alışkanlık ve günlük kayıtlarını siler.';
}
