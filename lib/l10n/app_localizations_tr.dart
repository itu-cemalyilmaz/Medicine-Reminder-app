// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'İlaç Hatırlatıcı';

  @override
  String get medicineListTitle => 'İlaçlarım';

  @override
  String get addMedicineTitle => 'İlaç Ekle';

  @override
  String get editMedicineTitle => 'İlaç Düzenle';

  @override
  String get addMedicineTooltip => 'İlaç Ekle';

  @override
  String get historyTooltip => 'Geçmiş / İstatistik';

  @override
  String get emptyMedicineList =>
      'Henüz ilaç eklenmedi. İlk hatırlatmayı eklemek için \"+\" düğmesini kullanın.';

  @override
  String get deleteMedicineTitle => 'İlacı Sil';

  @override
  String deleteMedicineMessage(Object name) {
    return '\"$name\" silinsin mi? Tüm hatırlatmalar iptal edilecek.';
  }

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String deletedMedicineMessage(Object name) {
    return '$name silindi.';
  }

  @override
  String get startDatePickerHelp => 'Başlangıç Tarihi';

  @override
  String get endDatePickerHelp => 'Bitiş Tarihi';

  @override
  String get select => 'Seç';

  @override
  String get timePickerHelp => 'Saat Seç';

  @override
  String get errorEndBeforeStart => 'Bitiş tarihi başlangıçtan önce olamaz.';

  @override
  String get errorNoTimes => 'En az bir hatırlatma saati ekleyin.';

  @override
  String get errorNoDays => 'En az bir gün seçmelisiniz.';

  @override
  String get medicineNameLabel => 'İlaç adı';

  @override
  String get requiredField => 'Gerekli';

  @override
  String get doseLabel => 'Doz';

  @override
  String get notesLabel => 'Not (opsiyonel)';

  @override
  String get startLabel => 'Başlangıç';

  @override
  String get endLabel => 'Bitiş';

  @override
  String get reminderTimes => 'Hatırlatma Saatleri';

  @override
  String get editTime => 'Saati düzenle';

  @override
  String get remove => 'Sil';

  @override
  String get addTime => 'Saat ekle';

  @override
  String get days => 'Günler';

  @override
  String get weekdaysPreset => 'Hafta içi';

  @override
  String get weekendPreset => 'Hafta sonu';

  @override
  String get allDaysPreset => 'Tümü';

  @override
  String get save => 'Kaydet';

  @override
  String get historyTitle => 'Geçmiş / İstatistik';

  @override
  String get last7Days => 'Son 7 Gün';

  @override
  String get statsTaken => 'Aldım';

  @override
  String get statsMissed => 'Kaçırdım';

  @override
  String get statsSnoozed => 'Ertele';

  @override
  String get noLogs => 'Kayıt bulunamadı.';

  @override
  String plannedAt(Object time) {
    return 'Planlanan: $time';
  }

  @override
  String takenAt(Object time) {
    return 'Alınan: $time';
  }

  @override
  String get statusTaken => 'Alındı';

  @override
  String get statusMissed => 'Kaçırıldı';

  @override
  String get statusSnoozed => 'Ertele';

  @override
  String get permissionRationale =>
      'İlaç hatırlatmaları gönderebilmemiz için bildirim izni verin.';

  @override
  String get notificationsGranted => 'Bildirimler etkin.';

  @override
  String get notificationsDenied =>
      'Bildirimler kapalı. Ayarlardan etkinleştirebilirsiniz.';

  @override
  String get notificationActionTaken => 'Aldım';

  @override
  String get notificationActionSnooze => 'Ertele';

  @override
  String get notificationActionSkip => 'Atla';

  @override
  String get languageTooltip => 'Dili değiştir';

  @override
  String get themeTooltip => 'Tema değiştir';

  @override
  String get languageSystemOption => 'Sistem varsayılanı';

  @override
  String get languageTurkishOption => 'Türkçe';

  @override
  String get languageEnglishOption => 'İngilizce';

  @override
  String get weekdayShortMonday => 'Pzt';

  @override
  String get weekdayShortTuesday => 'Sal';

  @override
  String get weekdayShortWednesday => 'Çar';

  @override
  String get weekdayShortThursday => 'Per';

  @override
  String get weekdayShortFriday => 'Cum';

  @override
  String get weekdayShortSaturday => 'Cts';

  @override
  String get weekdayShortSunday => 'Paz';

  @override
  String get aiSuggestionsTitle => 'Yapay zeka önerileri';

  @override
  String get aiSuggestionsPreview =>
      'API anahtarınız bağlanana kadar her ilaç için iki cümlelik yer tutucuları inceleyin.';

  @override
  String get aiSuggestionsEmptyState =>
      'Her ilaç için iki cümlelik yapay zeka özetlerini açmak için ilaç ekleyin.';

  @override
  String get aiSuggestionsViewButton => 'Yapay zeka özetlerini aç';

  @override
  String get aiSuggestionsConnectCta =>
      'Bu iki satırı prospektüs içgörüleriyle doldurmak için yapay zeka API\'nizi bağlayın.';

  @override
  String get aiSuggestionsError =>
      'Yapay zeka servisine ulaşılamadı. Lütfen kısa süre sonra yeniden deneyin.';

  @override
  String get aiSuggestionsRetry => 'Tekrar dene';

  @override
  String get timingBucketMorning => 'Sabah';

  @override
  String get timingBucketMidday => 'Öğle';

  @override
  String get timingBucketEvening => 'Akşam';

  @override
  String get timingBucketLateNight => 'Gece';

  @override
  String get overviewAdherenceLabel => 'uyum';

  @override
  String get overviewTherapySnapshot => 'Tedavi özeti';

  @override
  String overviewMomentumMessage(Object current, Object best) {
    return 'İvmeyi koruyun. Seri $current gün \\u2022 En iyi $best gün';
  }

  @override
  String get historyKpiAdherenceLabel => 'Uyum oranı';

  @override
  String get historyKpiAdherenceTrendSteady => '+ stabil';

  @override
  String get historyKpiAdherenceTrendImprove => '+ iyileştirilmeli';

  @override
  String get historyKpiStreakLabel => 'Aktif seri';

  @override
  String get historyKpiStreakStart => 'bugün başlayın';

  @override
  String historyKpiStreakBest(Object days) {
    return 'en iyi $days gün';
  }

  @override
  String get historyKpiOnTimeLabel => 'Zamanında dozlar';

  @override
  String get historyKpiOnTimeUpToDate => 'güncel';

  @override
  String historyKpiOnTimePending(Object doses) {
    return '$doses bekleyen doz';
  }

  @override
  String get historyTrendTitle => 'Haftalık uyum eğilimi';

  @override
  String get historyTrendEmpty =>
      'Birkaç günlük kayıt sonrası grafikler burada gözükecek.';

  @override
  String get historyTimingTitle => 'Zamanlama desenleri';

  @override
  String get historyTimingEmpty =>
      'Kayıt geldikçe günün en yoğun bölümlerini öne çıkaracağız.';

  @override
  String get historyInsightsEmpty =>
      'Takip verisi geldikçe içgörüler açılacak.';

  @override
  String get historyInsightsTitle => 'Etkileşimli içgörüler';

  @override
  String get historyTimelineTitle => 'Güncel zaman çizelgesi';

  @override
  String get historyInsightConsistencyTitle => 'Tutarlılık';

  @override
  String historyInsightConsistencyHigh(Object day) {
    return 'Kayalar kadar sağlam! Haftanın yıldızı $day oldu—o rutini diğer günlere taşıyın.';
  }

  @override
  String historyInsightConsistencyLow(Object percentage) {
    return 'Küçük dokunuşlar uyumu yükseltir. Hatırlatmaları günlük bir alışkanlığa bağlayarak $percentage% üzerine çıkartın.';
  }

  @override
  String get historyInsightTimingTitle => 'Zaman odağı';

  @override
  String get historyInsightTimingEmpty =>
      'Ritminizi öğrendiğimizde en sakin dilimi vurgulayacağız.';

  @override
  String historyInsightTimingTip(Object window) {
    return '$window dozların çoğunu ağırlıyor—o enerjiyle yeni ilaçları yakına istifleyin.';
  }

  @override
  String get historyInsightSnoozeTitle => 'Erteleme takibi';

  @override
  String get historyInsightSnoozeLow =>
      'Ertelemeler düşük. Hatırlatmaları çalmadan önce kullanmaya devam edin.';

  @override
  String get historyInsightSnoozeHigh =>
      'Ertelemeler artıyor—hatırlatmaları biraz öne çekmeyi veya alarmla eşleştirmeyi düşünün.';

  @override
  String get historyInsightOpportunityTitle => 'Fırsat';

  @override
  String historyInsightOpportunityTip(Object day) {
    return 'En düçük ivme $day günü yaşandı. Oraya hafif bir hatırlatma veya destek planlayın.';
  }

  @override
  String get sideEffectsTitle => 'Yan Etkiler';

  @override
  String get logNewSideEffect => 'Yan Etki Ekle';

  @override
  String get noSideEffects => 'Henüz yan etki kaydedilmedi.';

  @override
  String get sideEffectLogged => 'Yan etki kaydedildi.';

  @override
  String get logSideEffectTitle => 'Yan Etki Ekle';

  @override
  String get sideEffectDescription => 'Açıklama';

  @override
  String get sideEffectDescriptionHint => 'Örn. Baş ağrısı, Mide bulantısı';

  @override
  String get severityLabel => 'Şiddet';

  @override
  String get severityScale => '1 (Hafif) - 5 (Şiddetli)';

  @override
  String get conditionPregnancy => 'Hamilelik';

  @override
  String get conditionHighBloodPressure => 'Yüksek Tansiyon';

  @override
  String get conditionDiabetes => 'Diyabet';

  @override
  String get conditionHeartDisease => 'Kalp Hastalığı';

  @override
  String get conditionKidneyDisease => 'Böbrek Hastalığı';

  @override
  String get conditionLiverDisease => 'Karaciğer Hastalığı';

  @override
  String get conditionAsthma => 'Astım';

  @override
  String get conditionStroke => 'İnme Geçmişi';

  @override
  String get conditionSeizureDisorder => 'Nöbet Bozukluğu';

  @override
  String get conditionImmuneDeficiency => 'Bağışıklık Yetmezliği';

  @override
  String get conditionUlcer => 'Mide Ülseri';

  @override
  String get conditionThyroidDisorder => 'Tiroid Bozukluğu';

  @override
  String get healthProfileTitle => 'Sağlık Profili';

  @override
  String get healthProfileDescription =>
      'Güvenlik kontrollerini iyileştirmek için kronik durumları seçin.';

  @override
  String get healthProfileUpdated => 'Sağlık profili güncellendi.';

  @override
  String get safetyAndHealth => 'Güvenlik ve Sağlık';

  @override
  String get sideEffects => 'Yan Etkiler';

  @override
  String get healthProfile => 'Sağlık Profili';

  @override
  String get safetyWarningTitle => 'Güvenlik Uyarısı';

  @override
  String get safetyIssuesDetected => 'Tespit Edilen Sorunlar:';

  @override
  String get safetyProceedQuestion => 'Devam etmek istiyor musunuz?';

  @override
  String get proceedAnyway => 'Yine de Devam Et';

  @override
  String get aiSuggestionsNoInfo => 'Şu anda bilgi mevcut değil.';

  @override
  String get settingsProfileSection => 'Profil Bölümü';

  @override
  String get settingsNameLabel => 'Adınız';

  @override
  String get settingsAgeLabel => 'Yaşınız';

  @override
  String get settingsStockWarningSection => 'Stok Uyarı Sınırı';

  @override
  String get settingsStockWarningTitle => 'Stok Uyarı Sınırı';

  @override
  String get settingsStockWarningDesc =>
      'İlaç adedi şu değerin altına düşünce uyar:';

  @override
  String settingsCriticalMedicinesCount(Object count) {
    return 'Mevcut kritik ilaç sayısı: $count';
  }

  @override
  String get settingsCriticalMedicinesList => 'Kritik İlaçlar Listesi';

  @override
  String get settingsCriticalStockWarning => 'Kritik Stok Uyarısı';

  @override
  String settingsMedicinesLeft(Object name, Object count) {
    return '$name — $count adet kaldı';
  }

  @override
  String get settingsAppearanceSection => 'Görünüm';

  @override
  String get settingsAppearanceTitle => 'Görünüm';

  @override
  String get settingsRefreshReminders => 'Hatırlatıcıları Yenile';

  @override
  String get settingsRefreshRemindersDesc => 'Tüm bildirimleri yeniden planla';

  @override
  String get settingsRemindersRefreshed => 'Hatırlatıcılar yenilendi ✓';

  @override
  String get mapSearchButton => 'Eczane Bul';

  @override
  String get mapSearchTooltip => 'En yakın eczaneleri bul';

  @override
  String get mapSearching => 'Eczaneler aranıyor...';

  @override
  String get mapSearchPrompt => 'Yakını bul → Eczane Bul\'a bas';

  @override
  String get mapNotFound => 'Eczane bulunamadı';

  @override
  String mapFound(Object count) {
    return '$count eczane bulundu';
  }

  @override
  String mapError(Object error) {
    return 'Eczaneler yüklenemedi: $error';
  }

  @override
  String get mapAppOpenError => 'Harita uygulaması açılamadı';

  @override
  String get mapPermissionDenied =>
      'Konum izni verilmedi. Ayarlardan izin ver.';

  @override
  String get mapLocationButton => 'Konumuma Git';

  @override
  String get mapRetryButton => 'Tekrar Dene';

  @override
  String get mapDirectionsButton => 'Yol Tarifi';

  @override
  String medicineListHeader(Object count) {
    return '$count ilaç takip ediliyor';
  }

  @override
  String get medicineListEmptyTitle => 'İlaç Kaydınız Yok';

  @override
  String get medicineListEmptyDesc =>
      'İlk ilacınızı ekleyerek takibe başlayın.';

  @override
  String get medicineListAddFirst => 'İlk İlacı Ekle';

  @override
  String get settingsLanguageSection => 'Dil';

  @override
  String get settingsNotificationsSection => 'Bildirimler';

  @override
  String get bottomNavMedicine => 'İlaç Dolabım';

  @override
  String get bottomNavMap => 'Eczane Haritası';

  @override
  String get bottomNavSettings => 'Ayarlar';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSaved => 'Profil kaydedildi ✓';

  @override
  String get takeTodayDose => 'Bugünkü Dozu Al';

  @override
  String get outOfStock => 'Stok Tükendi';

  @override
  String get totalQuantityLabel => 'Toplam Adet (isteğe bağlı)';

  @override
  String get totalQuantityHint => 'Boş bırakırsanız stok takibi yapılmaz';

  @override
  String get invalidNumberError => 'Geçerli bir sayı girin';

  @override
  String get dutyPharmacy => 'Nöbetçi Eczane';

  @override
  String get apiTimeoutError => 'API zaman aşımına uğradı. (15s)';

  @override
  String get apiFailureError => 'API başarısız yanıt döndü.';
}
