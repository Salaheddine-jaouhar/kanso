// GENERATED FILE — do not edit by hand.
// Source: docs/design/kanso_icons.json
// Regenerate: python tool/generate_kanso_icons.py && dart format lib/core/icons

import 'kanso_icon.dart';

/// Every Kanso icon (DESIGN_SYSTEM.md §7). 24×24, round caps and joins.
///
/// Use them with the KansoIcon widget: `KansoIcon(KansoIcons.food)`.
/// Icon names stored in the database (categories, wallets, goals) are
/// looked up with [KansoIcons.byName].
abstract final class KansoIcons {
  /// all headers
  static const back = KansoIconData('back', 'M15 6l-6 6 6 6', strokeWidth: 2);

  /// list rows
  static const chevronRight = KansoIconData(
    'chevronRight',
    'M9 6l6 6-6 6',
    strokeWidth: 2,
  );

  /// selectors, budget pill (2.2)
  static const chevronDown = KansoIconData(
    'chevronDown',
    'M6 9l6 6 6-6',
    strokeWidth: 2,
  );

  /// scan screens; clear-amount uses 2.2
  static const close = KansoIconData(
    'close',
    'M6 6l12 12M18 6L6 18',
    strokeWidth: 2,
  );

  /// buttons; FAB uses 2.4
  static const plus = KansoIconData('plus', 'M12 5v14M5 12h14', strokeWidth: 2);

  /// Recurring paid; colour swatch 2.6
  static const check = KansoIconData(
    'check',
    'M5 12l5 5 9-10',
    strokeWidth: 2.2,
  );

  /// Main, AddTransaction, Welcome
  static const scan = KansoIconData(
    'scan',
    'M4 8V5h3M17 4h3v3M20 16v3h-3M7 20H4v-3M9 9h6M9 12h6M9 15h4',
    strokeWidth: 1.8,
  );

  /// Failed tips
  static const fourEdges = KansoIconData(
    'fourEdges',
    'M4 8V5h3M17 4h3v3M20 16v3h-3M7 20H4v-3',
    strokeWidth: 1.8,
  );

  /// Activity
  static const search = KansoIconData(
    'search',
    'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM20 20l-4-4',
    strokeWidth: 1.8,
  );

  /// Activity filter button
  static const sliders = KansoIconData(
    'sliders',
    'M4 7h9M17 7h3M4 17h3M11 17h9M15 4v6M9 14v6',
    strokeWidth: 1.8,
  );

  /// date fields, Settings month start
  static const calendar = KansoIconData(
    'calendar',
    'M5 6h14v14H5zM5 10h14M9 3v4M15 3v4',
    strokeWidth: 1.8,
  );

  /// note field, Manual, edit name
  static const pencil = KansoIconData(
    'pencil',
    'M4 20l4-1 11-11-3-3L5 16z',
    strokeWidth: 1.8,
  );

  /// Edit button (TransactionDetail)
  static const pencilEdit = KansoIconData(
    'pencilEdit',
    'M4 20l4-1 11-11-3-3L5 16zM14 6l3 3',
    strokeWidth: 2,
  );

  /// Delete button
  static const trash = KansoIconData(
    'trash',
    'M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13M10 11v6M14 11v6',
    strokeWidth: 2,
  );

  /// info notes, About
  static const info = KansoIconData(
    'info',
    'M12 8h.01M11 12h1v5h1M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z',
    strokeWidth: 1.8,
  );

  /// Receipt warning note
  static const warning = KansoIconData(
    'warning',
    'M12 4l9 16H3zM12 10v4M12 17h.01',
    strokeWidth: 1.8,
  );

  /// Totals don't match card
  static const warningBold = KansoIconData(
    'warningBold',
    'M12 8v5M12 16.5h.01M12 3l10 18H2z',
    strokeWidth: 2,
  );

  /// Failed badge
  static const exclamation = KansoIconData(
    'exclamation',
    'M12 7v6M12 17h.01',
    strokeWidth: 2.4,
  );

  /// 'Needs you' receipt item
  static const question = KansoIconData(
    'question',
    'M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 .9-1 1.7M12 17h.01',
    strokeWidth: 1.8,
  );

  /// Transfer swap button
  static const swapVertical = KansoIconData(
    'swapVertical',
    'M8 5v14M8 5L4 9M16 19V5M16 19l4-4',
    strokeWidth: 2,
  );

  /// transfer rows; type switch (2)
  static const transfer = KansoIconData(
    'transfer',
    'M4 9h14l-3-3M20 15H6l3 3',
    strokeWidth: 1.8,
  );

  /// type switch Income
  static const incomeArrow = KansoIconData(
    'incomeArrow',
    'M12 5v13M6 13l6 6 6-6',
    strokeWidth: 2,
  );

  /// type switch Expense
  static const expenseArrow = KansoIconData(
    'expenseArrow',
    'M7 17L17 7M9 7h8v8',
    strokeWidth: 2,
  );

  /// Export this report
  /// Up arrow of the Backup board ("Back up now", "Back up weekly"). Not in
  /// kanso_icons.json: drawn as [incomeArrow] turned upside down [M9].
  static const upArrow = KansoIconData(
    'upArrow',
    'M12 19V6M6 11l6-6 6 6',
    strokeWidth: 2,
  );

  static const download = KansoIconData(
    'download',
    'M12 4v11M7 11l5 5 5-5M5 20h14',
    strokeWidth: 2,
  );

  /// Categories reorder
  static const dragHandle = KansoIconData(
    'dragHandle',
    'M9 7h.01M15 7h.01M9 12h.01M15 12h.01M9 17h.01M15 17h.01',
    strokeWidth: 3,
  );

  /// Privacy hide amounts
  static const eye = KansoIconData(
    'eye',
    'M2 12s4-7 10-7 10 7 10 7-4 7-10 7-10-7-10-7zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
    strokeWidth: 1.8,
  );

  /// bottom bar More
  static const moreDots = KansoIconData(
    'moreDots',
    'M3 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0zM10 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0zM17 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
    strokeWidth: 0,
    filled: true,
  );

  /// bottom bar (also category Home in grids)
  static const homeNav = KansoIconData(
    'homeNav',
    'M4 11l8-7 8 7M6 10v10h12V10',
    strokeWidth: 1.9,
  );

  /// bottom bar; Reading step 3 (1.8)
  static const activityNav = KansoIconData(
    'activityNav',
    'M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01',
    strokeWidth: 1.9,
  );

  /// bottom bar
  static const budgetNav = KansoIconData(
    'budgetNav',
    'M12 3v9h9a9 9 0 1 1-9-9z',
    strokeWidth: 1.9,
  );

  /// Capture
  static const flash = KansoIconData(
    'flash',
    'M13 3L6 14h5l-1 7 7-11h-5z',
    strokeWidth: 1.9,
  );

  /// Capture
  static const gallery = KansoIconData(
    'gallery',
    'M4 5h16v14H4zM4 16l5-5 4 4 3-3 4 4M9 9h.01',
    strokeWidth: 1.8,
  );

  /// Reading step 1
  static const camera = KansoIconData(
    'camera',
    'M4 8h3l2-3h6l2 3h3v11H4zM12 10a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7z',
    strokeWidth: 1.8,
  );

  /// Reading step 2
  static const store = KansoIconData(
    'store',
    'M4 9l1-5h14l1 5M4 9h16M5 9v11h14V9M10 20v-5h4v5',
    strokeWidth: 1.8,
  );

  /// Reading step 4; income Sales
  static const tag = KansoIconData(
    'tag',
    'M3 12V4h8l10 10-8 8zM7.5 8h.01',
    strokeWidth: 1.8,
  );

  /// Failed tip 'Use good light'
  static const sun = KansoIconData(
    'sun',
    'M12 4v2M12 18v2M4 12h2M18 12h2M6.3 6.3l1.4 1.4M16.3 16.3l1.4 1.4M6.3 17.7l1.4-1.4M16.3 7.7l1.4-1.4M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8z',
    strokeWidth: 1.8,
  );

  /// Failed tip 'Lay it flat'
  static const flatLay = KansoIconData(
    'flatLay',
    'M4 7h16v10H4zM8 7v10',
    strokeWidth: 1.8,
  );

  /// category Bills; scanned-mark in Activity
  static const receipt = KansoIconData(
    'receipt',
    'M7 3h10v18l-2-1.5-3 1.5-3-1.5L7 21zM10 8h4M10 12h4',
    strokeWidth: 1.8,
  );

  /// TransactionDetail Note row
  static const note = KansoIconData(
    'note',
    'M6 4h12v16H6zM9 9h6M9 13h6',
    strokeWidth: 1.8,
  );

  /// TransactionDetail merchant icon (Migros)
  static const cart = KansoIconData(
    'cart',
    'M4 5h2l2 10h10l2-7H7M10 20h.01M17 20h.01',
    strokeWidth: 1.8,
  );

  /// More: Reports
  static const bars = KansoIconData(
    'bars',
    'M5 20V10M12 20V4M19 20v-7',
    strokeWidth: 1.8,
  );

  /// More: Savings goals; goal rows
  static const target = KansoIconData(
    'target',
    'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8z',
    strokeWidth: 1.8,
  );

  /// More: Debts
  static const banknote = KansoIconData(
    'banknote',
    'M3 7h18v10H3zM12 10a2 2 0 1 0 0 4 2 2 0 0 0 0-4z',
    strokeWidth: 1.8,
  );

  /// More: Recurring payments
  static const cycle = KansoIconData(
    'cycle',
    'M4 12a8 8 0 0 1 14-5.3M20 4v4h-4M20 12a8 8 0 0 1-14 5.3M4 20v-4h4',
    strokeWidth: 1.8,
  );

  /// More: Categories
  static const grid = KansoIconData(
    'grid',
    'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z',
    strokeWidth: 1.8,
  );

  /// More: Settings; Activity 'Servo motors' (Parts)
  static const gear = KansoIconData(
    'gear',
    'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19 12h2M3 12h2M12 3v2M12 19v2M17 7l1.5-1.5M5.5 18.5L7 17M17 17l1.5 1.5M5.5 5.5L7 7',
    strokeWidth: 1.8,
  );

  /// Settings: Currency
  static const lira = KansoIconData(
    'lira',
    'M9 4v14l7-3M9 10l7-3M7 21h0',
    strokeWidth: 1.8,
  );

  /// Settings: Language
  static const language = KansoIconData(
    'language',
    'M4 5h9M8.5 3v2M6 5c0 4 3 7 6 8M12 5c-1 4-4 7-7 8M13 20l4-9 4 9M14.5 17h5',
    strokeWidth: 1.8,
  );

  /// Settings: Reminders
  static const bell = KansoIconData(
    'bell',
    'M6 16V11a6 6 0 0 1 12 0v5l2 2H4zM10 21h4',
    strokeWidth: 1.8,
  );

  /// Settings: Backup
  static const cloud = KansoIconData(
    'cloud',
    'M7 18a4 4 0 0 1-.5-8A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9z',
    strokeWidth: 1.8,
  );

  /// Settings/Privacy: lock
  static const lock = KansoIconData(
    'lock',
    'M6 11h12v9H6zM8 11V8a4 4 0 0 1 8 0v3',
    strokeWidth: 1.8,
  );

  /// Settings: Export my data
  static const fileExport = KansoIconData(
    'fileExport',
    'M6 3h9l4 4v14H6zM14 3v5h5',
    strokeWidth: 1.8,
  );

  /// Settings data stays; Welcome; goal icon
  static const shield = KansoIconData(
    'shield',
    'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z',
    strokeWidth: 1.8,
  );

  /// Debts: person
  static const person = KansoIconData(
    'person',
    'M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-4 3.5-7 8-7s8 3 8 7',
    strokeWidth: 1.8,
  );

  /// Main bank; Loan
  static const bank = KansoIconData(
    'bank',
    'M3 10l9-6 9 6M5 10v8M9 10v8M15 10v8M19 10v8M3 20h18',
    strokeWidth: 1.8,
  );

  /// Savings; Reports Saved
  static const savingsJar = KansoIconData(
    'savingsJar',
    'M8 4h8M7 7h10v13H7zM10 13h4',
    strokeWidth: 1.8,
  );

  /// Cash; More featured card; Welcome; income Allowance
  static const cashWallet = KansoIconData(
    'cashWallet',
    'M4 7h15v12H4zM4 7l12-3v3M15 13h4',
    strokeWidth: 1.8,
  );

  /// wallet icon 'project'
  static const robotWallet = KansoIconData(
    'robotWallet',
    'M6 8h12v10H6zM12 4v4M9 13h.01M15 13h.01',
    strokeWidth: 1.8,
  );

  /// wallet icon picker
  static const hammer = KansoIconData(
    'hammer',
    'M4 20l8-8M10 6l4-3 5 5-3 4z',
    strokeWidth: 1.8,
  );

  /// wallet/goal/category icon
  static const plane = KansoIconData(
    'plane',
    'M3 12l18-8-6 16-3-7z',
    strokeWidth: 1.8,
  );

  /// wallet picker
  static const book = KansoIconData(
    'book',
    'M5 4h14v16H5zM9 4v16',
    strokeWidth: 1.8,
  );

  /// grids, rows (Main, AddTransaction, Activity, Receipt)
  static const food = KansoIconData(
    'food',
    'M7 4v7M5 4v4a2 2 0 0 0 4 0V4M7 11v9M16 4c-2 2-2 6 0 8v8',
    strokeWidth: 1.8,
  );

  /// Transport (grids, rows)
  static const car = KansoIconData(
    'car',
    'M5 16v-4l2-5h10l2 5v4M5 16h14M5 16v2M19 16v2M8 13h.01M16 13h.01',
    strokeWidth: 1.8,
  );

  /// Home in Categories/EditCategory, goal picker, Recurring Rent
  static const house = KansoIconData(
    'house',
    'M4 11l8-7 8 7v9H4zM10 20v-6h4v6',
    strokeWidth: 1.8,
  );

  /// Shopping in Add grid, Main
  static const bag = KansoIconData(
    'bag',
    'M6 8h12l1 12H5zM9 8a3 3 0 0 1 6 0',
    strokeWidth: 1.8,
  );

  /// Health
  static const heart = KansoIconData(
    'heart',
    'M12 20s-7-4.5-7-10a4 4 0 0 1 7-2 4 4 0 0 1 7 2c0 5.5-7 10-7 10z',
    strokeWidth: 1.8,
  );

  /// Personal care (Categories, EditCategory)
  static const bottle = KansoIconData(
    'bottle',
    'M9 3h6v4H9zM8 7h8v14H8z',
    strokeWidth: 1.8,
  );

  /// Sports
  static const dumbbell = KansoIconData(
    'dumbbell',
    'M6 8v8M3 10v4M18 8v8M21 10v4M6 12h12',
    strokeWidth: 1.8,
  );

  /// Education
  static const graduation = KansoIconData(
    'graduation',
    'M2 9l10-5 10 5-10 5zM6 11v5c0 1.5 3 3 6 3s6-1.5 6-3v-5',
    strokeWidth: 1.8,
  );

  /// Gifts
  static const gift = KansoIconData(
    'gift',
    'M4 10h16v10H4zM3 7h18v3H3zM12 7v13M12 7c-2-4-6-3-4 0M12 7c2-4 6-3 4 0',
    strokeWidth: 1.8,
  );

  /// Bonus; Fun
  static const star = KansoIconData(
    'star',
    'M12 4l2.5 5 5.5.8-4 3.9 1 5.5-5-2.7-5 2.7 1-5.5-4-3.9 5.5-.8z',
    strokeWidth: 1.8,
  );

  /// EditCategory grid
  static const cup = KansoIconData(
    'cup',
    'M5 8h11v6a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4zM16 9h2a2 2 0 0 1 0 4h-2',
    strokeWidth: 1.8,
  );

  /// Phone plan; EditCategory grid
  static const phone = KansoIconData(
    'phone',
    'M8 3h8v18H8zM11 18h2',
    strokeWidth: 1.8,
  );

  /// Netflix (Main)
  static const tv = KansoIconData(
    'tv',
    'M5 4h14v12H5zM9 20h6M12 16v4',
    strokeWidth: 1.8,
  );

  /// Salary
  static const briefcase = KansoIconData(
    'briefcase',
    'M4 8h16v11H4zM9 8V6h6v2M4 13h16',
    strokeWidth: 1.8,
  );

  /// Freelance
  static const laptop = KansoIconData(
    'laptop',
    'M5 6h14v9H5zM3 19h18',
    strokeWidth: 1.8,
  );

  /// Refund
  static const refund = KansoIconData(
    'refund',
    'M4 12a8 8 0 1 0 3-6.2M4 4v4h4',
    strokeWidth: 1.8,
  );

  /// Interest
  static const percent = KansoIconData(
    'percent',
    'M6 18L18 6M8 8h.01M16 16h.01',
    strokeWidth: 1.8,
  );

  /// [DERIVED] 'Other' account, DESIGN_SYSTEM §7
  static const otherDots = KansoIconData(
    'otherDots',
    'M5 12h.01M12 12h.01M19 12h.01',
    strokeWidth: 3.4,
  );

  /// All icons by name, for icon keys stored in the database.
  static const Map<String, KansoIconData> byName = {
    'back': back,
    'chevronRight': chevronRight,
    'chevronDown': chevronDown,
    'close': close,
    'plus': plus,
    'check': check,
    'scan': scan,
    'fourEdges': fourEdges,
    'search': search,
    'sliders': sliders,
    'calendar': calendar,
    'pencil': pencil,
    'pencilEdit': pencilEdit,
    'trash': trash,
    'info': info,
    'warning': warning,
    'warningBold': warningBold,
    'exclamation': exclamation,
    'question': question,
    'swapVertical': swapVertical,
    'transfer': transfer,
    'incomeArrow': incomeArrow,
    'upArrow': upArrow,
    'expenseArrow': expenseArrow,
    'download': download,
    'dragHandle': dragHandle,
    'eye': eye,
    'moreDots': moreDots,
    'homeNav': homeNav,
    'activityNav': activityNav,
    'budgetNav': budgetNav,
    'flash': flash,
    'gallery': gallery,
    'camera': camera,
    'store': store,
    'tag': tag,
    'sun': sun,
    'flatLay': flatLay,
    'receipt': receipt,
    'note': note,
    'cart': cart,
    'bars': bars,
    'target': target,
    'banknote': banknote,
    'cycle': cycle,
    'grid': grid,
    'gear': gear,
    'lira': lira,
    'language': language,
    'bell': bell,
    'cloud': cloud,
    'lock': lock,
    'fileExport': fileExport,
    'shield': shield,
    'person': person,
    'bank': bank,
    'savingsJar': savingsJar,
    'cashWallet': cashWallet,
    'robotWallet': robotWallet,
    'hammer': hammer,
    'plane': plane,
    'book': book,
    'food': food,
    'car': car,
    'house': house,
    'bag': bag,
    'heart': heart,
    'bottle': bottle,
    'dumbbell': dumbbell,
    'graduation': graduation,
    'gift': gift,
    'star': star,
    'cup': cup,
    'phone': phone,
    'tv': tv,
    'briefcase': briefcase,
    'laptop': laptop,
    'refund': refund,
    'percent': percent,
    'otherDots': otherDots,
  };
}
