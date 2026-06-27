import { ContentStatus } from '@prisma/client';

type OfferSeed = {
  title: string;
  titleVi: string;
  description: string;
  descriptionVi: string;
  discount: string;
  merchant: string;
  validFrom: Date;
  validTo: Date;
  promoCode?: string;
  status: ContentStatus;
  categorySlug?: string;
};

export const offers: OfferSeed[] = [
  {
    title: 'Pho 10 Ly Quoc Su — 20% Off',
    titleVi: 'Phở 10 Lý Quốc Sư — Giảm 20%',
    description: '20% off all pho dishes when you check in on the app. Valid Mon–Fri.',
    descriptionVi: 'Giảm 20% tất cả các món phở khi check-in trên app. Áp dụng từ thứ 2 đến thứ 6.',
    discount: '-20%',
    merchant: 'Pho 10 Ly Quoc Su',
    validFrom: new Date('2026-05-01'),
    validTo: new Date('2026-06-30'),
    promoCode: 'PHO10HN',
    status: ContentStatus.PUBLISHED,
    categorySlug: 'food-and-drink',
  },
  {
    title: 'Highlands Coffee — Buy 1 Get 1',
    titleVi: 'Highlands Coffee — Mua 1 tặng 1',
    description: 'Buy 1 Phin Sua Da, get 1 Lotus Tea free. Valid at all Hanoi branches.',
    descriptionVi: 'Mua 1 ly Phin Sữa Đá tặng 1 ly Trà Sen Vàng. Áp dụng tại tất cả chi nhánh Hà Nội.',
    discount: 'BOGO',
    merchant: 'Highlands Coffee',
    validFrom: new Date('2026-05-10'),
    validTo: new Date('2026-05-31'),
    promoCode: 'HLBOGO26',
    status: ContentStatus.PUBLISHED,
    categorySlug: 'food-and-drink',
  },
  {
    title: 'Lotte Observation Deck — 30% Off',
    titleVi: 'Đài quan sát Lotte — Giảm 30%',
    description: '30% off admission to the 65th-floor observation deck at Lotte Center Hanoi. Panoramic city views.',
    descriptionVi: 'Giảm 30% vé tham quan đài quan sát tầng 65 Lotte Center Hanoi. Ngắm toàn cảnh Hà Nội từ trên cao.',
    discount: '-30%',
    merchant: 'Lotte Center Hanoi',
    validFrom: new Date('2026-04-15'),
    validTo: new Date('2026-07-15'),
    status: ContentStatus.PUBLISHED,
    categorySlug: 'culture',
  },
  {
    title: 'Grab — 50K Off First Ride',
    titleVi: 'Grab — Giảm 50k chuyến đi đầu',
    description: 'New users get 50,000₫ off their first GrabCar ride in Hanoi.',
    descriptionVi: 'Dành cho người dùng mới. Giảm 50.000đ cho chuyến GrabCar đầu tiên tại Hà Nội.',
    discount: '-50K',
    merchant: 'Grab Vietnam',
    validFrom: new Date('2026-01-01'),
    validTo: new Date('2026-12-31'),
    promoCode: 'NEWHN50',
    status: ContentStatus.PUBLISHED,
  },
  {
    title: 'Zenith Spa — Massage Combo 299K',
    titleVi: 'Spa Zenith — Combo massage chỉ 299k',
    description: '90-min body + foot massage combo for only 299,000₫ (regular 600,000₫). 5-star spa in central Hanoi.',
    descriptionVi: 'Combo massage body + foot 90 phút chỉ 299.000đ (giá gốc 600.000đ). Spa 5 sao trung tâm Hà Nội.',
    discount: '-50%',
    merchant: 'Zenith Spa Hanoi',
    validFrom: new Date('2026-05-01'),
    validTo: new Date('2026-06-15'),
    promoCode: 'ZEN299',
    status: ContentStatus.PUBLISHED,
  },
  {
    title: 'CGV Cinema — 45K Tickets Every Tuesday',
    titleVi: 'CGV — Vé phim 45k mỗi thứ 3',
    description: '2D movie tickets for only 45,000₫ every Tuesday at all CGV Hanoi locations.',
    descriptionVi: 'Mua vé xem phim 2D chỉ 45.000đ vào mỗi thứ 3. Tất cả rạp CGV Hà Nội.',
    discount: '45K',
    merchant: 'CGV Cinemas',
    validFrom: new Date('2026-01-01'),
    validTo: new Date('2026-12-31'),
    status: ContentStatus.PUBLISHED,
    categorySlug: 'art',
  },
];
