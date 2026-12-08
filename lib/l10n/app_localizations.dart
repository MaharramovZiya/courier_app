import 'package:flutter/material.dart';

import '../models/delivery_order.dart';
import '../providers/delivery_provider.dart';

/// Type-safe EN / AZ localizations for `courier_app`.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('az')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final instance = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    return instance ?? const AppLocalizations(Locale('en'));
  }

  bool get isAz => locale.languageCode == 'az';

  String get appTitle => isAz ? 'Kuryer İzləmə' : 'Courier Tracker';
  String get switchLanguageTooltip =>
      isAz ? 'Dili dəyiş (EN / AZ)' : 'Switch language (EN / AZ)';
  String get languageCodeLabel => isAz ? 'AZ' : 'EN';

  // AppBar & Menu
  String get operationalSummary =>
      isAz ? 'Əməliyyat Hesabatı' : 'Operational Summary';
  String get refresh => isAz ? 'Yenilə' : 'Refresh';
  String get moreOptions => isAz ? 'Digər seçimlər' : 'More options';
  String get resetDemoData =>
      isAz ? 'Demo Məlumatları Sıfırla' : 'Reset Demo Data';
  String get simulateNetworkError =>
      isAz ? 'Şəbəkə Xətasını Simulyasiya Et' : 'Simulate Network Error';
  String get newDelivery => isAz ? 'Yeni Çatdırılma' : 'New Delivery';

  // Summary Counters
  String get totalLabel => isAz ? 'Cəmi' : 'Total';
  String get activeLabel => isAz ? 'Aktiv' : 'Active';
  String get deliveredLabel => isAz ? 'Çatdırılıb' : 'Delivered';

  // Search, Filters & Sort
  String get searchHint => isAz
      ? 'İzləmə kodu və ya alıcı adı ilə axtar...'
      : 'Search by tracking code or recipient...';
  String get clearSearch => isAz ? 'Axtarışı təmizlə' : 'Clear search';
  String get sortDeliveries =>
      isAz ? 'Çatdırılmaları sırala' : 'Sort deliveries';
  String get clearFilters => isAz ? 'Filtrləri təmizlə' : 'Clear filters';

  String statusLabel(DeliveryStatus status) {
    if (!isAz) return status.label;
    switch (status) {
      case DeliveryStatus.pending:
        return 'Gözləyir';
      case DeliveryStatus.pickedUp:
        return 'Götürülüb';
      case DeliveryStatus.onTheWay:
        return 'Yoldadır';
      case DeliveryStatus.delivered:
        return 'Çatdırılıb';
    }
  }

  String? nextActionLabel(DeliveryStatus status) {
    if (!isAz) return status.nextActionLabel;
    switch (status) {
      case DeliveryStatus.pending:
        return 'Götürüldü kimi işarələ';
      case DeliveryStatus.pickedUp:
        return 'Çatdırılmaya başla (Yoldadır)';
      case DeliveryStatus.onTheWay:
        return 'Çatdırıldı kimi işarələ';
      case DeliveryStatus.delivered:
        return null;
    }
  }

  String quickNextLabel(DeliveryStatus nextStatus) => isAz
      ? 'Növbəti: ${statusLabel(nextStatus)}'
      : 'Next: ${nextStatus.label}';

  String filterLabel(DeliveryFilter filter) {
    if (!isAz) return filter.label;
    switch (filter) {
      case DeliveryFilter.all:
        return 'Hamısı';
      case DeliveryFilter.active:
        return 'Aktiv';
      case DeliveryFilter.delivered:
        return 'Çatdırılıb';
      case DeliveryFilter.highFee:
        return 'Yüksək Ödəniş (\$5+)';
    }
  }

  String sortLabel(DeliverySortOption option) {
    if (!isAz) return option.label;
    switch (option) {
      case DeliverySortOption.newestFirst:
        return 'Ən Yenilər';
      case DeliverySortOption.highestFee:
        return 'Ən Yüksək Ödəniş';
      case DeliverySortOption.statusPriority:
        return 'Status Sırası';
    }
  }

  // States
  String get loadingDeliveries =>
      isAz ? 'Çatdırılmalar yüklənir...' : 'Loading deliveries...';
  String get somethingWentWrong =>
      isAz ? 'Xəta baş verdi' : 'Something went wrong';
  String get retry => isAz ? 'Yenidən cəhd et' : 'Retry';
  String get noMatchingDeliveries =>
      isAz ? 'Uyğun çatdırılma tapılmadı' : 'No matching deliveries';
  String get noDeliveriesYet =>
      isAz ? 'Hələ çatdırılma yoxdur' : 'No deliveries yet';
  String get adjustFiltersSubtitle => isAz
      ? 'Axtarış mətnini və ya status filtrini dəyişin.'
      : 'Try adjusting your search query or status filter.';
  String get createFirstOrderSubtitle => isAz
      ? 'İlk sifarişi yaratmaq üçün "Yeni Çatdırılma" düyməsinə toxunun.'
      : 'Tap "New Delivery" below to create your first order.';

  // Dialogs & SnackBars
  String get cancel => isAz ? 'Ləğv et' : 'Cancel';
  String get save => isAz ? 'Yadda saxla' : 'Save';
  String get reset => isAz ? 'Sıfırla' : 'Reset';
  String get delete => isAz ? 'Sil' : 'Delete';
  String get close => isAz ? 'Bağla' : 'Close';
  String get resetDemoTitle =>
      isAz ? 'Demo Məlumatlar Sıfırlansın?' : 'Reset Demo Data?';
  String get resetDemoBody => isAz
      ? 'Yadda saxlanılmış çatdırılmalar ilkin demo sifarişlərlə əvəzlənəcək.'
      : 'This will replace your locally saved deliveries with the original demo orders.';
  String get demoRestored =>
      isAz ? 'Demo çatdırılmalar bərpa edildi.' : 'Demo deliveries restored.';
  String get demoResetFailed => isAz
      ? 'Demo məlumatları sıfırlamaq olmadı.'
      : 'Failed to reset demo data.';
  String createdDelivery(String code) =>
      isAz ? '$code çatdırılması yaradıldı.' : 'Created delivery $code.';
  String orderMovedTo(String code, DeliveryStatus next) => isAz
      ? '$code sifarişi "${statusLabel(next)}" statusuna keçirildi.'
      : 'Order $code moved to ${next.label}.';
  String orderUpdatedTo(String code, DeliveryStatus next) => isAz
      ? '$code sifarişi "${statusLabel(next)}" olaraq yeniləndi.'
      : 'Order $code updated to ${next.label}.';
  String get statusUpdateFailed => isAz
      ? 'Çatdırılma statusunu yeniləmək olmadı.'
      : 'Could not update delivery status.';
  String copiedToClipboard(String label) =>
      isAz ? '$label buferə kopyalandı.' : '$label copied to clipboard.';
  String importedOrdersCount(int count) => isAz
      ? '$count sifariş JSON ehtiyat nüsxəsindən bərpa edildi.'
      : 'Restored $count deliveries from JSON backup.';

  // Detail Screen
  String get deliveryDetails =>
      isAz ? 'Çatdırılma Təfərrüatları' : 'Delivery Details';
  String get orderNotFound =>
      isAz ? 'Çatdırılma sifarişi tapılmadı.' : 'Delivery order not found.';
  String get currentStatus => isAz ? 'Cari Status' : 'Current Status';
  String get activityHistory =>
      isAz ? 'Əməliyyat Tarixçəsi' : 'Activity History';
  String get deliveryNotes => isAz ? 'Çatdırılma Qeydləri' : 'Delivery Notes';
  String get edit => isAz ? 'Redaktə et' : 'Edit';
  String get addNote => isAz ? 'Qeyd əlavə et' : 'Add Note';
  String get noNotesPlaceholder => isAz
      ? 'Xüsusi təlimat yoxdur (məs. qapı kodu, çatanda zəng et).'
      : 'No special instructions yet (e.g., gate code, call on arrival).';
  String get notesSaved =>
      isAz ? 'Çatdırılma qeydləri yadda saxlanıldı.' : 'Delivery notes saved.';
  String get notesSaveFailed => isAz
      ? 'Çatdırılma qeydlərini yeniləmək olmadı.'
      : 'Could not update delivery notes.';
  String get orderInformation =>
      isAz ? 'Sifariş Məlumatları' : 'Order Information';
  String get trackingCode => isAz ? 'İzləmə Kodu' : 'Tracking Code';
  String get recipient => isAz ? 'Alıcı' : 'Recipient';
  String get deliveryAddress => isAz ? 'Çatdırılma Ünvanı' : 'Delivery Address';
  String get estimatedTime => isAz ? 'Təxmini Vaxt' : 'Estimated Time';
  String get deliveryFee => isAz ? 'Çatdırılma Ödənişi' : 'Delivery Fee';
  String get createdAt => isAz ? 'Yaradılma Tarixi' : 'Created At';
  String get lastUpdated => isAz ? 'Son Yenilənmə' : 'Last Updated';
  String get updating => isAz ? 'Yenilənir...' : 'Updating...';
  String get deliveryCompleted =>
      isAz ? 'Bu çatdırılma tamamlanıb.' : 'This delivery has been completed.';
  String get duplicateDelivery =>
      isAz ? 'Sifarişi dublikat et' : 'Duplicate delivery';
  String duplicatedAs(String code) =>
      isAz ? '$code kimi dublikat edildi.' : 'Duplicated as $code.';
  String get duplicateFailed => isAz
      ? 'Çatdırılma sifarişini dublikat etmək olmadı.'
      : 'Could not duplicate delivery order.';
  String get deleteDelivery => isAz ? 'Çatdırılmanı sil' : 'Delete delivery';
  String get deleteDeliveryTitle =>
      isAz ? 'Çatdırılma Silinsin?' : 'Delete Delivery?';
  String deleteDeliveryBody(String code, String recipient) => isAz
      ? '$recipient üçün $code sifarişini silmək istədiyinizə əminsiniz?'
      : 'Are you sure you want to remove $code for $recipient?';
  String deletedDelivery(String code) =>
      isAz ? '$code çatdırılması silindi.' : 'Deleted delivery $code.';
  String get deleteFailed => isAz
      ? 'Çatdırılma sifarişini silmək olmadı.'
      : 'Could not delete delivery order.';

  // New Delivery Form
  String get recipientNameLabel => isAz ? 'Alıcı Adı' : 'Recipient Name';
  String get deliveryAddressLabel =>
      isAz ? 'Çatdırılma Ünvanı' : 'Delivery Address';
  String get estimatedDeliveryTimeLabel =>
      isAz ? 'Təxmini Çatdırılma Vaxtı' : 'Estimated Delivery Time';
  String get deliveryFeeLabel =>
      isAz ? 'Çatdırılma Ödənişi (\$)' : 'Delivery Fee (\$)';
  String get deliveryNotesOptionalLabel =>
      isAz ? 'Çatdırılma Qeydləri (İstəyə bağlı)' : 'Delivery Notes (Optional)';
  String get createDelivery => isAz ? 'Çatdırılma Yarat' : 'Create Delivery';
  String get creating => isAz ? 'Yaradılır...' : 'Creating...';
  String get recipientRequired =>
      isAz ? 'Alıcı adı tələb olunur.' : 'Recipient name is required.';
  String get minTwoChars =>
      isAz ? 'Ən azı 2 simvol daxil edin.' : 'Enter at least 2 characters.';
  String get addressRequired => isAz
      ? 'Çatdırılma ünvanı tələb olunur.'
      : 'Delivery address is required.';
  String get feeRequired =>
      isAz ? 'Çatdırılma ödənişi tələb olunur.' : 'Delivery fee is required.';
  String get feePositiveError => isAz
      ? '0-dan böyük düzgün məbləğ daxil edin.'
      : 'Enter a valid amount greater than 0.';

  // Summary & Backup/Restore
  String get totalFees => isAz ? 'Ümumi Ödəniş' : 'Total Fees';
  String get averageFee => isAz ? 'Orta Ödəniş' : 'Average Fee';
  String get statusBreakdown => isAz ? 'Status Paylanması' : 'Status Breakdown';
  String get exportAndBackup =>
      isAz ? 'İxrac və Ehtiyat Nüsxə' : 'Export & Backup';
  String get copyReport => isAz ? 'Hesabatı Kopyala' : 'Copy Report';
  String get copyCsv => isAz ? 'CSV Kopyala' : 'Copy CSV';
  String get copyJson => isAz ? 'JSON Kopyala' : 'Copy JSON';
  String get restoreJson => isAz ? 'JSON Bərpa Et' : 'Restore JSON';
  String get restoreJsonTitle =>
      isAz ? 'JSON Ehtiyat Nüsxəsindən Bərpa' : 'Restore from JSON Backup';
  String get restoreJsonHint => isAz
      ? 'Export edilmiş JSON mətnini bura yapışdırın...'
      : 'Paste exported JSON backup payload here...';
  String get restoreAction => isAz ? 'Bərpa Et' : 'Restore';
  String get pasteFromClipboard =>
      isAz ? 'Buferdən Yapışdır' : 'Paste Clipboard';
  String get summaryReportLabel => isAz ? 'Hesabat' : 'Summary report';
  String get csvExportLabel => isAz ? 'CSV ixracı' : 'CSV export';
  String get jsonBackupLabel => isAz ? 'JSON ehtiyat nüsxəsi' : 'JSON backup';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'az';

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
