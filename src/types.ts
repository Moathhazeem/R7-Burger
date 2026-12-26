export type ThemeMode = 'light' | 'dark';

export type OrderStatus =
  | 'confirmed'
  | 'preparing'
  | 'out_for_delivery'
  | 'delivered'
  | 'cancelled';

export type PaymentMethod = 'cash' | 'card' | 'wallet';

export type SpiceLevel = 'mild' | 'medium' | 'hot' | 'fire';

export interface ModifierOption {
  id: string;
  nameAr: string;
  nameEn: string;
  price: number;
  group: 'addon' | 'exclusion' | 'sauce' | 'size';
}

export interface Category {
  id: string;
  slug: string;
  nameAr: string;
  nameEn: string;
  sortOrder: number;
}

export interface MenuItem {
  id: string;
  categoryId: string;
  slug: string;
  nameAr: string;
  nameEn: string;
  descriptionAr: string;
  price: number;
  originalPrice?: number;
  calories: number;
  prepMinutes: number;
  rating: number;
  reviewCount: number;
  imageUrl: string;
  tags: string[]; // e.g. ['beef', 'bestseller', 'spicy', 'combo', 'halal', 'vegetarian']
  allergens: string[];
  available: boolean;
  isFeatured?: boolean;
  isFlashOffer?: boolean;
  comboUpsellIds: string[];
  timeAffinity: ('morning' | 'lunch' | 'dinner' | 'latenight')[];
  modifiers: ModifierOption[];
}

export interface RecommendationItem {
  item: MenuItem;
  score: number;
  reasonAr: string;
  strategy: 'history' | 'favorite' | 'co_occurrence' | 'time_of_day' | 'combo_upsell' | 'trending';
}

export interface CartItem {
  uid: string;
  menuItem: MenuItem;
  quantity: number;
  spiceLevel: SpiceLevel;
  selectedModifiers: ModifierOption[];
  kitchenNote: string;
  unitTotal: number;
}

export interface Coupon {
  code: string;
  titleAr: string;
  descriptionAr: string;
  discountType: 'percent' | 'fixed' | 'free_delivery';
  value: number;
  minOrder: number;
  maxDiscount?: number;
  expiresAt: string;
  active: boolean;
}

export interface Address {
  id: string;
  labelAr: string;
  city: string;
  street: string;
  building: string;
  floor: string;
  notes?: string;
  lat: number;
  lng: number;
  isDefault?: boolean;
}

export interface OrderTimelineStep {
  status: OrderStatus;
  titleAr: string;
  timestamp: string;
  completed: boolean;
}

export interface OrderReview {
  foodRating: number;
  deliveryRating: number;
  packagingRating: number;
  driverRating: number;
  comment: string;
  createdAt: string;
}

export interface Order {
  id: string;
  orderNumber: string;
  idempotencyKey?: string;
  status: OrderStatus;
  items: CartItem[];
  address: Address;
  paymentMethod: PaymentMethod;
  couponCode?: string;
  subtotal: number;
  discount: number;
  deliveryFee: number;
  total: number;
  etaMinutes: number;
  driverName: string;
  driverPhone: string;
  createdAt: string;
  cancelReason?: string;
  timeline: OrderTimelineStep[];
  review?: OrderReview;
}

export interface DriverLocation {
  orderId: string;
  lat: number;
  lng: number;
  progress: number; // 0 to 1
  etaMinutes: number;
  headingDeg: number;
  updatedAt: string;
}

export interface AppNotification {
  id: string;
  titleAr: string;
  bodyAr: string;
  createdAt: string;
  read: boolean;
  type: 'order' | 'offer' | 'ai' | 'system';
  orderId?: string;
}

export interface AiActionChip {
  id: string;
  labelAr: string;
  type: 'ADD_TO_CART' | 'APPLY_COUPON' | 'TRACK_ORDER' | 'REORDER_LAST' | 'FILTER_MENU';
  payload?: string;
}

export interface ChatMessage {
  id: string;
  role: 'user' | 'assistant' | 'support';
  text: string;
  timestamp: string;
  actionChips?: AiActionChip[];
  isError?: boolean;
}

export interface UserProfile {
  isAuthenticated: boolean;
  isGuest: boolean;
  id: string;
  name: string;
  email: string;
  phone: string;
  avatarUrl?: string;
  loyaltyPoints: number;
  dietaryPrefs: string[];
  notificationsEnabled?: boolean;
}

export type AppView =
  | 'home'
  | 'orders'
  | 'favorites'
  | 'checkout'
  | 'tracking'
  | 'profile'
  | 'coupons'
  | 'notifications';

export interface UserInteraction {
  itemId: string;
  action: 'view' | 'favorite' | 'add_to_cart' | 'order';
  timestamp: number;
}
