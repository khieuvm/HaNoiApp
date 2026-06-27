export const parentCategories = [
  { name: 'Transport', nameVi: 'Di chuyển', slug: 'transport', icon: '🚌' },
  { name: 'Entertainment', nameVi: 'Giải trí', slug: 'entertainment', icon: '🎭' },
  { name: 'Shopping', nameVi: 'Mua sắm', slug: 'shopping', icon: '🛍️' },
  { name: 'Food & Drink', nameVi: 'Ẩm thực', slug: 'food-and-drink', icon: '🍜' },
  { name: 'Tour', nameVi: 'Tour', slug: 'tour', icon: '🗺️' },
  { name: 'Services', nameVi: 'Dịch vụ khác', slug: 'services', icon: '🔧' },
];

export interface SubCategory {
  name: string;
  nameVi: string;
  slug: string;
  icon: string;
  parentSlug: string;
}

export const subCategories: SubCategory[] = [
  // Transport
  { name: 'Bus Station', nameVi: 'Trạm bus', slug: 'bus-station', icon: '🚏', parentSlug: 'transport' },
  { name: 'EV Charging', nameVi: 'Trạm sạc xe điện', slug: 'ev-charging', icon: '⚡', parentSlug: 'transport' },
  { name: 'Parking', nameVi: 'Bãi đỗ xe', slug: 'parking', icon: '🅿️', parentSlug: 'transport' },
  { name: 'Metro', nameVi: 'Tàu điện', slug: 'metro', icon: '🚇', parentSlug: 'transport' },
  { name: 'Vehicle Rental', nameVi: 'Cho thuê xe', slug: 'vehicle-rental', icon: '🛵', parentSlug: 'transport' },

  // Entertainment
  { name: 'Theater', nameVi: 'Nhà hát', slug: 'theater', icon: '🎭', parentSlug: 'entertainment' },
  { name: 'Cinema', nameVi: 'Rạp phim', slug: 'cinema', icon: '🎬', parentSlug: 'entertainment' },
  { name: 'Gym', nameVi: 'Phòng gym', slug: 'gym', icon: '💪', parentSlug: 'entertainment' },
  { name: 'Hotel', nameVi: 'Khách sạn', slug: 'hotel', icon: '🏨', parentSlug: 'entertainment' },
  { name: 'Park', nameVi: 'Công viên', slug: 'park', icon: '🌳', parentSlug: 'entertainment' },
  { name: 'Club', nameVi: 'Club', slug: 'club', icon: '🎵', parentSlug: 'entertainment' },
  { name: 'Stadium', nameVi: 'Sân vận động', slug: 'stadium', icon: '🏟️', parentSlug: 'entertainment' },
  { name: 'Museum', nameVi: 'Bảo tàng', slug: 'museum', icon: '🏛️', parentSlug: 'entertainment' },
  { name: 'Karaoke', nameVi: 'Karaoke', slug: 'karaoke', icon: '🎤', parentSlug: 'entertainment' },

  // Shopping
  { name: 'Shopping Mall', nameVi: 'Trung tâm thương mại', slug: 'shopping-mall', icon: '🏬', parentSlug: 'shopping' },
  { name: 'Market', nameVi: 'Chợ', slug: 'market', icon: '🏪', parentSlug: 'shopping' },
  { name: 'Supermarket', nameVi: 'Siêu thị', slug: 'supermarket', icon: '🛒', parentSlug: 'shopping' },
  { name: 'Convenience Store', nameVi: 'Cửa hàng tiện lợi', slug: 'convenience-store', icon: '🏪', parentSlug: 'shopping' },

  // Food & Drink
  { name: 'Restaurant', nameVi: 'Nhà hàng', slug: 'restaurant', icon: '🍽️', parentSlug: 'food-and-drink' },
  { name: 'Coffee Shop', nameVi: 'Quán cà phê', slug: 'coffee-shop', icon: '☕', parentSlug: 'food-and-drink' },
  { name: 'Street Food', nameVi: 'Quán ăn đường phố', slug: 'street-food', icon: '🥖', parentSlug: 'food-and-drink' },
  { name: 'Bar', nameVi: 'Bar', slug: 'bar', icon: '🍸', parentSlug: 'food-and-drink' },
  { name: 'Bubble Tea', nameVi: 'Trà sữa', slug: 'bubble-tea', icon: '🧋', parentSlug: 'food-and-drink' },
  { name: 'Bakery', nameVi: 'Tiệm bánh', slug: 'bakery', icon: '🥐', parentSlug: 'food-and-drink' },

  // Tour
  { name: 'Day Tour', nameVi: 'Tour trong ngày', slug: 'day-tour', icon: '🚶', parentSlug: 'tour' },
  { name: 'Multi-day Tour', nameVi: 'Tour nhiều ngày', slug: 'multi-day-tour', icon: '🧳', parentSlug: 'tour' },
  { name: 'Cycling Tour', nameVi: 'Tour xe đạp', slug: 'cycling-tour', icon: '🚲', parentSlug: 'tour' },
  { name: 'Food Tour', nameVi: 'Tour ẩm thực', slug: 'food-tour', icon: '🍜', parentSlug: 'tour' },

  // Services
  { name: 'Hospital', nameVi: 'Bệnh viện', slug: 'hospital', icon: '🏥', parentSlug: 'services' },
  { name: 'Pharmacy', nameVi: 'Nhà thuốc', slug: 'pharmacy', icon: '💊', parentSlug: 'services' },
  { name: 'ATM', nameVi: 'ATM', slug: 'atm', icon: '🏧', parentSlug: 'services' },
  { name: 'Post Office', nameVi: 'Bưu điện', slug: 'post-office', icon: '📮', parentSlug: 'services' },
  { name: 'Spa', nameVi: 'Spa', slug: 'spa', icon: '💆', parentSlug: 'services' },
];

// Standalone categories for events/offers
export const standaloneCats = [
  { name: 'Culture', nameVi: 'Văn hóa', slug: 'culture', icon: '🎭' },
  { name: 'Music', nameVi: 'Âm nhạc', slug: 'music', icon: '🎵' },
  { name: 'Sports', nameVi: 'Thể thao', slug: 'sports', icon: '⚽' },
  { name: 'Art', nameVi: 'Nghệ thuật', slug: 'art', icon: '🎨' },
];
