class WeeklyRevealEntry {
  final String speciesId;
  final String hint;

  const WeeklyRevealEntry({
    required this.speciesId,
    required this.hint,
  });
}

class WeeklyRevealSnapshot {
  final DateTime startMonday;
  final int unlockedCount; // 1..50
  final DateTime nextRevealMonday; // null/past meaning when completed
  final bool allRevealed;

  const WeeklyRevealSnapshot({
    required this.startMonday,
    required this.unlockedCount,
    required this.nextRevealMonday,
    required this.allRevealed,
  });

  Set<String> get unlockedRevealIds => {
        for (var i = 0; i < unlockedCount && i < kWeeklyRevealEntries.length; i++)
          kWeeklyRevealEntries[i].speciesId,
      };

  Set<String> get lockedRevealIds => {
        for (var i = unlockedCount; i < kWeeklyRevealEntries.length; i++)
          kWeeklyRevealEntries[i].speciesId,
      };

  WeeklyRevealEntry get latestReveal =>
      kWeeklyRevealEntries[(unlockedCount - 1).clamp(0, kWeeklyRevealEntries.length - 1)];

  WeeklyRevealEntry? get nextReveal =>
      unlockedCount < kWeeklyRevealEntries.length ? kWeeklyRevealEntries[unlockedCount] : null;
}

const int kWeeklyRevealTotal = 50;

/// 50 rare & lesser-known species interleaved across all 9 taxonomic groups.
/// Each Monday reveals the next species in sequence with a spoiler-free hint.
/// Every ID comes from species_part4..7 so all 36 legacy v3.0 species and all
/// 120 quiz questions stay available immediately on Day 1.
const List<WeeklyRevealEntry> kWeeklyRevealEntries = [
  WeeklyRevealEntry(
    speciesId: 'aye_aye',
    hint: 'A nocturnal Madagascar mammal that taps hollow bark with one ultra-thin middle finger to listen for hidden grubs.',
  ),
  WeeklyRevealEntry(
    speciesId: 'oilbird',
    hint: 'A dark-cave South American bird that navigates pitch-black tunnels using clicking echolocation echoes like a bat.',
  ),
  WeeklyRevealEntry(
    speciesId: 'thorny_devil',
    hint: 'An armoured Australian desert lizard that sips morning dew straight upward through microscopic skin grooves on its feet.',
  ),
  WeeklyRevealEntry(
    speciesId: 'olm',
    hint: 'A pale, blind European cave amphibian with bright ruby feather gills that can live around a century underground.',
  ),
  WeeklyRevealEntry(
    speciesId: 'barreleye_fish',
    hint: 'A deep-sea Pacific fish whose crystal-clear transparent forehead dome hides two glowing green tubular eyes.',
  ),
  WeeklyRevealEntry(
    speciesId: 'giraffe_weevil',
    hint: 'A tiny scarlet-and-black Madagascar beetle whose male sports an astonishingly stretched jointed neck.',
  ),
  WeeklyRevealEntry(
    speciesId: 'diving_bell_spider',
    hint: 'The only known spider that builds shimmering underwater silk scuba domes filled with trapped sparkling air.',
  ),
  WeeklyRevealEntry(
    speciesId: 'vampire_squid',
    hint: 'A velvet ruby deep-sea mollusc that peacefully harvests drifting “marine snow” instead of hunting live prey.',
  ),
  WeeklyRevealEntry(
    speciesId: 'tardigrade',
    hint: 'A microscopic eight-legged moss dweller that shrugs off extreme freezing, drought, and even outer-space vacuum.',
  ),
  WeeklyRevealEntry(
    speciesId: 'saiga_antelope',
    hint: 'A Central Asian steppe mammal wearing an oversized flexible twin-nostril trunk that warms freezing dust storms.',
  ),
  WeeklyRevealEntry(
    speciesId: 'hoatzin',
    hint: 'A crested Amazon bird whose fuzzy chicks sprout tiny prehistoric wing claws to climb branches back into the nest.',
  ),
  WeeklyRevealEntry(
    speciesId: 'matamata',
    hint: 'A flat-headed South American river turtle fringed with bark-like skin flaps that swallows fish via vacuum suction.',
  ),
  WeeklyRevealEntry(
    speciesId: 'darwins_frog',
    hint: 'A tiny leaf-nosed South American amphibian whose devoted fathers nurse growing tadpoles inside their own throat sac.',
  ),
  WeeklyRevealEntry(
    speciesId: 'goblin_shark',
    hint: 'A pinkish deep-ocean living fossil whose hinged jaws catapult outward in milliseconds to catch dark-water squid.',
  ),
  WeeklyRevealEntry(
    speciesId: 'glasswing_butterfly',
    hint: 'A cloud-forest insect gliding silently on anti-glare crystal-clear wings you can see green leaves right through.',
  ),
  WeeklyRevealEntry(
    speciesId: 'ogre_faced_spider',
    hint: 'A stick-thin night hunter with giant spotlight eyes that weaves an elastic silk net to swoop over passing beetles.',
  ),
  WeeklyRevealEntry(
    speciesId: 'blue_ringed_octopus',
    hint: 'A golf-ball-sized reef mollusc that flashes roughly fifty neon electric-blue warning rings in under a second.',
  ),
  WeeklyRevealEntry(
    speciesId: 'yeti_crab',
    hint: 'A snow-white blind crustacean waving silky furry-looking claws over deep volcanic vents to farm edible bacteria.',
  ),
  WeeklyRevealEntry(
    speciesId: 'bumblebee_bat',
    hint: 'Arguably the world’s tiniest mammal—barely two grams heavy and sheltering quietly inside limestone caves.',
  ),
  WeeklyRevealEntry(
    speciesId: 'kagu',
    hint: 'A pale slate-blue flightless island bird from New Caledonia sporting bright orange legs and a dramatic crest.',
  ),
  WeeklyRevealEntry(
    speciesId: 'marine_iguana',
    hint: 'The only living lizard on Earth that dives into cold Pacific waves to graze seaweed—and sneezes pure sea salt.',
  ),
  WeeklyRevealEntry(
    speciesId: 'himalayan_newt',
    hint: 'India’s only living salamander lineage, lined with bright pumpkin-orange knobs along high cool mountain ponds.',
  ),
  WeeklyRevealEntry(
    speciesId: 'giant_oarfish',
    hint: 'Earth’s longest bony fish—a mirror-silver ribbon crowned with a fiery red crest that inspired sea-serpent tales.',
  ),
  WeeklyRevealEntry(
    speciesId: 'giant_weta',
    hint: 'A gentle flightless New Zealand cricket so impressively heavy it outweighs an ordinary garden sparrow.',
  ),
  WeeklyRevealEntry(
    speciesId: 'vinegaroon',
    hint: 'A desert arachnid with heavy front pincers and zero venom—spritzing harmless tangy pickle-like mist if startled.',
  ),
  WeeklyRevealEntry(
    speciesId: 'sea_angel',
    hint: 'A translucent polar sea snail without a shell that flaps delicate twin wing-like fins beneath freezing Arctic ice.',
  ),
  WeeklyRevealEntry(
    speciesId: 'velvet_worm',
    hint: 'A plush ancient forest-floor hunter on soft cushion legs that snares crickets using fast-hardening twin slime jets.',
  ),
  WeeklyRevealEntry(
    speciesId: 'vaquita',
    hint: 'The world’s rarest marine mammal—a tiny smiling porpoise wearing neat dark eye rings inside one small gulf.',
  ),
  WeeklyRevealEntry(
    speciesId: 'great_potoo',
    hint: 'A phantom night bird that freezes vertical atop broken stumps imitating dead bark so perfectly you walk right past.',
  ),
  WeeklyRevealEntry(
    speciesId: 'armadillo_girdled_lizard',
    hint: 'A spiky golden-armoured rock lizard that bites its own tail to roll into a prickly shield wheel.',
  ),
  WeeklyRevealEntry(
    speciesId: 'hellbender',
    hint: 'North America’s largest salamander—a wrinkly giant breathing oxygen straight through ruffled lasagna-like skin folds.',
  ),
  WeeklyRevealEntry(
    speciesId: 'largetooth_sawfish',
    hint: 'A rare coastal ray wielding a flat toothed carpenter-saw snout studded with sensors finding hidden muddy prey.',
  ),
  WeeklyRevealEntry(
    speciesId: 'brazilian_treehopper',
    hint: 'A grain-of-rice insect balancing five furry dark spheres atop struts like a miniature alien radio antenna.',
  ),
  WeeklyRevealEntry(
    speciesId: 'solenodon',
    hint: 'A rare Caribbean night mammal unchanged for millions of years carrying a flexible snout and grooved front teeth.',
  ),
  WeeklyRevealEntry(
    speciesId: 'sunbittern',
    hint: 'A shy rainforest river bird that snaps open twin dazzling sunset-orange eye-spots across its wings when startled.',
  ),
  WeeklyRevealEntry(
    speciesId: 'satanic_leaf_tailed_gecko',
    hint: 'A Madagascar tree lizard whose flat tail mimics natural caterpillar-nibbled dry autumn leaves.',
  ),
  WeeklyRevealEntry(
    speciesId: 'paedophryne_amauensis',
    hint: 'One of Earth’s tiniest known backboned animals—smaller than a housefly and hatching straight inside damp leaves.',
  ),
  WeeklyRevealEntry(
    speciesId: 'greenland_shark',
    hint: 'A calm Arctic giant swimming barely faster than walking speed—and living longer than any other known vertebrate.',
  ),
  WeeklyRevealEntry(
    speciesId: 'streaked_tenrec',
    hint: 'A spiky black-and-gold Madagascar mammal that rubs back quills together like a cricket to whisper to babies.',
  ),
  WeeklyRevealEntry(
    speciesId: 'superb_lyrebird',
    hint: 'An extraordinary Australian forest mimic capable of copying dozens of bird calls—and even clicking cameras.',
  ),
  WeeklyRevealEntry(
    speciesId: 'red_sand_boa',
    hint: 'India’s shy, harmless burrower wearing a blunt rounded tail that looks uncannily like a second head.',
  ),
  WeeklyRevealEntry(
    speciesId: 'australian_lungfish',
    hint: 'An ancient flipper-finned river survivor carrying both gills AND a true single lung for gulping surface air.',
  ),
  WeeklyRevealEntry(
    speciesId: 'russian_desman',
    hint: 'A tiny waterproof semi-aquatic mammal with a flexible ringed snorkel snout patrolling quiet Eurasian riverbanks.',
  ),
  WeeklyRevealEntry(
    speciesId: 'spoon_billed_sandpiper',
    hint: 'A tiny critically rare Arctic shorebird sporting a flat spoon-shaped black bill tip swept side-to-side in mud.',
  ),
  WeeklyRevealEntry(
    speciesId: 'honduran_white_bat',
    hint: 'Snow-white fluffy marshmallow bats that nibble green heliconia leaves into neat hanging rainforest tent roofs.',
  ),
  WeeklyRevealEntry(
    speciesId: 'narcondam_hornbill',
    hint: 'A rare Indian island hornbill found naturally across just one tiny wooded volcanic peak in the Andaman Sea.',
  ),
  WeeklyRevealEntry(
    speciesId: 'golden_snub_nosed_monkey',
    hint: 'A plush ginger-gold primate thriving happily inside frosty snow-dusted mountain forests of central China.',
  ),
  WeeklyRevealEntry(
    speciesId: 'andean_cock_of_the_rock',
    hint: 'A dazzling fiery scarlet cloud-forest bird carrying a flat fan-shaped crest right over its golden bill.',
  ),
  WeeklyRevealEntry(
    speciesId: 'satin_bowerbird',
    hint: 'An Australian feathered architect that builds twig avenues decorated neatly with collected shiny blue treasures.',
  ),
  WeeklyRevealEntry(
    speciesId: 'armadillo',
    hint: 'The finale reveal: a delicate rose-pink desert burrower wearing a fragile silky dorsal shell barely half a palm long.',
  ),
];

final Set<String> kAllWeeklyRevealIds = Set<String>.unmodifiable(
  kWeeklyRevealEntries.map((e) => e.speciesId),
);

/// Normalizes any date to 00:00:00 local time on the Monday of that week.
DateTime mondayOf(DateTime date) {
  final dayStart = DateTime(date.year, date.month, date.day);
  final offset = dayStart.weekday - DateTime.monday; // Monday = 1 -> 0
  return dayStart.subtract(Duration(days: offset));
}

String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime? parseIsoDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

WeeklyRevealSnapshot evaluateWeeklyReveal({
  required DateTime now,
  required DateTime startMonday,
  int previousMaxUnlocked = 1,
}) {
  final normalizedStart = mondayOf(startMonday);
  final currentMonday = mondayOf(now);
  final diffDays = currentMonday.difference(normalizedStart).inDays;
  final weeksElapsed = diffDays <= 0 ? 0 : diffDays ~/ 7;
  final byCalendar = (weeksElapsed + 1).clamp(1, kWeeklyRevealTotal);
  final unlocked = (byCalendar > previousMaxUnlocked ? byCalendar : previousMaxUnlocked)
      .clamp(1, kWeeklyRevealTotal);
  final nextMonday = currentMonday.add(const Duration(days: 7));
  return WeeklyRevealSnapshot(
    startMonday: normalizedStart,
    unlockedCount: unlocked,
    nextRevealMonday: nextMonday,
    allRevealed: unlocked >= kWeeklyRevealTotal,
  );
}

DateTime revealDateForIndex(DateTime startMonday, int index) {
  return mondayOf(startMonday).add(Duration(days: index * 7));
}

const List<String> _kMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatShortMonday(DateTime date) {
  return 'Mon, ${_kMonths[date.month - 1]} ${date.day}';
}

String formatCountdownTo(DateTime target, DateTime now) {
  final diff = target.difference(now);
  if (diff.isNegative || diff.inMinutes < 1) return 'Reveals today!';
  final days = diff.inDays;
  final hours = diff.inHours % 24;
  if (days >= 1) return '${days}d ${hours}h left';
  final mins = diff.inMinutes % 60;
  return '${hours}h ${mins}m left';
}
