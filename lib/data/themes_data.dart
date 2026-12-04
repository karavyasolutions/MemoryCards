import '../models/game_models.dart';

class ThemesData {
  static const List<CardThemeInfo> themes = [
    CardThemeInfo(
      id: 'animals',
      name: 'Cute Animals 🐶',
      price: 0,
      items: [
        '🐶', '🐱', '🦊', '🐻', '🐼',
        '🐨', '🦁', '🐯', '🐰', '🐹',
        '🐸', '🐵', '🐥', '🐧', '🦄',
        '🐬', '🐘', '🐝'
      ],
    ),
    CardThemeInfo(
      id: 'treats',
      name: 'Yummy Treats 🍦',
      price: 120,
      items: [
        '🍎', '🍓', '🍌', '🍉', '🍩',
        '🍦', '🍭', '🧁', '🍕', '🍒',
        '🍪', '🍫', '🍍', '🍇', '🎂',
        '🍿', '🍔', '🥨'
      ],
    ),
    CardThemeInfo(
      id: 'toys',
      name: 'Toys & Magic 🚀',
      price: 250,
      items: [
        '🧸', '🚀', '🤖', '🎈', '🪁',
        '👑', '🏰', '🚂', '🦆', '🪄',
        '🌟', '🛸', '🎨', '🎲', '🪀',
        '🎁', '⚽', '🚗'
      ],
    ),
    CardThemeInfo(
      id: 'rainbow',
      name: 'Rainbow Shapes 🌈',
      price: 400,
      items: [
        '⭐', '💖', '🌈', '☀️', '💎',
        '🔴', '🟩', '🟡', '🟣', '🩵',
        '🩷', '🤍', '🟧', '🔺', '💠',
        '🌙', '🪐', '⚡'
      ],
    ),
    CardThemeInfo(
      id: 'ocean',
      name: 'Ocean Friends 🐠',
      price: 550,
      items: [
        '🐠', '🐟', '🐡', '🦈', '🐙',
        '🦑', '🦐', '🦞', '🦀', '🐚',
        '🐋', '🐳', '🦭', '🪸', '🌊',
        '보트', '⚓', '🏝️'
      ],
    ),
    CardThemeInfo(
      id: 'dinos',
      name: 'Dino Party 🦕',
      price: 700,
      items: [
        '🦕', '🦖', '🌋', '🪨', '🦴',
        '🥚', '🌴', '🌿', '🦎', '🐊',
        '🐢', '🪲', '🦋', '🐞', '🐛',
        '🐝', '🦟', '🦗'
      ],
    ),
    CardThemeInfo(
      id: 'space',
      name: 'Space Adventure 🚀',
      price: 850,
      items: [
        '🚀', '🛸', '👽', '🪐', '🌟',
        '⭐', '🌙', '☄️', '🌌', '🛰️',
        '👨‍🚀', '👩‍🚀', '🔭', '🌍', '🌕',
        '🌑', '✨', '💫'
      ],
    ),
    CardThemeInfo(
      id: 'garden',
      name: 'Garden Bugs 🐞',
      price: 1000,
      items: [
        '🌸', '🌺', '🌻', '🌷', '🌹',
        '🐞', '🦋', '🐝', '🐛', '🦗',
        '🍄', '🍀', '🌱', '🪴', '🌵',
        '🌳', '🍃', '🌾'
      ],
    ),
    CardThemeInfo(
      id: 'sports',
      name: 'Sports Day ⚽',
      price: 1200,
      items: [
        '⚽', '🏀', '🏈', '⚾', '🎾',
        '🏐', '🏉', '🥏', '🎱', '🏓',
        '🏸', '🥅', '🏒', '🏑', '🎳',
        '🥊', '🥋', '🏆'
      ],
    ),
    CardThemeInfo(
      id: 'music',
      name: 'Music Fun 🎵',
      price: 1500,
      items: [
        '🎵', '🎶', '🎤', '🎧', '🎸',
        '🎹', '🥁', '🎺', '🎷', '🎻',
        '🪗', '🔔', '🎼', '📻', '💿',
        '🎙️', '🔊', '🥳'
      ],
    ),
    // Extra themes for boys & girls — fun for every kid.
    CardThemeInfo(
      id: 'farm',
      name: 'Farm Friends 🐮',
      price: 1700,
      items: [
        '🐮', '🐷', '🐔', '🐴', '🐑',
        '🐐', '🦆', '🦃', '🐕', '🐈',
        '🐁', '🌾', '🌽', '🥕', '🚜',
        '🏡', '🪴', '🌤️'
      ],
    ),
    CardThemeInfo(
      id: 'vehicles',
      name: 'Go Vehicles 🚗',
      price: 1900,
      items: [
        '🚗', '🚕', '🚙', '🚌', '🚎',
        '🏎️', '🚓', '🚑', '🚒', '🚚',
        '🚛', '🚜', '✈️', '🚁', '🚂',
        '🚢', '🛵', '🚲'
      ],
    ),
    CardThemeInfo(
      id: 'heroes',
      name: 'Little Heroes 🦸',
      price: 2100,
      items: [
        '🦸‍♂️', '🦸‍♀️', '🦹‍♂️', '🦹‍♀️', '🛡️',
        '⚔️', '🪄', '🌟', '⚡', '💥',
        '🦸', '🦹', '🧢', '🦾', '🦿',
        '🪩', '🎯', '🏆'
      ],
    ),
    CardThemeInfo(
      id: 'story',
      name: 'Story Castle 🏰',
      price: 2300,
      items: [
        '🏰', '👸', '🤴', '🧙‍♂️', '🧙‍♀️',
        '🧚‍♀️', '🧚‍♂️', '🐉', '🦄', '🧙',
        '👑', '🗡️', '🛡️', '🪄', '📖',
        '🪞', '🕯️', '🗝️'
      ],
    ),
    CardThemeInfo(
      id: 'safari',
      name: 'Safari Trek 🦒',
      price: 2500,
      items: [
        '🦒', '🦓', '🦏', '🦛', '🐆',
        '🐅', '🐘', '🐪', '🐫', '🦘',
        '🦜', '🦩', '🐊', '🦧', '🌲',
        '🌳', '🏕️', '🧭'
      ],
    ),
    CardThemeInfo(
      id: 'party',
      name: 'Birthday Bash 🎉',
      price: 2700,
      items: [
        '🎉', '🎊', '🎈', '🎂', '🎁',
        '🧁', '🍭', '🪅', '🎀', '🥳',
        '🎩', '🎪', '🎯', '🎤', '🎶',
        '🍰', '🕯️', '✨'
      ],
    ),
    CardThemeInfo(
      id: 'winter',
      name: 'Snow Day ❄️',
      price: 2900,
      items: [
        '❄️', '⛄', '🎄', '🦌', '🧣',
        '🧤', '🎿', '🛷', '🏔️', '🌨️',
        '⛸️', '🏂', '🤶', '🎅', '🔔',
        '🎁', '🍪', '☕'
      ],
    ),
    CardThemeInfo(
      id: 'circus',
      name: 'Circus Fun 🎪',
      price: 3100,
      items: [
        '🎪', '🤡', '🤹', '🎭', '🎠',
        '🎡', '🎢', '🎟️', '🐘', '🦁',
        '🐻', '🎩', '🪄', '🎯', '🍿',
        '🍭', '🥁', '🎺'
      ],
    ),
  ];

  static CardThemeInfo getTheme(String id) {
    return themes.firstWhere((t) => t.id == id, orElse: () => themes[0]);
  }
}
