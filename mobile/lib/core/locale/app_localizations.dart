import 'locale_provider.dart';

/// Simple localization helper.
/// Usage: `S.of(context).settings` or `S.current.settings`
class S {
  S._();

  static String get _lang => localeProvider.languageCode;

  static String _t(String en, String vi) => _lang == 'vi' ? vi : en;

  // ── General / Navigation ──
  static String get appName => "It's in Hà Nội";
  static String get home => _t('Home', 'Trang chủ');
  static String get events => _t('Events', 'Sự kiện');
  static String get offers => _t('Offers', 'Ưu đãi');
  static String get directory => _t('Directory', 'Danh mục');
  static String get settings => _t('Settings', 'Cài đặt');
  static String get seeAll => _t('See all', 'Xem tất cả');
  static String get search => _t('Search...', 'Tìm kiếm...');

  // ── Home Page ──
  static String get morningGreeting => _t('Good morning', 'Chào buổi sáng');
  static String get afternoonGreeting => _t('Good afternoon', 'Chào buổi chiều');
  static String get eveningGreeting => _t('Good evening', 'Chào buổi tối');
  static String get heroSubtitle => _t(
    'Everything in Hanoi,\nright at your fingertips.',
    'Tất cả mọi thứ tại Hà Nội,\nngay trong tay bạn.',
  );
  static String get upcomingEvents => _t('Upcoming Events', 'Sự kiện sắp tới');
  static String get transport => _t('Transport', 'Di chuyển');
  static String get perKm => _t('Per km', 'Theo km');

  // ── Featured Section (time-aware) ──
  static String get featuredNight => _t('Hanoi by Night', 'Về đêm tại Hà Nội');
  static String get featuredEvening => _t('Where to go tonight?', 'Tối nay đi đâu?');
  static String get featuredDay => _t('Explore Hanoi', 'Khám phá Hà Nội');

  // ── Quick Links ──
  static String get quickEvents => _t('Events', 'Sự kiện');
  static String get quickOffers => _t('Offers', 'Ưu đãi');
  static String get quickDirectory => _t('Directory', 'Danh mục');

  // ── Settings Page ──
  static String get language => _t('Language', 'Ngôn ngữ');
  static String get appearance => _t('Appearance', 'Giao diện');
  static String get darkMode => _t('Dark mode', 'Chế độ tối');
  static String get darkModeDesc => _t('Dark theme for the app', 'Giao diện tối cho ứng dụng');
  static String get notifications => _t('Notifications', 'Thông báo');
  static String get pushNotifications => _t('Push notifications', 'Thông báo đẩy');
  static String get pushNotificationsDesc => _t('Get notified about events and offers', 'Nhận thông báo sự kiện, ưu đãi mới');
  static String get data => _t('Data', 'Dữ liệu');
  static String get saved => _t('Saved', 'Đã lưu');
  static String get savedDesc => _t('Saved events, offers and places', 'Sự kiện, ưu đãi, địa điểm đã lưu');
  static String get info => _t('Info', 'Thông tin');
  static String get version => _t('Version', 'Phiên bản');
  static String get aboutApp => _t('About the app', 'Về ứng dụng');
  static String get aboutDescription => _t(
    'City guide app for exploring Hanoi — the thousand-year capital.',
    'Ứng dụng hướng dẫn du lịch và khám phá Hà Nội — thành phố ngàn năm văn hiến.',
  );
  static String get guest => _t('Guest', 'Khách');
  static String get loginToSync => _t('Log in to save & sync data', 'Đăng nhập để lưu & đồng bộ dữ liệu');
  static String get login => _t('Log in', 'Đăng nhập');
  static String get logout => _t('Log out', 'Đăng xuất');
  static String get user => _t('User', 'Người dùng');
  static String savedCount(int n) => _t('$n items saved', '$n mục đã lưu');

  // ── Auth ──
  static String get email => _t('Email', 'Email');
  static String get password => _t('Password', 'Mật khẩu');
  static String get name => _t('Name', 'Tên');
  static String get register => _t('Register', 'Đăng ký');
  static String get noAccount => _t("Don't have an account? Register", 'Chưa có tài khoản? Đăng ký');
  static String get hasAccount => _t('Already have an account? Log in', 'Đã có tài khoản? Đăng nhập');

  // ── Error ──
  static String get loadError => _t('Could not load data.\nPlease try again.', 'Không thể tải dữ liệu.\nVui lòng thử lại.');
  static String get retry => _t('Retry', 'Thử lại');
  static String get noResults => _t('No results found', 'Không tìm thấy kết quả');

  // ── Directory ──
  static String get all => _t('All', 'Tất cả');
  static String get similarPlaces => _t('Similar Places', 'Địa điểm tương tự');
  static String get hours => _t('Hours', 'Giờ mở cửa');
  static String get photos => _t('Photos', 'Hình ảnh');
  static String get call => _t('Call', 'Gọi');
  static String get getDirections => _t('Get Directions', 'Chỉ đường');

  // ── Offers ──
  static String get promoCode => _t('Promo Code', 'Mã khuyến mãi');
  static String get tapToCopy => _t('Tap to copy', 'Nhấn để sao chép');
  static String get copied => _t('Copied!', 'Đã sao chép!');
  static String get expired => _t('Expired', 'Hết hạn');
  static String daysLeft(int n) => _t('$n days left', 'Còn $n ngày');
  static String get validUntil => _t('Valid until', 'Có hiệu lực đến');

  // ── Events Detail ──
  static String get free => _t('Free', 'Miễn phí');
  static String get sourceLabel => _t('Source', 'Nguồn');

  // ── Saved ──
  static String get savedEvents => _t('Events', 'Sự kiện');
  static String get savedOffers => _t('Offers', 'Ưu đãi');
  static String get savedPlaces => _t('Places', 'Địa điểm');
  static String get noSavedItems => _t('No saved items yet', 'Chưa có mục nào được lưu');

  // ── Weather suggestion helpers ──
  static String get stormWarning => _t(
    '⛈️ Storm outside — stay indoors and enjoy some egg coffee!',
    '⛈️ Giông bão ngoài trời — hãy ở trong nhà và thưởng thức cà phê trứng nhé!',
  );
}
