import { PrismaClient, ContentStatus } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  // Clean existing data first (idempotent seed)
  await prisma.directoryItem.deleteMany({});
  await prisma.event.deleteMany({});
  await prisma.offer.deleteMany({});

  // ── Parent categories ──
  const parentCategories = await Promise.all([
    prisma.category.upsert({
      where: { slug: 'di-chuyen' },
      update: {},
      create: { name: 'Transport', nameVi: 'Di chuyển', slug: 'di-chuyen', icon: '🚌' },
    }),
    prisma.category.upsert({
      where: { slug: 'giai-tri' },
      update: {},
      create: { name: 'Entertainment', nameVi: 'Giải trí', slug: 'giai-tri', icon: '🎭' },
    }),
    prisma.category.upsert({
      where: { slug: 'mua-sam' },
      update: {},
      create: { name: 'Shopping', nameVi: 'Mua sắm', slug: 'mua-sam', icon: '🛍️' },
    }),
    prisma.category.upsert({
      where: { slug: 'am-thuc' },
      update: {},
      create: { name: 'Food & Drink', nameVi: 'Đồ ăn & Đồ uống', slug: 'am-thuc', icon: '🍜' },
    }),
    prisma.category.upsert({
      where: { slug: 'tour' },
      update: {},
      create: { name: 'Tour', nameVi: 'Tour', slug: 'tour', icon: '🗺️' },
    }),
    prisma.category.upsert({
      where: { slug: 'dich-vu-khac' },
      update: {},
      create: { name: 'Other Services', nameVi: 'Dịch vụ khác', slug: 'dich-vu-khac', icon: '🔧' },
    }),
  ]);

  const [diChuyen, giaiTri, muaSam, amThuc, tour, dichVuKhac] = parentCategories;

  // ── Subcategories ──
  // Di chuyển
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'tram-bus' }, update: {}, create: { name: 'Bus Station', nameVi: 'Trạm bus', slug: 'tram-bus', icon: '🚏', parentId: diChuyen.id } }),
    prisma.category.upsert({ where: { slug: 'tram-sac' }, update: {}, create: { name: 'EV Charging', nameVi: 'Trạm sạc xe điện', slug: 'tram-sac', icon: '⚡', parentId: diChuyen.id } }),
    prisma.category.upsert({ where: { slug: 'bai-do-xe' }, update: {}, create: { name: 'Parking', nameVi: 'Bãi đỗ xe', slug: 'bai-do-xe', icon: '🅿️', parentId: diChuyen.id } }),
    prisma.category.upsert({ where: { slug: 'tau-dien' }, update: {}, create: { name: 'Metro', nameVi: 'Tàu điện', slug: 'tau-dien', icon: '🚇', parentId: diChuyen.id } }),
    prisma.category.upsert({ where: { slug: 'cho-thue-xe' }, update: {}, create: { name: 'Vehicle Rental', nameVi: 'Cho thuê xe', slug: 'cho-thue-xe', icon: '🛵', parentId: diChuyen.id } }),
  ]);

  // Giải trí
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'nha-hat' }, update: {}, create: { name: 'Theater', nameVi: 'Nhà hát', slug: 'nha-hat', icon: '🎭', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'rap-phim' }, update: {}, create: { name: 'Cinema', nameVi: 'Rạp phim', slug: 'rap-phim', icon: '🎬', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'phong-gym' }, update: {}, create: { name: 'Gym', nameVi: 'Phòng gym', slug: 'phong-gym', icon: '💪', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'khach-san' }, update: {}, create: { name: 'Hotel', nameVi: 'Khách sạn', slug: 'khach-san', icon: '🏨', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'cong-vien' }, update: {}, create: { name: 'Park', nameVi: 'Công viên', slug: 'cong-vien', icon: '🌳', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'club' }, update: {}, create: { name: 'Club', nameVi: 'Club', slug: 'club', icon: '🎵', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'san-van-dong' }, update: {}, create: { name: 'Stadium', nameVi: 'Sân vận động', slug: 'san-van-dong', icon: '🏟️', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'bao-tang' }, update: {}, create: { name: 'Museum', nameVi: 'Bảo tàng', slug: 'bao-tang', icon: '🏛️', parentId: giaiTri.id } }),
    prisma.category.upsert({ where: { slug: 'karaoke' }, update: {}, create: { name: 'Karaoke', nameVi: 'Karaoke', slug: 'karaoke', icon: '🎤', parentId: giaiTri.id } }),
  ]);

  // Mua sắm
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'trung-tam-thuong-mai' }, update: {}, create: { name: 'Shopping Mall', nameVi: 'Trung tâm thương mại', slug: 'trung-tam-thuong-mai', icon: '🏬', parentId: muaSam.id } }),
    prisma.category.upsert({ where: { slug: 'cho' }, update: {}, create: { name: 'Market', nameVi: 'Chợ', slug: 'cho', icon: '🏪', parentId: muaSam.id } }),
    prisma.category.upsert({ where: { slug: 'sieu-thi' }, update: {}, create: { name: 'Supermarket', nameVi: 'Siêu thị', slug: 'sieu-thi', icon: '🛒', parentId: muaSam.id } }),
    prisma.category.upsert({ where: { slug: 'cua-hang-tien-loi' }, update: {}, create: { name: 'Convenience Store', nameVi: 'Cửa hàng tiện lợi', slug: 'cua-hang-tien-loi', icon: '🏪', parentId: muaSam.id } }),
  ]);

  // Đồ ăn & Đồ uống
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'nha-hang' }, update: {}, create: { name: 'Restaurant', nameVi: 'Nhà hàng', slug: 'nha-hang', icon: '🍽️', parentId: amThuc.id } }),
    prisma.category.upsert({ where: { slug: 'quan-ca-phe' }, update: {}, create: { name: 'Coffee Shop', nameVi: 'Quán cà phê', slug: 'quan-ca-phe', icon: '☕', parentId: amThuc.id } }),
    prisma.category.upsert({ where: { slug: 'quan-an-duong-pho' }, update: {}, create: { name: 'Street Food', nameVi: 'Quán ăn đường phố', slug: 'quan-an-duong-pho', icon: '🥖', parentId: amThuc.id } }),
    prisma.category.upsert({ where: { slug: 'bar' }, update: {}, create: { name: 'Bar', nameVi: 'Bar', slug: 'bar', icon: '🍸', parentId: amThuc.id } }),
    prisma.category.upsert({ where: { slug: 'tra-sua' }, update: {}, create: { name: 'Bubble Tea', nameVi: 'Trà sữa', slug: 'tra-sua', icon: '🧋', parentId: amThuc.id } }),
    prisma.category.upsert({ where: { slug: 'tiem-banh' }, update: {}, create: { name: 'Bakery', nameVi: 'Tiệm bánh', slug: 'tiem-banh', icon: '🥐', parentId: amThuc.id } }),
  ]);

  // Tour
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'tour-trong-ngay' }, update: {}, create: { name: 'Day Tour', nameVi: 'Tour trong ngày', slug: 'tour-trong-ngay', icon: '🚶', parentId: tour.id } }),
    prisma.category.upsert({ where: { slug: 'tour-nhieu-ngay' }, update: {}, create: { name: 'Multi-day Tour', nameVi: 'Tour nhiều ngày', slug: 'tour-nhieu-ngay', icon: '🧳', parentId: tour.id } }),
    prisma.category.upsert({ where: { slug: 'tour-xe-dap' }, update: {}, create: { name: 'Cycling Tour', nameVi: 'Tour xe đạp', slug: 'tour-xe-dap', icon: '🚲', parentId: tour.id } }),
    prisma.category.upsert({ where: { slug: 'tour-am-thuc' }, update: {}, create: { name: 'Food Tour', nameVi: 'Tour ẩm thực', slug: 'tour-am-thuc', icon: '🍜', parentId: tour.id } }),
  ]);

  // Dịch vụ khác
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'benh-vien' }, update: {}, create: { name: 'Hospital', nameVi: 'Bệnh viện', slug: 'benh-vien', icon: '🏥', parentId: dichVuKhac.id } }),
    prisma.category.upsert({ where: { slug: 'nha-thuoc' }, update: {}, create: { name: 'Pharmacy', nameVi: 'Nhà thuốc', slug: 'nha-thuoc', icon: '💊', parentId: dichVuKhac.id } }),
    prisma.category.upsert({ where: { slug: 'atm' }, update: {}, create: { name: 'ATM', nameVi: 'ATM', slug: 'atm', icon: '🏧', parentId: dichVuKhac.id } }),
    prisma.category.upsert({ where: { slug: 'buu-dien' }, update: {}, create: { name: 'Post Office', nameVi: 'Bưu điện', slug: 'buu-dien', icon: '📮', parentId: dichVuKhac.id } }),
    prisma.category.upsert({ where: { slug: 'spa' }, update: {}, create: { name: 'Spa', nameVi: 'Spa', slug: 'spa', icon: '💆', parentId: dichVuKhac.id } }),
  ]);

  // Keep old categories for existing event/offer references
  await Promise.all([
    prisma.category.upsert({ where: { slug: 'van-hoa' }, update: {}, create: { name: 'Culture', nameVi: 'Văn hóa', slug: 'van-hoa', icon: '🎭' } }),
    prisma.category.upsert({ where: { slug: 'am-nhac' }, update: {}, create: { name: 'Music', nameVi: 'Âm nhạc', slug: 'am-nhac', icon: '🎵' } }),
    prisma.category.upsert({ where: { slug: 'the-thao' }, update: {}, create: { name: 'Sports', nameVi: 'Thể thao', slug: 'the-thao', icon: '⚽' } }),
    prisma.category.upsert({ where: { slug: 'nghe-thuat' }, update: {}, create: { name: 'Art', nameVi: 'Nghệ thuật', slug: 'nghe-thuat', icon: '🎨' } }),
  ]);

  const vanHoa = await prisma.category.findUnique({ where: { slug: 'van-hoa' } });
  const amNhac = await prisma.category.findUnique({ where: { slug: 'am-nhac' } });
  const theThao = await prisma.category.findUnique({ where: { slug: 'the-thao' } });
  const ngheThuat = await prisma.category.findUnique({ where: { slug: 'nghe-thuat' } });

  // Seed events
  const events = [
    {
      title: 'Hanoi Music Festival 2026',
      titleVi: 'Lễ hội Âm nhạc Hà Nội 2026',
      description:
        'Lễ hội âm nhạc quốc tế thường niên với sự tham gia của nhiều nghệ sĩ nổi tiếng trong và ngoài nước. Sân khấu ngoài trời tại Công viên Thống Nhất.',
      startDate: new Date('2026-05-15T18:00:00'),
      endDate: new Date('2026-05-17T23:00:00'),
      location: 'Công viên Thống Nhất',
      address: 'Đường Trần Nhân Tông, Hai Bà Trưng, Hà Nội',
      lat: 21.0143,
      lng: 105.8468,
      price: '200.000đ',
      source: 'hanoi.gov.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: amNhac!.id,
    },
    {
      title: 'Temple of Literature Heritage Exhibition',
      titleVi: 'Triển lãm Di sản Văn Miếu - Quốc Tử Giám',
      description:
        'Triển lãm trưng bày các hiện vật lịch sử và tư liệu quý về Văn Miếu - Quốc Tử Giám, trường đại học đầu tiên của Việt Nam.',
      startDate: new Date('2026-05-01T08:00:00'),
      endDate: new Date('2026-06-30T17:00:00'),
      location: 'Văn Miếu - Quốc Tử Giám',
      address: '58 Quốc Tử Giám, Đống Đa, Hà Nội',
      lat: 21.0285,
      lng: 105.8356,
      price: '30.000đ',
      source: 'vanmieu.gov.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: vanHoa!.id,
    },
    {
      title: 'Hanoi Marathon 2026',
      titleVi: 'Giải Marathon Hà Nội 2026',
      description:
        'Giải chạy marathon quốc tế qua các con phố cổ kính và danh lam thắng cảnh của Hà Nội. Các cự ly: 5km, 10km, 21km, 42km.',
      startDate: new Date('2026-06-07T05:00:00'),
      location: 'Quảng trường Ba Đình',
      address: 'Quảng trường Ba Đình, Ba Đình, Hà Nội',
      lat: 21.0369,
      lng: 105.8346,
      price: '500.000đ',
      source: 'hanoirun.com',
      status: ContentStatus.PUBLISHED,
      categoryId: theThao!.id,
    },
    {
      title: 'Old Quarter Street Food Festival',
      titleVi: 'Lễ hội Ẩm thực Phố cổ',
      description:
        'Lễ hội ẩm thực đường phố quy tụ hơn 50 gian hàng với các món ăn đặc trưng Hà Nội: phở, bún chả, bánh cuốn, chả cá Lã Vọng...',
      startDate: new Date('2026-05-20T10:00:00'),
      endDate: new Date('2026-05-22T22:00:00'),
      location: 'Phố đi bộ Hoàn Kiếm',
      address: 'Khu phố cổ, Hoàn Kiếm, Hà Nội',
      lat: 21.0340,
      lng: 105.8510,
      price: 'Free',
      source: 'hanoitourism.gov.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: amThuc.id,
    },
    {
      title: 'Contemporary Art Exhibition: Hanoi Reflections',
      titleVi: 'Triển lãm Nghệ thuật Đương đại: Phản chiếu Hà Nội',
      description:
        'Triển lãm tranh và sắp đặt nghệ thuật đương đại của các nghệ sĩ trẻ Hà Nội, phản ánh đời sống đô thị hiện đại.',
      startDate: new Date('2026-05-10T09:00:00'),
      endDate: new Date('2026-07-10T18:00:00'),
      location: 'Bảo tàng Mỹ thuật Việt Nam',
      address: '66 Nguyễn Thái Học, Ba Đình, Hà Nội',
      lat: 21.0288,
      lng: 105.8383,
      price: '40.000đ',
      source: 'vnfam.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: ngheThuat!.id,
    },
    {
      title: 'Hanoi Book Fair 2026',
      titleVi: 'Hội sách Hà Nội 2026',
      description:
        'Hội sách lớn nhất miền Bắc với hàng ngàn đầu sách từ các NXB hàng đầu. Giao lưu tác giả, ký tặng sách.',
      startDate: new Date('2026-06-15T08:00:00'),
      endDate: new Date('2026-06-22T21:00:00'),
      location: 'Hoàng thành Thăng Long',
      address: '19C Hoàng Diệu, Ba Đình, Hà Nội',
      lat: 21.0341,
      lng: 105.8402,
      price: 'Free',
      source: 'hanoinews.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: vanHoa!.id,
    },
    {
      title: 'Sunset Jazz at West Lake',
      titleVi: 'Nhạc Jazz hoàng hôn Hồ Tây',
      description:
        'Chuỗi buổi biểu diễn jazz ngoài trời bên bờ Hồ Tây mỗi tối thứ 7. Thưởng thức âm nhạc và ngắm hoàng hôn.',
      startDate: new Date('2026-05-03T17:30:00'),
      endDate: new Date('2026-05-03T20:30:00'),
      location: 'Hồ Tây',
      address: 'Đường Thanh Niên, Tây Hồ, Hà Nội',
      lat: 21.0545,
      lng: 105.8283,
      price: '100.000đ',
      source: 'westlakejazz.vn',
      status: ContentStatus.PUBLISHED,
      categoryId: amNhac!.id,
    },
    {
      title: 'Hanoi Cycling Tour',
      titleVi: 'Tour đạp xe khám phá Hà Nội',
      description:
        'Tour đạp xe buổi sáng sớm qua các con phố, hồ và công viên. Hướng dẫn viên chia sẻ lịch sử và văn hóa.',
      startDate: new Date('2026-05-25T06:00:00'),
      location: 'Hồ Hoàn Kiếm',
      address: 'Hoàn Kiếm, Hà Nội',
      lat: 21.0288,
      lng: 105.8525,
      price: '150.000đ',
      source: 'hanoibiketour.com',
      status: ContentStatus.PUBLISHED,
      categoryId: theThao!.id,
    },
  ];

  for (const event of events) {
    await prisma.event.create({ data: event });
  }

  // Seed offers
  const offers = [
    {
      title: 'Phở 10 Lý Quốc Sư — Giảm 20%',
      titleVi: 'Phở 10 Lý Quốc Sư — Giảm 20%',
      description: 'Giảm 20% tất cả các món phở khi check-in trên app. Áp dụng từ thứ 2 đến thứ 6.',
      discount: '-20%',
      merchant: 'Phở 10 Lý Quốc Sư',
      validFrom: new Date('2026-05-01'),
      validTo: new Date('2026-06-30'),
      promoCode: 'PHO10HN',
      status: ContentStatus.PUBLISHED,
      categoryId: amThuc.id,
    },
    {
      title: 'Highlands Coffee — Mua 1 tặng 1',
      titleVi: 'Highlands Coffee — Mua 1 tặng 1',
      description: 'Mua 1 ly Phin Sữa Đá tặng 1 ly Trà Sen Vàng. Áp dụng tại tất cả chi nhánh Hà Nội.',
      discount: 'BOGO',
      merchant: 'Highlands Coffee',
      validFrom: new Date('2026-05-10'),
      validTo: new Date('2026-05-31'),
      promoCode: 'HLBOGO26',
      status: ContentStatus.PUBLISHED,
      categoryId: amThuc.id,
    },
    {
      title: 'Lotte Observation Deck — Giảm 30%',
      titleVi: 'Đài quan sát Lotte — Giảm 30%',
      description: 'Giảm 30% vé tham quan đài quan sát tầng 65 Lotte Center Hanoi. Ngắm toàn cảnh Hà Nội từ trên cao.',
      discount: '-30%',
      merchant: 'Lotte Center Hanoi',
      validFrom: new Date('2026-04-15'),
      validTo: new Date('2026-07-15'),
      status: ContentStatus.PUBLISHED,
      categoryId: vanHoa!.id,
    },
    {
      title: 'Grab — Giảm 50k chuyến xe đầu tiên',
      titleVi: 'Grab — Giảm 50k chuyến đi đầu',
      description: 'Dành cho người dùng mới. Giảm 50.000đ cho chuyến GrabCar đầu tiên tại Hà Nội.',
      discount: '-50K',
      merchant: 'Grab Vietnam',
      validFrom: new Date('2026-01-01'),
      validTo: new Date('2026-12-31'),
      promoCode: 'NEWHN50',
      status: ContentStatus.PUBLISHED,
    },
    {
      title: 'Spa Zenith — Combo massage 299k',
      titleVi: 'Spa Zenith — Combo massage chỉ 299k',
      description: 'Combo massage body + foot 90 phút chỉ 299.000đ (giá gốc 600.000đ). Spa 5 sao trung tâm Hà Nội.',
      discount: '-50%',
      merchant: 'Zenith Spa Hanoi',
      validFrom: new Date('2026-05-01'),
      validTo: new Date('2026-06-15'),
      promoCode: 'ZEN299',
      status: ContentStatus.PUBLISHED,
    },
    {
      title: 'CGV Cinema — Vé phim 45k thứ 3 hàng tuần',
      titleVi: 'CGV — Vé phim 45k mỗi thứ 3',
      description: 'Mua vé xem phim 2D chỉ 45.000đ vào mỗi thứ 3. Tất cả rạp CGV Hà Nội.',
      discount: '45K',
      merchant: 'CGV Cinemas',
      validFrom: new Date('2026-01-01'),
      validTo: new Date('2026-12-31'),
      status: ContentStatus.PUBLISHED,
      categoryId: ngheThuat!.id,
    },
  ];

  for (const offer of offers) {
    await prisma.offer.create({ data: offer });
  }

  // ── Seed directory items with subcategories ──
  const subCats = await prisma.category.findMany({ where: { parentId: { not: null } } });
  const sub = (slug: string) => subCats.find(c => c.slug === slug)!.id;

  const directoryItems = [
    // Quán cà phê
    { name: 'Cộng Cà Phê', nameVi: 'Cộng Cà Phê', description: 'Quán cà phê nổi tiếng với phong cách hoài niệm thời bao cấp. Cà phê cốt dừa là đặc sản.', address: '152 Triệu Việt Vương, Hai Bà Trưng', lat: 21.0135, lng: 105.8498, phone: '024-3943-1985', rating: 4.5, priceLevel: 2, categoryId: sub('quan-ca-phe'), imageUrl: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400', images: ['https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800', 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=800', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Café Giảng', nameVi: 'Cà Phê Giảng', description: 'Nơi khai sinh cà phê trứng Hà Nội từ 1946. Không gian nhỏ gọn, ấm cúng ngay phố cổ.', address: '39 Nguyễn Hữu Huân, Hoàn Kiếm', lat: 21.0347, lng: 105.8530, phone: '098-989-2298', rating: 4.7, priceLevel: 1, categoryId: sub('quan-ca-phe'), imageUrl: 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=400', images: ['https://images.unsplash.com/photo-1442512595331-e89e73853f31?w=800', 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefda?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'The Note Coffee', nameVi: 'The Note Coffee', description: 'Quán cà phê độc đáo với hàng ngàn tờ ghi chú dán kín tường từ khách du lịch.', address: '64 Lương Văn Can, Hoàn Kiếm', lat: 21.0320, lng: 105.8490, rating: 4.3, priceLevel: 2, categoryId: sub('quan-ca-phe'), imageUrl: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=400', images: ['https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800', 'https://images.unsplash.com/photo-1559496417-e7f25cb247f3?w=800'], status: ContentStatus.PUBLISHED },

    // Nhà hàng
    { name: 'Phở Thìn', nameVi: 'Phở Thìn Bờ Hồ', description: 'Quán phở bò huyền thoại gần Hồ Gươm, nổi tiếng với nước dùng đậm đà và thịt bò tái lăn.', address: '13 Lò Đúc, Hai Bà Trưng', lat: 21.0228, lng: 105.8586, phone: '024-3821-2709', rating: 4.6, priceLevel: 1, categoryId: sub('nha-hang'), imageUrl: 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=400', images: ['https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800', 'https://images.unsplash.com/photo-1555126634-323283e090fa?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Bún Chả Hương Liên', nameVi: 'Bún Chả Hương Liên', description: 'Quán bún chả Obama từng ghé thăm năm 2016. Bún chả thơm ngon đặc trưng Hà Nội.', address: '24 Lê Văn Hưu, Hai Bà Trưng', lat: 21.0195, lng: 105.8530, phone: '024-3943-4106', rating: 4.4, priceLevel: 1, categoryId: sub('nha-hang'), imageUrl: 'https://images.unsplash.com/photo-1569058242567-93de6f36f8e6?w=400', images: ['https://images.unsplash.com/photo-1569058242567-93de6f36f8e6?w=800', 'https://images.unsplash.com/photo-1529692236671-f1f6cf9683ba?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Chả Cá Lã Vọng', nameVi: 'Chả Cá Lã Vọng', description: 'Nhà hàng chả cá lâu đời nhất Hà Nội, nổi tiếng đến mức có hẳn một con phố mang tên Chả Cá.', address: '14 Chả Cá, Hoàn Kiếm', lat: 21.0352, lng: 105.8480, phone: '024-3825-3929', rating: 4.2, priceLevel: 2, categoryId: sub('nha-hang'), imageUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=400', images: ['https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800'], status: ContentStatus.PUBLISHED },

    // Quán ăn đường phố
    { name: 'Bánh Mì 25', nameVi: 'Bánh Mì 25', description: 'Quán bánh mì nổi tiếng phố cổ với nhân phong phú, giòn rụm.', address: '25 Hàng Cá, Hoàn Kiếm', lat: 21.0358, lng: 105.8502, rating: 4.5, priceLevel: 1, categoryId: sub('quan-an-duong-pho'), imageUrl: 'https://images.unsplash.com/photo-1509722747041-616f39b57569?w=400', images: ['https://images.unsplash.com/photo-1509722747041-616f39b57569?w=800'], status: ContentStatus.PUBLISHED },

    // Rạp phim
    { name: 'CGV Vincom Bà Triệu', nameVi: 'CGV Vincom Bà Triệu', description: 'Rạp chiếu phim hiện đại 8 phòng, màn hình IMAX, nằm trong TTTM Vincom Center.', address: '191 Bà Triệu, Hai Bà Trưng', lat: 21.0110, lng: 105.8497, phone: '1900-6017', rating: 4.3, priceLevel: 2, categoryId: sub('rap-phim'), imageUrl: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=400', images: ['https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800', 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Lotte Cinema Hà Nội', nameVi: 'Lotte Cinema Ba Đình', description: 'Rạp chiếu phim trong Lotte Center, tầng 6-7, nhiều suất chiếu đa dạng.', address: '54 Liễu Giai, Ba Đình', lat: 21.0310, lng: 105.8130, phone: '1900-6017', rating: 4.1, priceLevel: 2, categoryId: sub('rap-phim'), imageUrl: 'https://images.unsplash.com/photo-1440404653325-ab127d49abc1?w=400', images: ['https://images.unsplash.com/photo-1440404653325-ab127d49abc1?w=800'], status: ContentStatus.PUBLISHED },

    // Bảo tàng
    { name: 'Bảo tàng Lịch sử Quân sự', nameVi: 'Bảo tàng Lịch sử Quân sự Việt Nam', description: 'Bảo tàng quân sự lớn nhất Việt Nam, trưng bày vũ khí và hiện vật chiến tranh.', address: '28A Điện Biên Phủ, Ba Đình', lat: 21.0309, lng: 105.8400, rating: 4.5, priceLevel: 1, categoryId: sub('bao-tang'), imageUrl: 'https://images.unsplash.com/photo-1554907984-15263bfd63bd?w=400', images: ['https://images.unsplash.com/photo-1554907984-15263bfd63bd?w=800', 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Bảo tàng Mỹ thuật Việt Nam', nameVi: 'Bảo tàng Mỹ thuật Việt Nam', description: 'Bộ sưu tập nghệ thuật Việt Nam từ thời tiền sử đến đương đại.', address: '66 Nguyễn Thái Học, Ba Đình', lat: 21.0288, lng: 105.8383, rating: 4.4, priceLevel: 1, categoryId: sub('bao-tang'), imageUrl: 'https://images.unsplash.com/photo-1518998053901-5348d3961a04?w=400', images: ['https://images.unsplash.com/photo-1518998053901-5348d3961a04?w=800'], status: ContentStatus.PUBLISHED },

    // Công viên
    { name: 'Công viên Thống Nhất', nameVi: 'Công viên Thống Nhất', description: 'Công viên rộng 50ha giữa lòng Hà Nội, có hồ, vườn hoa và khu vui chơi.', address: 'Trần Nhân Tông, Hai Bà Trưng', lat: 21.0143, lng: 105.8468, rating: 4.2, priceLevel: 1, categoryId: sub('cong-vien'), imageUrl: 'https://images.unsplash.com/photo-1585938389612-a552a28d6914?w=400', images: ['https://images.unsplash.com/photo-1585938389612-a552a28d6914?w=800', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800'], status: ContentStatus.PUBLISHED },

    // TTTM
    { name: 'Vincom Center Bà Triệu', nameVi: 'Vincom Center Bà Triệu', description: 'Trung tâm thương mại sang trọng với hơn 200 cửa hàng, rạp phim và khu ẩm thực.', address: '191 Bà Triệu, Hai Bà Trưng', lat: 21.0110, lng: 105.8497, phone: '024-3974-9999', rating: 4.3, priceLevel: 3, categoryId: sub('trung-tam-thuong-mai'), imageUrl: 'https://images.unsplash.com/photo-1567449303078-57ad995bd17f?w=400', images: ['https://images.unsplash.com/photo-1567449303078-57ad995bd17f?w=800', 'https://images.unsplash.com/photo-1519566335946-e6f65f0f4fdf?w=800'], status: ContentStatus.PUBLISHED },

    // Chợ
    { name: 'Chợ Đồng Xuân', nameVi: 'Chợ Đồng Xuân', description: 'Chợ lớn nhất phố cổ Hà Nội, bán đủ loại hàng hóa từ quần áo đến đồ ăn.', address: 'Đồng Xuân, Hoàn Kiếm', lat: 21.0395, lng: 105.8493, rating: 4.1, priceLevel: 1, categoryId: sub('cho'), imageUrl: 'https://images.unsplash.com/photo-1555529771-835f59fc5efe?w=400', images: ['https://images.unsplash.com/photo-1555529771-835f59fc5efe?w=800'], status: ContentStatus.PUBLISHED },

    // Tàu điện
    { name: 'Ga Cát Linh', nameVi: 'Ga tàu điện Cát Linh', description: 'Ga đầu mối tuyến Metro 2A Cát Linh — Hà Đông, vận hành từ 5:30 đến 22:30.', address: 'Cát Linh, Đống Đa', lat: 21.0280, lng: 105.8330, rating: 4.0, priceLevel: 1, categoryId: sub('tau-dien'), imageUrl: 'https://images.unsplash.com/photo-1565043666747-69f6646db940?w=400', images: ['https://images.unsplash.com/photo-1565043666747-69f6646db940?w=800'], status: ContentStatus.PUBLISHED },

    // Bệnh viện
    { name: 'Bệnh viện Việt Đức', nameVi: 'Bệnh viện Hữu nghị Việt Đức', description: 'Bệnh viện trung ương hạng đặc biệt, chuyên về ngoại khoa và cấp cứu.', address: '40 Tràng Thi, Hoàn Kiếm', lat: 21.0268, lng: 105.8430, phone: '024-3825-3531', rating: 4.0, priceLevel: 2, categoryId: sub('benh-vien'), imageUrl: 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=400', images: ['https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=800'], status: ContentStatus.PUBLISHED },

    // Tour
    { name: 'Hanoi Free Walking Tour', nameVi: 'Tour đi bộ miễn phí Hà Nội', description: 'Tour đi bộ 2 giờ khám phá phố cổ với hướng dẫn viên bản địa. Miễn phí (tip tùy ý).', address: 'Tượng đài Lý Thái Tổ, Hoàn Kiếm', lat: 21.0288, lng: 105.8525, website: 'https://hanoifreewalkingtour.com', rating: 4.8, priceLevel: 1, categoryId: sub('tour-trong-ngay'), imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=400', images: ['https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=800', 'https://images.unsplash.com/photo-1528127269322-539801943592?w=800'], status: ContentStatus.PUBLISHED },

    // Bar
    { name: 'Polite Pub', nameVi: 'Polite Pub', description: 'Quán bar trên sân thượng view Hồ Gươm, cocktail sáng tạo lấy cảm hứng từ Hà Nội.', address: '5 Bảo Khánh, Hoàn Kiếm', lat: 21.0300, lng: 105.8510, phone: '098-123-4567', rating: 4.4, priceLevel: 3, categoryId: sub('bar'), imageUrl: 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=400', images: ['https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=800', 'https://images.unsplash.com/photo-1572116469696-31de0f17cc34?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Tadioto', nameVi: 'Tadioto', description: 'Quán bar nghệ thuật ẩn mình trong ngõ nhỏ phố cổ, nổi tiếng với cocktail thủ công và không gian vintage.', address: '24 Tông Đản, Hoàn Kiếm', lat: 21.0265, lng: 105.8530, rating: 4.5, priceLevel: 3, categoryId: sub('bar'), imageUrl: 'https://images.unsplash.com/photo-1525268323446-0505b6fe7778?w=400', images: ['https://images.unsplash.com/photo-1525268323446-0505b6fe7778?w=800'], status: ContentStatus.PUBLISHED },

    // Club
    { name: '1900 Le Théâtre', nameVi: '1900 Le Théâtre', description: 'Club nổi tiếng nhất Hà Nội trong nhà hát cổ, EDM và hip-hop live mỗi đêm.', address: '8B Tạ Hiện, Hoàn Kiếm', lat: 21.0340, lng: 105.8520, phone: '096-800-1900', rating: 4.3, priceLevel: 3, categoryId: sub('club'), imageUrl: 'https://images.unsplash.com/photo-1566737236500-c8ac43014a67?w=400', images: ['https://images.unsplash.com/photo-1566737236500-c8ac43014a67?w=800', 'https://images.unsplash.com/photo-1571266028243-e4733b0f0bb0?w=800'], status: ContentStatus.PUBLISHED },

    // Karaoke
    { name: 'Kingdom Karaoke', nameVi: 'Kingdom Karaoke', description: 'Karaoke cao cấp với hệ thống âm thanh hiện đại, phòng VIP sang trọng.', address: '1 Hai Bà Trưng, Hoàn Kiếm', lat: 21.0248, lng: 105.8530, phone: '024-3826-8888', rating: 4.2, priceLevel: 2, categoryId: sub('karaoke'), imageUrl: 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=400', images: ['https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=800'], status: ContentStatus.PUBLISHED },

    // Night tours (use tour-trong-ngay but these are evening/night friendly)
    { name: 'Tour đêm Hỏa Lò', nameVi: 'Tour đêm nhà tù Hỏa Lò', description: 'Tour đêm huyền bí khám phá nhà tù Hỏa Lò với ánh đèn dầu, kể chuyện lịch sử sống động.', address: '1 Hoả Lò, Hoàn Kiếm', lat: 21.0253, lng: 105.8468, website: 'https://hoalo.vn', rating: 4.9, priceLevel: 2, categoryId: sub('tour-trong-ngay'), imageUrl: 'https://images.unsplash.com/photo-1569949381669-ecf31ae8f613?w=400', images: ['https://images.unsplash.com/photo-1569949381669-ecf31ae8f613?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Tinh Hoa Bắc Bộ', nameVi: 'Show Tinh Hoa Bắc Bộ', description: 'Show thực cảnh ngoài trời hoành tráng tại Sài Sơn — sân khấu trên mặt nước tái hiện văn hóa Bắc Bộ.', address: 'Sài Sơn, Quốc Oai', lat: 20.9800, lng: 105.7500, website: 'https://tinhhoabacbo.com', rating: 4.8, priceLevel: 3, categoryId: sub('nha-hat'), imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400', images: ['https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800'], status: ContentStatus.PUBLISHED },
    { name: 'Tour đêm Văn Miếu', nameVi: 'Tour đêm Văn Miếu Quốc Tử Giám', description: 'Tour trải nghiệm đêm tại Văn Miếu với không gian ánh sáng nghệ thuật và kể chuyện lịch sử 1000 năm.', address: '58 Quốc Tử Giám, Đống Đa', lat: 21.0267, lng: 105.8355, rating: 4.7, priceLevel: 2, categoryId: sub('tour-trong-ngay'), imageUrl: 'https://images.unsplash.com/photo-1528127269322-539801943592?w=400', images: ['https://images.unsplash.com/photo-1528127269322-539801943592?w=800'], status: ContentStatus.PUBLISHED },

    // Spa
    { name: 'Zenith Spa Hanoi', nameVi: 'Zenith Spa Hà Nội', description: 'Spa 5 sao với liệu trình massage truyền thống Việt Nam và các dịch vụ chăm sóc da.', address: '36 Hàng Trống, Hoàn Kiếm', lat: 21.0290, lng: 105.8520, phone: '024-3928-6688', rating: 4.6, priceLevel: 3, categoryId: sub('spa'), imageUrl: 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=400', images: ['https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=800', 'https://images.unsplash.com/photo-1540555700478-4be289fbec6d?w=800'], status: ContentStatus.PUBLISHED },
  ];

  for (const item of directoryItems) {
    await prisma.directoryItem.create({ data: item });
  }

  console.log(`Seeded ${parentCategories.length} parent categories + subcategories, ${events.length} events, ${offers.length} offers, ${directoryItems.length} directory items`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
