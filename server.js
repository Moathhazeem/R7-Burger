// server.ts
import "dotenv/config";
import express from "express";
import path from "path";
import fs from "fs";
import { fileURLToPath } from "url";
import { GoogleGenAI } from "@google/genai";

// src/shared/catalog.ts
var R7_IMAGES = {
  logo: "/assets/aistudio/download_89e9b4da.jpg",
  smash: "/src/assets/images/r7_hero_smash_burger_1798213084513.jpg",
  chicken: "/src/assets/images/r7_crispy_chicken_burger_1798213084014.jpg",
  truffle: "/src/assets/images/r7_truffle_mushroom_burger_1798213085638.jpg",
  fries: "/src/assets/images/r7_loaded_fries_combo_1798213084175.jpg",
  wings: "/src/assets/images/r7_spicy_wings_box_1798213085349.jpg",
  shake: "/src/assets/images/r7_milkshake_dessert_1798213085413.jpg"
};
var CATEGORIES = [
  { id: "cat-all", slug: "all", nameAr: "\u0627\u0644\u0643\u0644", nameEn: "All", sortOrder: 0 },
  { id: "cat-smash", slug: "smash", nameAr: "\u0633\u0645\u0627\u0634 \u0628\u0631\u062C\u0631", nameEn: "Smash Burgers", sortOrder: 1 },
  { id: "cat-chicken", slug: "chicken", nameAr: "\u062F\u062C\u0627\u062C \u0645\u0642\u0631\u0645\u0634", nameEn: "Crispy Chicken", sortOrder: 2 },
  { id: "cat-combos", slug: "combos", nameAr: "\u0648\u062C\u0628\u0627\u062A \u0627\u0644\u062A\u0648\u0641\u064A\u0631", nameEn: "Value Combos", sortOrder: 3 },
  { id: "cat-sides", slug: "sides", nameAr: "\u0645\u0642\u0628\u0644\u0627\u062A \u0648\u0623\u062C\u0646\u062D\u0629", nameEn: "Sides & Wings", sortOrder: 4 },
  { id: "cat-drinks", slug: "drinks", nameAr: "\u0634\u064A\u0643 \u0648\u062D\u0644\u0648\u064A\u0627\u062A", nameEn: "Shakes & Sweets", sortOrder: 5 }
];
var BURGER_MODIFIERS = [
  { id: "mod-patty", nameAr: "\u0634\u0631\u064A\u062D\u0629 \u0644\u062D\u0645 \u0623\u0646\u062C\u0648\u0633 \u0625\u0636\u0627\u0641\u064A\u0629", nameEn: "Extra Angus Patty", price: 12, group: "addon" },
  { id: "mod-cheddar", nameAr: "\u062C\u0628\u0646\u0629 \u0634\u064A\u062F\u0631 \u0645\u0639\u062A\u0651\u0642\u0629 \u0645\u0632\u062F\u0648\u062C\u0629", nameEn: "Double Aged Cheddar", price: 5, group: "addon" },
  { id: "mod-bacon", nameAr: "\u0628\u064A\u0643\u0648\u0646 \u0628\u0642\u0631\u064A \u0645\u062F\u062E\u0646", nameEn: "Smoked Beef Bacon", price: 8, group: "addon" },
  { id: "mod-jalapeno", nameAr: "\u0647\u0627\u0644\u0628\u064A\u0646\u0648 \u0637\u0627\u0632\u062C", nameEn: "Fresh Jalape\xF1os", price: 3, group: "addon" },
  { id: "mod-r7-sauce", nameAr: "\u0635\u0648\u0635 R7 \u0627\u0644\u0645\u062F\u062E\u0646 \u0627\u0644\u0625\u0636\u0627\u0641\u064A", nameEn: "Extra R7 Smoky Sauce", price: 4, group: "sauce" },
  { id: "mod-truffle-sauce", nameAr: "\u0635\u0648\u0635 \u062A\u0631\u0627\u0641\u0644 \u0643\u0631\u064A\u0645\u064A", nameEn: "Truffle Cream Sauce", price: 6, group: "sauce" },
  { id: "mod-no-onion", nameAr: "\u0628\u062F\u0648\u0646 \u0628\u0635\u0644", nameEn: "No Onions", price: 0, group: "exclusion" },
  { id: "mod-no-pickle", nameAr: "\u0628\u062F\u0648\u0646 \u0645\u062E\u0644\u0644", nameEn: "No Pickles", price: 0, group: "exclusion" },
  { id: "mod-lettuce-wrap", nameAr: "\u062E\u0628\u0632 \u062E\u0633 \u0642\u0644\u064A\u0644 \u0627\u0644\u0643\u0627\u0631\u0628", nameEn: "Lettuce Wrap (Low Carb)", price: 0, group: "size" }
];
var CHICKEN_MODIFIERS = [
  { id: "mod-ch-cheese", nameAr: "\u0634\u0631\u064A\u062D\u0629 \u062C\u0628\u0646\u0629 \u0634\u064A\u062F\u0631", nameEn: "Cheddar Slice", price: 4, group: "addon" },
  { id: "mod-ch-slaw", nameAr: "\u0625\u0636\u0627\u0641\u0629 \u0643\u0648\u0644\u0633\u0644\u0648 \u0628\u0646\u0641\u0633\u062C\u064A", nameEn: "Extra Purple Slaw", price: 3, group: "addon" },
  { id: "mod-ch-paprika", nameAr: "\u0635\u0648\u0635 \u0628\u0627\u0628\u0631\u064A\u0643\u0627 \u0645\u062F\u062E\u0646", nameEn: "Smoky Paprika Aioli", price: 4, group: "sauce" },
  { id: "mod-ch-ranch", nameAr: "\u0635\u0648\u0635 \u0631\u0627\u0646\u0634 \u0628\u0627\u0644\u062B\u0648\u0645", nameEn: "Garlic Ranch Dip", price: 4, group: "sauce" },
  { id: "mod-ch-no-jal", nameAr: "\u0628\u062F\u0648\u0646 \u0647\u0627\u0644\u0628\u064A\u0646\u0648", nameEn: "No Jalape\xF1os", price: 0, group: "exclusion" }
];
var SIDE_MODIFIERS = [
  { id: "mod-side-cheese", nameAr: "\u062A\u063A\u0637\u064A\u0629 \u062C\u0628\u0646\u0629 \u0634\u064A\u062F\u0631 \u062F\u0627\u0641\u0626\u0629", nameEn: "Hot Cheddar Drizzle", price: 5, group: "addon" },
  { id: "mod-side-ranch", nameAr: "\u062F\u064A\u0628 \u0631\u0627\u0646\u0634 \u0628\u0627\u0644\u062B\u0648\u0645", nameEn: "Garlic Ranch Dip", price: 4, group: "sauce" },
  { id: "mod-side-r7", nameAr: "\u062F\u064A\u0628 R7 \u0627\u0644\u062D\u0627\u0631", nameEn: "Spicy R7 Dip", price: 4, group: "sauce" },
  { id: "mod-side-no-jal", nameAr: "\u0628\u062F\u0648\u0646 \u0647\u0627\u0644\u0628\u064A\u0646\u0648", nameEn: "No Jalape\xF1os", price: 0, group: "exclusion" }
];
var MENU_ITEMS = [
  {
    id: "item-r7-double-smash",
    categoryId: "cat-smash",
    slug: "r7-double-smash",
    nameAr: "\u062F\u0628\u0644 \u0633\u0645\u0627\u0634 R7 \u0627\u0644\u0623\u0635\u0644\u064A",
    nameEn: "Original R7 Double Smash",
    descriptionAr: "\u0634\u0631\u064A\u062D\u062A\u0627 \u0644\u062D\u0645 \u0623\u0646\u062C\u0648\u0633 \u0637\u0627\u0632\u062C \u0645\u0634\u0648\u064A \u0628\u062D\u0648\u0627\u0641 \u0645\u0642\u0631\u0645\u0634\u0629\u060C \u062C\u0628\u0646\u0629 \u0634\u064A\u062F\u0631 \u0645\u0639\u062A\u0651\u0642\u0629 \u0630\u0627\u0626\u0628\u0629\u060C \u0628\u0635\u0644 \u0645\u0643\u0631\u0645\u0644\u060C \u0645\u062E\u0644\u0644 \u0627\u0644\u0628\u064A\u062A \u0648\u0635\u0648\u0635 R7 \u0627\u0644\u0645\u062F\u062E\u0646 \u0641\u064A \u062E\u0628\u0632 \u0628\u0631\u064A\u0648\u0634 \u0645\u062D\u0645\u0651\u0635 \u0628\u0627\u0644\u0632\u0628\u062F\u0629.",
    price: 42,
    originalPrice: 48,
    calories: 790,
    prepMinutes: 14,
    rating: 4.9,
    reviewCount: 418,
    imageUrl: R7_IMAGES.smash,
    tags: ["beef", "bestseller", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0628\u064A\u0636", "\u062E\u0631\u062F\u0644"],
    available: true,
    isFeatured: true,
    isFlashOffer: true,
    comboUpsellIds: ["item-loaded-fries", "item-salted-caramel-shake", "item-honey-wings"],
    timeAffinity: ["lunch", "dinner", "latenight"],
    modifiers: BURGER_MODIFIERS
  },
  {
    id: "item-crispy-fire-chicken",
    categoryId: "cat-chicken",
    slug: "crispy-fire-chicken",
    nameAr: "\u0643\u0631\u0633\u0628\u064A \u0641\u0627\u064A\u0631 \u062A\u0634\u064A\u0643\u0646",
    nameEn: "Crispy Fire Chicken",
    descriptionAr: "\u0635\u062F\u0631 \u062F\u062C\u0627\u062C \u0645\u062A\u0628\u0644 \u0628\u0627\u0644\u0628\u062A\u0631\u0645\u064A\u0644\u0643 \u0648\u0645\u0642\u0644\u064A \u0628\u0642\u0631\u0645\u0634\u0629 \u0630\u0647\u0628\u064A\u0629 \u0645\u0636\u0627\u0639\u0641\u0629 \u0645\u0639 \u0643\u0648\u0644\u0633\u0644\u0648 \u0628\u0646\u0641\u0633\u062C\u064A\u060C \u0647\u0627\u0644\u0628\u064A\u0646\u0648 \u0637\u0627\u0632\u062C \u0648\u0623\u064A\u0648\u0644\u064A \u0627\u0644\u0628\u0627\u0628\u0631\u064A\u0643\u0627 \u0627\u0644\u0645\u062F\u062E\u0646.",
    price: 36,
    calories: 680,
    prepMinutes: 12,
    rating: 4.8,
    reviewCount: 312,
    imageUrl: R7_IMAGES.chicken,
    tags: ["chicken", "spicy", "bestseller", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0628\u064A\u0636"],
    available: true,
    isFeatured: true,
    comboUpsellIds: ["item-loaded-fries", "item-salted-caramel-shake"],
    timeAffinity: ["lunch", "dinner"],
    modifiers: CHICKEN_MODIFIERS
  },
  {
    id: "item-truffle-mushroom",
    categoryId: "cat-smash",
    slug: "truffle-mushroom-beef",
    nameAr: "\u062A\u0631\u0627\u0641\u0644 \u0645\u0634\u0631\u0648\u0645 \u0633\u0648\u064A\u0633\u0631\u064A",
    nameEn: "Truffle Mushroom Swiss",
    descriptionAr: "\u0642\u0637\u0639\u0629 \u0644\u062D\u0645 \u0641\u0627\u062E\u0631\u0629 \u0645\u0634\u0648\u064A\u0629 \u0639\u0644\u0649 \u0627\u0644\u0644\u0647\u0628 \u0645\u0639 \u062C\u0628\u0646\u0629 \u0633\u0648\u064A\u0633\u0631\u064A\u0629 \u0628\u064A\u0636\u0627\u0621\u060C \u0641\u0637\u0631 \u0628\u0631\u064A \u0645\u062D\u0645\u0651\u0635 \u0628\u0635\u0648\u0635 \u0627\u0644\u062A\u0631\u0627\u0641\u0644 \u0627\u0644\u0643\u0631\u064A\u0645\u064A \u0648\u0628\u0635\u0644 \u0645\u0642\u0631\u0645\u0634.",
    price: 49,
    calories: 820,
    prepMinutes: 16,
    rating: 4.9,
    reviewCount: 204,
    imageUrl: R7_IMAGES.truffle,
    tags: ["beef", "gourmet", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0628\u064A\u0636"],
    available: true,
    isFeatured: true,
    comboUpsellIds: ["item-loaded-fries", "item-salted-caramel-shake"],
    timeAffinity: ["dinner", "latenight"],
    modifiers: BURGER_MODIFIERS
  },
  {
    id: "item-loaded-fries",
    categoryId: "cat-sides",
    slug: "r7-loaded-cheddar-fries",
    nameAr: "\u0641\u0631\u0627\u064A\u0632 R7 \u0627\u0644\u0645\u062D\u0645\u0651\u0644\u0629 \u0628\u0627\u0644\u0634\u064A\u062F\u0631",
    nameEn: "R7 Loaded Cheddar Fries",
    descriptionAr: "\u0628\u0637\u0627\u0637\u0633 \u0630\u0647\u0628\u064A\u0629 \u0628\u0642\u0634\u0631\u062A\u0647\u0627 \u0645\u063A\u0637\u0627\u0629 \u0628\u0635\u0648\u0635 \u0627\u0644\u0634\u064A\u062F\u0631 \u0627\u0644\u062F\u0627\u0641\u0626\u060C \u0642\u0637\u0639 \u0627\u0644\u0644\u062D\u0645 \u0627\u0644\u0645\u062F\u062E\u0646 \u0627\u0644\u0645\u0643\u0631\u0645\u0644\u0629\u060C \u0634\u0631\u0627\u0626\u062D \u0627\u0644\u0647\u0627\u0644\u0628\u064A\u0646\u0648 \u0645\u0639 \u062F\u064A\u0628 R7 \u0627\u0644\u0623\u062D\u0645\u0631.",
    price: 24,
    calories: 540,
    prepMinutes: 8,
    rating: 4.8,
    reviewCount: 289,
    imageUrl: R7_IMAGES.fries,
    tags: ["sides", "spicy", "bestseller", "halal"],
    allergens: ["\u062D\u0644\u064A\u0628"],
    available: true,
    comboUpsellIds: ["item-r7-double-smash", "item-salted-caramel-shake"],
    timeAffinity: ["lunch", "dinner", "latenight"],
    modifiers: SIDE_MODIFIERS
  },
  {
    id: "item-honey-wings",
    categoryId: "cat-sides",
    slug: "fiery-honey-wings",
    nameAr: "\u0623\u062C\u0646\u062D\u0629 \u062A\u0634\u064A\u0644\u064A \u0639\u0633\u0644 \u0645\u0642\u0631\u0645\u0634\u0629 (8 \u0642\u0637\u0639)",
    nameEn: "Fiery Honey-Chili Wings (8 pcs)",
    descriptionAr: "\u0623\u062C\u0646\u062D\u0629 \u062F\u062C\u0627\u062C \u0645\u0642\u0631\u0645\u0634\u0629 \u0645\u063A\u0637\u0627\u0629 \u0628\u0635\u0644\u0635\u0629 \u0627\u0644\u0641\u0644\u0641\u0644 \u0627\u0644\u062D\u0627\u0631 \u0648\u0627\u0644\u0639\u0633\u0644 \u0627\u0644\u0637\u0628\u064A\u0639\u064A \u0645\u0639 \u0633\u0645\u0633\u0645 \u0645\u062D\u0645\u0651\u0635 \u0648\u0628\u0635\u0644 \u0623\u062E\u0636\u0631 \u0648\u062F\u064A\u0628 \u0631\u0627\u0646\u0634 \u0628\u0627\u0631\u062F.",
    price: 32,
    originalPrice: 38,
    calories: 610,
    prepMinutes: 13,
    rating: 4.7,
    reviewCount: 176,
    imageUrl: R7_IMAGES.wings,
    tags: ["chicken", "spicy", "sides", "halal"],
    allergens: ["\u0633\u0645\u0633\u0645", "\u062D\u0644\u064A\u0628"],
    available: true,
    isFlashOffer: true,
    comboUpsellIds: ["item-loaded-fries", "item-salted-caramel-shake"],
    timeAffinity: ["dinner", "latenight"],
    modifiers: SIDE_MODIFIERS
  },
  {
    id: "item-salted-caramel-shake",
    categoryId: "cat-drinks",
    slug: "salted-caramel-cocoa-shake",
    nameAr: "\u0645\u064A\u0644\u0643 \u0634\u064A\u0643 \u0643\u0631\u0627\u0645\u064A\u0644 \u0645\u0645\u0644\u062D \u0648\u0643\u0627\u0643\u0627\u0648",
    nameEn: "Salted Caramel & Cocoa Shake",
    descriptionAr: "\u0634\u064A\u0643 \u0643\u062B\u064A\u0641 \u0645\u062D\u0636\u0651\u0631 \u0645\u0646 \u0622\u064A\u0633 \u0643\u0631\u064A\u0645 \u0627\u0644\u0641\u0627\u0646\u064A\u0644\u0627 \u0627\u0644\u0637\u0628\u064A\u0639\u064A\u060C \u0634\u0648\u0643\u0648\u0644\u0627\u062A\u0629 \u062F\u0627\u0643\u0646\u0629\u060C \u0643\u0631\u0627\u0645\u064A\u0644 \u0645\u0645\u0644\u062D\u060C \u0643\u0631\u064A\u0645\u0629 \u0645\u062E\u0641\u0648\u0642\u0629 \u0648\u0628\u0633\u0643\u0648\u064A\u062A \u0643\u0627\u0643\u0627\u0648 \u0645\u062C\u0631\u0648\u0634.",
    price: 22,
    calories: 460,
    prepMinutes: 5,
    rating: 4.9,
    reviewCount: 194,
    imageUrl: R7_IMAGES.shake,
    tags: ["sweet", "vegetarian", "drinks"],
    allergens: ["\u062D\u0644\u064A\u0628", "\u0642\u0645\u062D"],
    available: true,
    comboUpsellIds: ["item-r7-double-smash", "item-loaded-fries"],
    timeAffinity: ["lunch", "dinner", "latenight"],
    modifiers: [
      { id: "mod-extra-cream", nameAr: "\u0643\u0631\u064A\u0645\u0629 \u0645\u062E\u0641\u0648\u0642\u0629 \u0625\u0636\u0627\u0641\u064A\u0629", nameEn: "Extra Whipped Cream", price: 3, group: "addon" },
      { id: "mod-less-sugar", nameAr: "\u0633\u0643\u0631 \u0623\u0642\u0644", nameEn: "Less Sugar", price: 0, group: "exclusion" }
    ]
  },
  {
    id: "item-night-combo",
    categoryId: "cat-combos",
    slug: "r7-night-smash-combo",
    nameAr: "\u0643\u0648\u0645\u0628\u0648 \u0627\u0644\u0633\u0647\u0631\u0629 \u0644\u0634\u062E\u0635\u064A\u0646",
    nameEn: "R7 Duo Night Combo",
    descriptionAr: "\u062F\u0628\u0644 \u0633\u0645\u0627\u0634 R7 + \u0643\u0631\u0633\u0628\u064A \u0641\u0627\u064A\u0631 \u062A\u0634\u064A\u0643\u0646 + \u0641\u0631\u0627\u064A\u0632 \u0645\u062D\u0645\u0651\u0644\u0629 \u0628\u0627\u0644\u0634\u064A\u062F\u0631 + 2 \u0645\u064A\u0644\u0643 \u0634\u064A\u0643 \u0643\u0631\u0627\u0645\u064A\u0644 \u0645\u0645\u0644\u062D \u0628\u0633\u0639\u0631 \u062A\u0648\u0641\u064A\u0631 \u062E\u0627\u0635.",
    price: 98,
    originalPrice: 124,
    calories: 1920,
    prepMinutes: 18,
    rating: 5,
    reviewCount: 163,
    imageUrl: R7_IMAGES.smash,
    tags: ["combo", "bestseller", "beef", "chicken", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0628\u064A\u0636", "\u062E\u0631\u062F\u0644"],
    available: true,
    isFeatured: true,
    isFlashOffer: true,
    comboUpsellIds: ["item-honey-wings"],
    timeAffinity: ["dinner", "latenight"],
    modifiers: BURGER_MODIFIERS.slice(0, 6)
  },
  {
    id: "item-triple-cheese-combo",
    categoryId: "cat-combos",
    slug: "triple-cheese-solo-combo",
    nameAr: "\u0643\u0648\u0645\u0628\u0648 \u0627\u0644\u062A\u0631\u0627\u0641\u0644 \u0627\u0644\u0641\u0631\u062F\u064A",
    nameEn: "Truffle Solo Combo",
    descriptionAr: "\u062A\u0631\u0627\u0641\u0644 \u0645\u0634\u0631\u0648\u0645 \u0633\u0648\u064A\u0633\u0631\u064A + \u0628\u0637\u0627\u0637\u0633 \u0645\u062D\u0645\u0651\u0644\u0629 \u0628\u0627\u0644\u0634\u064A\u062F\u0631 \u062D\u062C\u0645 \u0648\u0633\u0637 + \u0645\u0634\u0631\u0648\u0628 \u0628\u0627\u0631\u062F \u0645\u0646 \u0627\u062E\u062A\u064A\u0627\u0631\u0643 \u0623\u0648 \u0634\u064A\u0643 \u0635\u063A\u064A\u0631.",
    price: 68,
    originalPrice: 79,
    calories: 1280,
    prepMinutes: 15,
    rating: 4.8,
    reviewCount: 129,
    imageUrl: R7_IMAGES.truffle,
    tags: ["combo", "beef", "gourmet", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0628\u064A\u0636"],
    available: true,
    comboUpsellIds: ["item-honey-wings", "item-salted-caramel-shake"],
    timeAffinity: ["lunch", "dinner"],
    modifiers: BURGER_MODIFIERS.slice(0, 6)
  },
  {
    id: "item-wings-feast-combo",
    categoryId: "cat-combos",
    slug: "crispy-wings-party-box",
    nameAr: "\u0628\u0648\u0643\u0633 \u0627\u0644\u062C\u0645\u0639\u0629 \u0627\u0644\u0645\u0642\u0631\u0645\u0634",
    nameEn: "Crispy Wings & Burger Box",
    descriptionAr: "\u0628\u0631\u062C\u0631 \u0643\u0631\u0633\u0628\u064A \u0641\u0627\u064A\u0631 \u062A\u0634\u064A\u0643\u0646 + 8 \u0642\u0637\u0639 \u0623\u062C\u0646\u062D\u0629 \u062A\u0634\u064A\u0644\u064A \u0639\u0633\u0644 + \u0641\u0631\u0627\u064A\u0632 \u0634\u064A\u062F\u0631 \u0643\u0628\u064A\u0631\u0629 \u0645\u0639 \u0635\u0648\u0635\u064A\u0646 \u0631\u0627\u0646\u0634 \u0648R7.",
    price: 78,
    originalPrice: 92,
    calories: 1640,
    prepMinutes: 17,
    rating: 4.9,
    reviewCount: 108,
    imageUrl: R7_IMAGES.wings,
    tags: ["combo", "chicken", "spicy", "halal"],
    allergens: ["\u0642\u0645\u062D", "\u062D\u0644\u064A\u0628", "\u0633\u0645\u0633\u0645", "\u0628\u064A\u0636"],
    available: true,
    comboUpsellIds: ["item-salted-caramel-shake"],
    timeAffinity: ["lunch", "dinner", "latenight"],
    modifiers: CHICKEN_MODIFIERS
  }
];
var CO_OCCURRENCE_MAP = {
  "item-r7-double-smash": [
    { itemId: "item-loaded-fries", weight: 0.94, reasonAr: "\u064A\u0637\u0644\u0628\u0647\u0627 78% \u0645\u0639 \u062F\u0628\u0644 \u0633\u0645\u0627\u0634" },
    { itemId: "item-salted-caramel-shake", weight: 0.86, reasonAr: "\u062A\u0648\u0627\u0632\u0646 \u0645\u062B\u0627\u0644\u064A \u0645\u0639 \u0637\u0639\u0645 \u0627\u0644\u0644\u062D\u0645 \u0627\u0644\u0645\u062F\u062E\u0646" },
    { itemId: "item-honey-wings", weight: 0.78, reasonAr: "\u0625\u0636\u0627\u0641\u0629 \u0645\u0634\u0627\u0631\u0643\u0629 \u0645\u062D\u0628\u0648\u0628\u0629" }
  ],
  "item-crispy-fire-chicken": [
    { itemId: "item-loaded-fries", weight: 0.91, reasonAr: "\u062B\u0646\u0627\u0626\u064A \u0627\u0644\u0642\u0631\u0645\u0634\u0629 \u0627\u0644\u0623\u0643\u062B\u0631 \u0637\u0644\u0628\u0627\u064B" },
    { itemId: "item-salted-caramel-shake", weight: 0.89, reasonAr: "\u064A\u0628\u0631\u0651\u062F \u062D\u0631\u0627\u0631\u0629 \u0627\u0644\u0628\u0627\u0628\u0631\u064A\u0643\u0627 \u0648\u0627\u0644\u0647\u0627\u0644\u0628\u064A\u0646\u0648" },
    { itemId: "item-honey-wings", weight: 0.75, reasonAr: "\u0644\u0639\u0634\u0627\u0642 \u0627\u0644\u062F\u062C\u0627\u062C \u0627\u0644\u0645\u0642\u0631\u0645\u0634 \u0627\u0644\u062D\u0627\u0631" }
  ],
  "item-truffle-mushroom": [
    { itemId: "item-loaded-fries", weight: 0.85, reasonAr: "\u0645\u0642\u0628\u0644\u0627\u062A \u0645\u062B\u0627\u0644\u064A\u0629 \u0628\u062C\u0627\u0646\u0628 \u0627\u0644\u062A\u0631\u0627\u0641\u0644" },
    { itemId: "item-salted-caramel-shake", weight: 0.82, reasonAr: "\u062E\u062A\u0627\u0645 \u062D\u0644\u0648 \u0641\u0627\u062E\u0631 \u0644\u0644\u0648\u062C\u0628\u0629" }
  ],
  "item-loaded-fries": [
    { itemId: "item-r7-double-smash", weight: 0.92, reasonAr: "\u0623\u0634\u0647\u0631 \u0628\u0631\u062C\u0631 \u064A\u0643\u062A\u0645\u0644 \u0645\u0639 \u0647\u0630\u0647 \u0627\u0644\u0628\u0637\u0627\u0637\u0633" },
    { itemId: "item-salted-caramel-shake", weight: 0.83, reasonAr: "\u0623\u0636\u0641 \u0634\u064A\u0643 \u0628\u0627\u0631\u062F \u0644\u0625\u0643\u0645\u0627\u0644 \u0627\u0644\u0648\u062C\u0628\u0629" }
  ],
  "item-honey-wings": [
    { itemId: "item-salted-caramel-shake", weight: 0.9, reasonAr: "\u0645\u0645\u062A\u0627\u0632 \u0628\u0639\u062F \u0623\u062C\u0646\u062D\u0629 \u0627\u0644\u062A\u0634\u064A\u0644\u064A \u0627\u0644\u062D\u0627\u0631\u0629" },
    { itemId: "item-r7-double-smash", weight: 0.8, reasonAr: "\u062D\u0648\u0651\u0644 \u0637\u0644\u0628\u0643 \u0644\u0648\u062C\u0628\u0629 \u0645\u0634\u0628\u0639\u0629" }
  ],
  "item-salted-caramel-shake": [
    { itemId: "item-r7-double-smash", weight: 0.84, reasonAr: "\u062B\u0646\u0627\u0626\u064A \u0627\u0644\u0633\u0647\u0631\u0629 \u0627\u0644\u0645\u0641\u0636\u0644" },
    { itemId: "item-loaded-fries", weight: 0.79, reasonAr: "\u0645\u0632\u064A\u062C \u062D\u0644\u0648 \u0648\u0645\u0627\u0644\u062D \u0644\u0627 \u064A\u064F\u0642\u0627\u0648\u0645" }
  ]
};
var COUPONS = [
  {
    code: "R7WELCOME",
    titleAr: "\u062E\u0635\u0645 \u062A\u0631\u062D\u064A\u0628\u064A 20%",
    descriptionAr: "\u062E\u0635\u0645 20% \u0639\u0644\u0649 \u0637\u0644\u0628\u0643 \u0627\u0644\u0623\u0648\u0644 \u0628\u062D\u062F \u0623\u0642\u0635\u0649 \u20AA25 (\u0627\u0644\u062D\u062F \u0627\u0644\u0623\u062F\u0646\u0649 \u20AA40)",
    discountType: "percent",
    value: 20,
    minOrder: 40,
    maxDiscount: 25,
    expiresAt: "2027-03-31",
    active: true
  },
  {
    code: "R7COMBO15",
    titleAr: "\u0648\u0641\u0631 \u20AA15 \u0639\u0644\u0649 \u0627\u0644\u0648\u062C\u0628\u0627\u062A",
    descriptionAr: "\u062E\u0635\u0645 \u062B\u0627\u0628\u062A \u0628\u0642\u064A\u0645\u0629 \u20AA15 \u0639\u0646\u062F \u0627\u0644\u0637\u0644\u0628 \u0628\u0642\u064A\u0645\u0629 \u20AA75 \u0623\u0648 \u0623\u0643\u062B\u0631",
    discountType: "fixed",
    value: 15,
    minOrder: 75,
    expiresAt: "2027-02-28",
    active: true
  },
  {
    code: "FREEDEL",
    titleAr: "\u062A\u0648\u0635\u064A\u0644 \u0645\u062C\u0627\u0646\u064A \u0641\u0648\u0631\u064A",
    descriptionAr: "\u062A\u0648\u0635\u064A\u0644 \u0645\u062C\u0627\u0646\u064A \u0628\u0627\u0644\u0643\u0627\u0645\u0644 \u0644\u0623\u064A \u0637\u0644\u0628 \u0628\u0642\u064A\u0645\u0629 \u20AA50 \u0623\u0648 \u0623\u0643\u062B\u0631",
    discountType: "free_delivery",
    value: 12,
    minOrder: 50,
    expiresAt: "2027-01-31",
    active: true
  },
  {
    code: "NIGHT20",
    titleAr: "\u0639\u0631\u0636 \u0627\u0644\u0633\u0647\u0631\u0629 \u0627\u0644\u0644\u064A\u0644\u064A",
    descriptionAr: "\u062E\u0635\u0645 15% \u0639\u0644\u0649 \u0637\u0644\u0628\u0627\u062A \u0627\u0644\u0645\u0633\u0627\u0621 \u0628\u0639\u062F \u0627\u0644\u0633\u0627\u0639\u0629 8 \u0645\u0633\u0627\u0621\u064B",
    discountType: "percent",
    value: 15,
    minOrder: 60,
    maxDiscount: 30,
    expiresAt: "2027-06-30",
    active: true
  }
];
var DEFAULT_ADDRESSES = [
  {
    id: "addr-home",
    labelAr: "\u0627\u0644\u0645\u0646\u0632\u0644 \u2014 \u0631\u0641\u064A\u062F\u064A\u0627",
    city: "\u0646\u0627\u0628\u0644\u0633",
    street: "\u0634\u0627\u0631\u0639 \u0631\u0641\u064A\u062F\u064A\u0627 \u0627\u0644\u0631\u0626\u064A\u0633\u064A\u060C \u0642\u0631\u0628 \u062F\u0648\u0627\u0631 \u0627\u0644\u0623\u0643\u0627\u062F\u064A\u0645\u064A\u0629",
    building: "\u0639\u0645\u0627\u0631\u0629 \u0627\u0644\u0646\u0648\u0631 14",
    floor: "\u0627\u0644\u0637\u0627\u0628\u0642 \u0627\u0644\u062B\u0627\u0644\u062B\u060C \u0634\u0642\u0629 7",
    notes: "\u0627\u0644\u0631\u062C\u0627\u0621 \u0627\u0644\u0627\u062A\u0635\u0627\u0644 \u0639\u0646\u062F \u0627\u0644\u0628\u0648\u0627\u0628\u0629 \u0627\u0644\u0631\u0626\u064A\u0633\u064A\u0629",
    lat: 32.2228,
    lng: 35.2396,
    isDefault: true
  },
  {
    id: "addr-work",
    labelAr: "\u0627\u0644\u0645\u0643\u062A\u0628 \u2014 \u0634\u0627\u0631\u0639 \u0633\u0641\u064A\u0627\u0646",
    city: "\u0646\u0627\u0628\u0644\u0633",
    street: "\u0634\u0627\u0631\u0639 \u0633\u0641\u064A\u0627\u0646 \u0627\u0644\u0631\u0626\u064A\u0633\u064A\u060C \u0628\u0631\u062C \u0627\u0644\u0623\u0639\u0645\u0627\u0644",
    building: "\u0645\u0628\u0646\u0649 22",
    floor: "\u0627\u0644\u0637\u0627\u0628\u0642 \u0627\u0644\u0633\u0627\u062F\u0633",
    notes: "\u0627\u0644\u062A\u0633\u0644\u064A\u0645 \u0641\u064A \u0627\u0644\u0627\u0633\u062A\u0642\u0628\u0627\u0644 \u0627\u0644\u0623\u0631\u0636\u064A",
    lat: 32.2218,
    lng: 35.2602
  }
];
var BASE_DELIVERY_FEE = 12;
var FREE_DELIVERY_THRESHOLD = 120;
var INITIAL_PAST_ORDERS = [
  {
    id: "ord-r7-1041",
    orderNumber: "R7-1041",
    status: "delivered",
    items: [
      {
        uid: "seed-item-1",
        menuItem: MENU_ITEMS[0],
        quantity: 1,
        spiceLevel: "medium",
        selectedModifiers: [BURGER_MODIFIERS[1], BURGER_MODIFIERS[4]],
        kitchenNote: "\u062E\u0628\u0632 \u0645\u062D\u0645\u0651\u0635 \u0632\u064A\u0627\u062F\u0629",
        unitTotal: 51
      },
      {
        uid: "seed-item-2",
        menuItem: MENU_ITEMS[3],
        quantity: 1,
        spiceLevel: "hot",
        selectedModifiers: [],
        kitchenNote: "",
        unitTotal: 24
      }
    ],
    address: DEFAULT_ADDRESSES[0],
    paymentMethod: "cash",
    subtotal: 75,
    discount: 15,
    deliveryFee: 12,
    total: 72,
    etaMinutes: 0,
    driverName: "\u062E\u0627\u0644\u062F \u0627\u0644\u0646\u062A\u0634\u0629",
    driverPhone: "+970 59 842 1190",
    couponCode: "R7COMBO15",
    createdAt: "2026-12-23T19:40:00Z",
    timeline: [
      { status: "confirmed", titleAr: "\u062A\u0645 \u062A\u0623\u0643\u064A\u062F \u0627\u0644\u0637\u0644\u0628", timestamp: "09:40 \u0645", completed: true },
      { status: "preparing", titleAr: "\u0642\u064A\u062F \u0627\u0644\u062A\u062D\u0636\u064A\u0631 \u0639\u0644\u0649 \u0627\u0644\u0634\u0648\u0627\u064A\u0629", timestamp: "09:44 \u0645", completed: true },
      { status: "out_for_delivery", titleAr: "\u062E\u0631\u062C \u0645\u0639 \u0627\u0644\u0645\u0646\u062F\u0648\u0628 \u062E\u0627\u0644\u062F", timestamp: "09:57 \u0645", completed: true },
      { status: "delivered", titleAr: "\u062A\u0645 \u0627\u0644\u062A\u0648\u0635\u064A\u0644 \u0628\u0646\u062C\u0627\u062D", timestamp: "10:12 \u0645", completed: true }
    ],
    review: {
      foodRating: 5,
      deliveryRating: 5,
      packagingRating: 4,
      driverRating: 5,
      comment: "\u0627\u0644\u0628\u0631\u062C\u0631 \u0648\u0635\u0644 \u0633\u0627\u062E\u0646 \u0648\u0627\u0644\u0635\u0648\u0635 \u0627\u0644\u0645\u062F\u062E\u0646 \u062E\u0631\u0627\u0641\u064A!",
      createdAt: "2026-12-23T20:25:00Z"
    }
  }
];

// server.ts
var __filename = fileURLToPath(import.meta.url);
var __dirname = path.dirname(__filename);
var app = express();
app.use(express.json({ limit: "1mb" }));
var ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY,
  httpOptions: { headers: { "User-Agent": "aistudio-build" } }
});
var idempotencyStore = /* @__PURE__ */ new Map();
var ordersStore = /* @__PURE__ */ new Map();
function getTimeBucket(hour) {
  const h = typeof hour === "number" ? hour : (/* @__PURE__ */ new Date()).getHours();
  if (h >= 6 && h < 12) return "morning";
  if (h >= 12 && h < 17) return "lunch";
  if (h >= 17 && h < 22) return "dinner";
  return "latenight";
}
function validateCouponLogic(codeRaw, subtotal) {
  const code = (codeRaw || "").trim().toUpperCase();
  const coupon = COUPONS.find((c) => c.code === code && c.active);
  if (!coupon) {
    return { valid: false, discount: 0, freeDelivery: false, messageAr: "\u0631\u0645\u0632 \u0627\u0644\u0643\u0648\u0628\u0648\u0646 \u063A\u064A\u0631 \u0635\u0627\u0644\u062D \u0623\u0648 \u0645\u0646\u062A\u0647\u064A \u0627\u0644\u0635\u0644\u0627\u062D\u064A\u0629." };
  }
  if (subtotal < coupon.minOrder) {
    return {
      valid: false,
      coupon,
      discount: 0,
      freeDelivery: false,
      messageAr: `\u0627\u0644\u062D\u062F \u0627\u0644\u0623\u062F\u0646\u0649 \u0644\u062A\u0641\u0639\u064A\u0644 ${coupon.code} \u0647\u0648 \u20AA${coupon.minOrder}. \u0623\u0636\u0641 \u20AA${(coupon.minOrder - subtotal).toFixed(0)} \u0623\u062E\u0631\u0649.`
    };
  }
  if (coupon.discountType === "free_delivery") {
    return {
      valid: true,
      coupon,
      discount: 0,
      freeDelivery: true,
      messageAr: `\u062A\u0645 \u062A\u0641\u0639\u064A\u0644 \u0627\u0644\u062A\u0648\u0635\u064A\u0644 \u0627\u0644\u0645\u062C\u0627\u0646\u064A (${coupon.code})!`
    };
  }
  let discount = coupon.discountType === "percent" ? subtotal * coupon.value / 100 : coupon.value;
  if (coupon.maxDiscount && discount > coupon.maxDiscount) {
    discount = coupon.maxDiscount;
  }
  discount = Math.min(subtotal, Math.round(discount * 100) / 100);
  return {
    valid: true,
    coupon,
    discount,
    freeDelivery: false,
    messageAr: `\u062A\u0645 \u062A\u0637\u0628\u064A\u0642 \u062E\u0635\u0645 \u20AA${discount.toFixed(0)} \u0628\u0646\u062C\u0627\u062D (${coupon.code}).`
  };
}
function computeHomeRecommendations(params) {
  const timeBucket = getTimeBucket(params.hour);
  const favSet = new Set(params.favoriteIds);
  const recentSet = new Set(params.recentOrderIds);
  const prefSet = new Set(params.prefs.map((p) => p.toLowerCase()));
  const scored = MENU_ITEMS.filter((item) => item.available).map((item) => {
    let score = item.rating * 12;
    let reasonAr = "\u0627\u0644\u0623\u0643\u062B\u0631 \u062A\u0642\u064A\u064A\u0645\u0627\u064B \u0641\u064A R7 Burger";
    let strategy = "trending";
    if (item.timeAffinity.includes(timeBucket)) {
      score += 18;
      if (timeBucket === "latenight") {
        reasonAr = "\u0645\u0646\u0627\u0633\u0628 \u062C\u062F\u0627\u064B \u0644\u0637\u0644\u0628 \u0627\u0644\u0633\u0647\u0631\u0629 \u0627\u0644\u0622\u0646";
        strategy = "time_of_day";
      } else if (timeBucket === "dinner") {
        reasonAr = "\u062E\u064A\u0627\u0631 \u0645\u062B\u0627\u0644\u064A \u0644\u0648\u062C\u0628\u0629 \u0627\u0644\u0639\u0634\u0627\u0621";
        strategy = "time_of_day";
      } else if (timeBucket === "lunch") {
        reasonAr = "\u0648\u062C\u0628\u0629 \u063A\u062F\u0627\u0621 \u0633\u0631\u064A\u0639\u0629 \u0648\u0645\u0634\u0628\u0639\u0629";
        strategy = "time_of_day";
      }
    }
    if (item.tags.some((t) => prefSet.has(t))) {
      score += 22;
      reasonAr = "\u064A\u0637\u0627\u0628\u0642 \u062A\u0641\u0636\u064A\u0644\u0627\u062A\u0643 \u0627\u0644\u063A\u0630\u0627\u0626\u064A\u0629";
      strategy = "history";
    }
    if (favSet.has(item.id)) {
      score += 26;
      reasonAr = "\u0645\u0646 \u0648\u062C\u0628\u0627\u062A\u0643 \u0627\u0644\u0645\u0641\u0636\u0644\u0629";
      strategy = "favorite";
    }
    if (recentSet.has(item.id)) {
      score += 15;
      reasonAr = "\u0623\u0639\u062F \u0637\u0644\u0628\u0643 \u0627\u0644\u0645\u0641\u0636\u0644 \u0628\u0636\u063A\u0637\u0629 \u0648\u0627\u062D\u062F\u0629";
      strategy = "history";
    }
    if (item.isFlashOffer) {
      score += 12;
    }
    for (const rid of recentSet) {
      const links = CO_OCCURRENCE_MAP[rid] || [];
      const found = links.find((l) => l.itemId === item.id);
      if (found && !recentSet.has(item.id)) {
        score += found.weight * 25;
        reasonAr = found.reasonAr;
        strategy = "co_occurrence";
      }
    }
    if (item.tags.includes("combo")) {
      score += 8;
    }
    return { item, score: Math.round(score), reasonAr, strategy };
  });
  return scored.sort((a, b) => b.score - a.score).slice(0, 5);
}
app.get("/api/health", (_req, res) => {
  res.json({ status: "ok", service: "r7-burger-api", timestamp: (/* @__PURE__ */ new Date()).toISOString() });
});
app.get("/api/menu", (req, res) => {
  const category = String(req.query.category || "all");
  const q = String(req.query.q || "").trim().toLowerCase();
  const spicyOnly = req.query.spicy === "true";
  const maxPrice = Number(req.query.maxPrice || 0);
  const items = MENU_ITEMS.filter((item) => {
    if (category !== "all" && item.categoryId !== category) return false;
    if (spicyOnly && !item.tags.includes("spicy")) return false;
    if (maxPrice > 0 && item.price > maxPrice) return false;
    if (q) {
      const hay = `${item.nameAr} ${item.nameEn} ${item.descriptionAr} ${item.tags.join(" ")}`.toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
  res.json({ categories: CATEGORIES, items });
});
app.get("/api/coupons", (_req, res) => {
  res.json({ coupons: COUPONS });
});
app.post("/api/coupons/validate", (req, res) => {
  const { code, subtotal } = req.body ?? {};
  const result = validateCouponLogic(String(code || ""), Number(subtotal || 0));
  res.json(result);
});
app.get("/api/recommendations/home", (req, res) => {
  const favoriteIds = String(req.query.favorites || "").split(",").filter(Boolean);
  const recentOrderIds = String(req.query.recentOrders || "").split(",").filter(Boolean);
  const prefs = String(req.query.prefs || "").split(",").filter(Boolean);
  const hour = req.query.hour ? Number(req.query.hour) : void 0;
  const recommendations = computeHomeRecommendations({ favoriteIds, recentOrderIds, prefs, hour });
  res.json({
    timeBucket: getTimeBucket(hour),
    generatedAt: (/* @__PURE__ */ new Date()).toISOString(),
    recommendations
  });
});
app.post("/api/recommendations/cart", (req, res) => {
  const cartItemIds = Array.isArray(req.body?.itemIds) ? req.body.itemIds : [];
  const inCartSet = new Set(cartItemIds);
  const scoreMap = /* @__PURE__ */ new Map();
  for (const id of cartItemIds) {
    const links = CO_OCCURRENCE_MAP[id] || [];
    for (const link of links) {
      if (inCartSet.has(link.itemId)) continue;
      const existing = scoreMap.get(link.itemId);
      if (!existing || link.weight > existing.score) {
        scoreMap.set(link.itemId, { score: link.weight, reasonAr: link.reasonAr });
      }
    }
  }
  let results = [];
  for (const [itemId, meta] of scoreMap.entries()) {
    const item = MENU_ITEMS.find((m) => m.id === itemId && m.available);
    if (item) {
      results.push({
        item,
        score: Math.round(meta.score * 100),
        reasonAr: meta.reasonAr,
        strategy: "co_occurrence"
      });
    }
  }
  if (results.length < 3) {
    for (const item of MENU_ITEMS) {
      if (inCartSet.has(item.id) || results.some((r) => r.item.id === item.id)) continue;
      if (item.tags.includes("sides") || item.tags.includes("sweet") || item.tags.includes("combo")) {
        results.push({
          item,
          score: 70,
          reasonAr: "\u0623\u0643\u0645\u0644 \u0648\u062C\u0628\u062A\u0643 \u0628\u0625\u0636\u0627\u0641\u0629 \u0645\u0642\u0631\u0645\u0634\u0629 \u0623\u0648 \u062D\u0644\u0648\u0629",
          strategy: "combo_upsell"
        });
      }
      if (results.length >= 3) break;
    }
  }
  res.json({
    recommendations: results.sort((a, b) => b.score - a.score).slice(0, 3)
  });
});
app.post("/api/orders", (req, res) => {
  const idempotencyKey = String(req.headers["idempotency-key"] || req.body?.idempotencyKey || "").trim();
  if (idempotencyKey && idempotencyStore.has(idempotencyKey)) {
    res.status(200).json({ order: idempotencyStore.get(idempotencyKey), idempotentReplay: true });
    return;
  }
  const { items, address, paymentMethod, couponCode } = req.body ?? {};
  if (!Array.isArray(items) || items.length === 0) {
    res.status(400).json({ error: "\u0627\u0644\u0633\u0644\u0629 \u0641\u0627\u0631\u063A\u0629. \u0623\u0636\u0641 \u0635\u0646\u0641\u0627\u064B \u0648\u0627\u062D\u062F\u0627\u064B \u0639\u0644\u0649 \u0627\u0644\u0623\u0642\u0644." });
    return;
  }
  if (!address || !address.street) {
    res.status(400).json({ error: "\u064A\u0631\u062C\u0649 \u062A\u062D\u062F\u064A\u062F \u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u062A\u0648\u0635\u064A\u0644." });
    return;
  }
  const subtotal = items.reduce((sum, line) => {
    const dbItem = MENU_ITEMS.find((m) => m.id === line?.menuItem?.id);
    if (!dbItem) return sum;
    const modSum = Array.isArray(line.selectedModifiers) ? line.selectedModifiers.reduce((ms, m) => {
      const validMod = dbItem.modifiers.find((dm) => dm.id === m.id);
      return ms + (validMod ? validMod.price : 0);
    }, 0) : 0;
    const qty = Math.max(1, Math.min(20, Number(line.quantity || 1)));
    return sum + (dbItem.price + modSum) * qty;
  }, 0);
  let discount = 0;
  let freeDelivery = subtotal >= FREE_DELIVERY_THRESHOLD;
  if (couponCode) {
    const couponCheck = validateCouponLogic(String(couponCode), subtotal);
    if (couponCheck.valid) {
      discount = couponCheck.discount;
      if (couponCheck.freeDelivery) freeDelivery = true;
    }
  }
  const deliveryFee = freeDelivery ? 0 : BASE_DELIVERY_FEE;
  const total = Math.max(0, subtotal - discount + deliveryFee);
  const nowTime = (/* @__PURE__ */ new Date()).toLocaleTimeString("ar-PS", { hour: "2-digit", minute: "2-digit" });
  const orderNumber = `R7-${Math.floor(1050 + Math.random() * 8900)}`;
  const orderId = `ord-${Date.now()}`;
  const order = {
    id: orderId,
    orderNumber,
    idempotencyKey: idempotencyKey || void 0,
    status: "confirmed",
    items,
    address,
    paymentMethod: paymentMethod || "cash",
    couponCode: couponCode ? String(couponCode).toUpperCase() : void 0,
    subtotal,
    discount,
    deliveryFee,
    total,
    etaMinutes: 26,
    driverName: "\u0623\u062D\u0645\u062F \u0623\u0628\u0648 \u0639\u064A\u0634\u0629",
    driverPhone: "+970 59 712 4408",
    createdAt: (/* @__PURE__ */ new Date()).toISOString(),
    timeline: [
      { status: "confirmed", titleAr: "\u062A\u0645 \u062A\u0623\u0643\u064A\u062F \u0627\u0644\u0637\u0644\u0628 \u0648\u0625\u0631\u0633\u0627\u0644\u0647 \u0644\u0644\u0645\u0637\u0628\u062E", timestamp: nowTime, completed: true },
      { status: "preparing", titleAr: "\u0642\u064A\u062F \u0627\u0644\u062A\u062D\u0636\u064A\u0631 \u0639\u0644\u0649 \u0627\u0644\u0634\u0648\u0627\u064A\u0629", timestamp: "--:--", completed: false },
      { status: "out_for_delivery", titleAr: "\u062E\u0631\u062C \u0645\u0639 \u0627\u0644\u0645\u0646\u062F\u0648\u0628", timestamp: "--:--", completed: false },
      { status: "delivered", titleAr: "\u062A\u0645 \u0627\u0644\u062A\u0648\u0635\u064A\u0644 \u0628\u0646\u062C\u0627\u062D", timestamp: "--:--", completed: false }
    ]
  };
  ordersStore.set(order.id, order);
  if (idempotencyKey) {
    idempotencyStore.set(idempotencyKey, order);
  }
  res.status(201).json({ order, idempotentReplay: false });
});
app.post("/api/orders/:id/cancel", (req, res) => {
  const order = ordersStore.get(req.params.id);
  const reason = String(req.body?.reason || "\u0637\u0644\u0628 \u0627\u0644\u0639\u0645\u064A\u0644 \u0627\u0644\u0625\u0644\u063A\u0627\u0621").trim();
  if (order) {
    if (order.status === "out_for_delivery" || order.status === "delivered") {
      res.status(409).json({ error: "\u0644\u0627 \u064A\u0645\u0643\u0646 \u0625\u0644\u063A\u0627\u0621 \u0627\u0644\u0637\u0644\u0628 \u0628\u0639\u062F \u062E\u0631\u0648\u062C\u0647 \u0645\u0639 \u0627\u0644\u0645\u0646\u062F\u0648\u0628." });
      return;
    }
    order.status = "cancelled";
    order.cancelReason = reason;
    ordersStore.set(order.id, order);
  }
  res.json({ ok: true, id: req.params.id, status: "cancelled", reason });
});
app.post("/api/orders/:id/advance", (req, res) => {
  const nextStatus = req.body?.status;
  const order = ordersStore.get(req.params.id);
  if (order && nextStatus) {
    order.status = nextStatus;
    const nowTime = (/* @__PURE__ */ new Date()).toLocaleTimeString("ar-PS", { hour: "2-digit", minute: "2-digit" });
    const statusOrder = ["confirmed", "preparing", "out_for_delivery", "delivered"];
    const targetIdx = statusOrder.indexOf(nextStatus);
    order.timeline = order.timeline.map((step, i) => ({
      ...step,
      completed: i <= targetIdx,
      timestamp: i === targetIdx ? nowTime : step.timestamp
    }));
    order.etaMinutes = nextStatus === "preparing" ? 18 : nextStatus === "out_for_delivery" ? 9 : 0;
    ordersStore.set(order.id, order);
  }
  res.json({ ok: true, order });
});
app.get("/api/tracking/:orderId", (req, res) => {
  const progress = Math.max(0, Math.min(1, Number(req.query.progress || 0.35)));
  const startLat = 32.2211;
  const startLng = 35.2544;
  const endLat = 32.2228;
  const endLng = 35.2396;
  res.json({
    orderId: req.params.orderId,
    lat: startLat + (endLat - startLat) * progress,
    lng: startLng + (endLng - startLng) * progress,
    progress,
    etaMinutes: Math.max(1, Math.round((1 - progress) * 20)),
    headingDeg: 225,
    updatedAt: (/* @__PURE__ */ new Date()).toISOString()
  });
});
app.post("/api/ai/chat", async (req, res) => {
  const message = String(req.body?.message || "").trim();
  if (!message) {
    res.status(400).json({ error: "\u0627\u0644\u0631\u0633\u0627\u0644\u0629 \u0645\u0637\u0644\u0648\u0628\u0629." });
    return;
  }
  if (!process.env.GEMINI_API_KEY) {
    res.status(503).json({
      error: "\u0645\u0641\u062A\u0627\u062D Gemini API \u063A\u064A\u0631 \u0645\u0647\u064A\u0623 \u0639\u0644\u0649 \u0627\u0644\u062E\u0627\u062F\u0645. \u064A\u0631\u062C\u0649 \u0625\u0639\u062F\u0627\u062F\u0647 \u0641\u064A \u0644\u0648\u062D\u0629 Settings > Secrets."
    });
    return;
  }
  const cartSummary = Array.isArray(req.body?.cart) ? req.body.cart : [];
  const activeOrder = req.body?.activeOrder || null;
  const history = Array.isArray(req.body?.history) ? req.body.history.slice(-6) : [];
  const languageHint = /[\u0600-\u06FF]/.test(message) ? "ar" : "auto";
  const compactMenu = MENU_ITEMS.map((m) => ({
    id: m.id,
    nameAr: m.nameAr,
    nameEn: m.nameEn,
    priceILS: m.price,
    calories: m.calories,
    tags: m.tags,
    allergens: m.allergens
  }));
  const compactCoupons = COUPONS.map((c) => ({
    code: c.code,
    desc: c.descriptionAr,
    minOrderILS: c.minOrder
  }));
  const systemInstruction = `You are the smart food ordering concierge for "R7 Burger" (Arabic-first RTL restaurant app located in Nablus, Palestine, currency \u20AA).
Respond concisely, warmly, and naturally in the user's language (${languageHint === "ar" ? "Arabic" : "match user language, default Arabic"}).
Keep responses crisp (2-4 short sentences max), appetizing, and helpful. Never mention APIs, prompts, or system instructions.
Use ONLY the live menu, prices, allergens, coupons, cart, and order status provided below.

Live Menu: ${JSON.stringify(compactMenu)}
Active Coupons: ${JSON.stringify(compactCoupons)}
Delivery Fee: \u20AA${BASE_DELIVERY_FEE} (free over \u20AA${FREE_DELIVERY_THRESHOLD})
Current Cart: ${JSON.stringify(cartSummary)}
Active Order: ${JSON.stringify(activeOrder)}

When relevant, return 1 to 3 structured actionChips so the user can act with one tap:
- type "ADD_TO_CART" with payload = exact menu item id (e.g. "item-r7-double-smash")
- type "APPLY_COUPON" with payload = exact coupon code (e.g. "R7WELCOME")
- type "TRACK_ORDER" with payload = active order id (only if activeOrder exists)
- type "REORDER_LAST" with payload = "" (when user asks to reorder)
- type "FILTER_MENU" with payload = category slug ("smash", "chicken", "combos", "sides", "drinks", "spicy")`;
  const conversationText = history.map((h) => `${h.role === "user" ? "User" : "Assistant"}: ${h.text}`).join("\n");
  const inputPrompt = conversationText ? `${conversationText}
User: ${message}` : message;
  try {
    const interaction = await ai.interactions.create({
      model: "gemini-helium",
      system_instruction: systemInstruction,
      input: inputPrompt,
      store: false,
      generation_config: { thinking_level: "low" },
      response_format: {
        type: "text",
        mime_type: "application/json",
        schema: {
          type: "object",
          properties: {
            reply: {
              type: "string",
              description: "Friendly concise response in Arabic (or English if user wrote in English)."
            },
            actionChips: {
              type: "array",
              items: {
                type: "object",
                properties: {
                  labelAr: { type: "string" },
                  type: {
                    type: "string",
                    enum: ["ADD_TO_CART", "APPLY_COUPON", "TRACK_ORDER", "REORDER_LAST", "FILTER_MENU"]
                  },
                  payload: { type: "string" }
                },
                required: ["labelAr", "type", "payload"]
              }
            }
          },
          required: ["reply", "actionChips"]
        }
      }
    });
    const raw = (interaction.output_text || "").trim();
    const parsed = JSON.parse(raw || "{}");
    const chips = Array.isArray(parsed.actionChips) ? parsed.actionChips.slice(0, 3).map((chip, idx) => ({
      id: `chip-${Date.now()}-${idx}`,
      labelAr: String(chip.labelAr || ""),
      type: chip.type,
      payload: String(chip.payload || "")
    })) : [];
    res.json({
      reply: String(parsed.reply || "\u0623\u0647\u0644\u0627\u064B \u0628\u0643 \u0641\u064A R7 Burger! \u0643\u064A\u0641 \u0623\u0633\u0627\u0639\u062F\u0643 \u0641\u064A \u0627\u062E\u062A\u064A\u0627\u0631 \u0648\u062C\u0628\u062A\u0643 \u0627\u0644\u064A\u0648\u0645\u061F"),
      actionChips: chips
    });
  } catch (err) {
    console.error("Gemini AI Chat Error:", err?.message || err);
    res.status(502).json({
      error: "\u062A\u0639\u0630\u0651\u0631 \u0627\u0644\u0627\u062A\u0635\u0627\u0644 \u0628\u0627\u0644\u0645\u0633\u0627\u0639\u062F \u0627\u0644\u0630\u0643\u064A \u062D\u0627\u0644\u064A\u0627\u064B. \u064A\u0631\u062C\u0649 \u0627\u0644\u0645\u062D\u0627\u0648\u0644\u0629 \u0628\u0639\u062F \u0642\u0644\u064A\u0644.",
      details: err?.message
    });
  }
});
var port = Number(process.env.PORT || 3e3);
var isProd = process.env.NODE_ENV === "production";
async function startServer() {
  if (!isProd) {
    const { createServer: createViteServer } = await import("vite");
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa"
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.resolve(__dirname, "dist");
    if (fs.existsSync(distPath)) {
      app.use(express.static(distPath));
      app.get("*", (_req, res) => {
        res.sendFile(path.join(distPath, "index.html"));
      });
    }
  }
  app.listen(port, "0.0.0.0", () => {
    console.log(`R7 Burger server listening on http://localhost:${port}`);
  });
}
startServer();
