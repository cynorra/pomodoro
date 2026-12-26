// Things that furnish the player's corner of the cafe. Bought once, kept on the
// device; they give no point bonus.

class DecorEntry {
  final String id;
  final String nameEn;
  final String nameTr;
  final String icon;

  /// 0 means everyone already owns it.
  final int cost;

  const DecorEntry({
    required this.id,
    required this.nameEn,
    required this.nameTr,
    required this.icon,
    required this.cost,
  });
}

const decorCatalog = <DecorEntry>[
  DecorEntry(
      id: 'ceramic_cup',
      nameEn: 'Ceramic Cup',
      nameTr: 'Seramik Fincan',
      icon: '☕',
      cost: 0),
  DecorEntry(
      id: 'potted_fern',
      nameEn: 'Potted Fern',
      nameTr: 'Saksıda Eğrelti',
      icon: '🪴',
      cost: 0),
  DecorEntry(
      id: 'desk_lamp',
      nameEn: 'Warm Desk Lamp',
      nameTr: 'Sıcak Masa Lambası',
      icon: '💡',
      cost: 150),
  DecorEntry(
      id: 'bookshelf',
      nameEn: 'Small Bookshelf',
      nameTr: 'Küçük Kitaplık',
      icon: '📚',
      cost: 250),
];

bool ownsDecor(DecorEntry entry, Set<String> bought) =>
    entry.cost == 0 || bought.contains(entry.id);
