import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Pictures drawn in code, one style for the whole app: every object is a
/// solid accent silhouette with the same rounded ink outline, a soft halo
/// behind it and a shadow under it. No words and no letters inside a picture,
/// so the same drawing reads in Arabic and English, left to right or right to
/// left.
///
/// Every activity names its own picture. [artByActivity] is that assignment:
/// a bath activity gets a bath, a dressing activity gets the sock or the coat,
/// and the speaking face is left for the activities that are only about
/// talking. [artForActivity] still falls back to the words in the title for
/// anything unlisted, so a new activity always draws something.
class ActivityArt extends StatelessWidget {
  const ActivityArt({
    super.key,
    required this.name,
    this.size = 30,
    this.color,
    this.fallback,
  });

  final String name;
  final double size;
  final Color? color;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final kind = _subjects.containsKey(name) ? name : _oldNames[name];
    if (kind == null) {
      return fallback ?? Icon(Icons.circle_outlined, size: size, color: color);
    }
    final scheme = Theme.of(context).colorScheme;
    final ink = color ?? scheme.onSurface.withValues(alpha: .82);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ScenePainter(
          kind: kind,
          ink: ink,
          accent: scheme.primary,
          light: Color.lerp(scheme.primary, Colors.white, .55)!,
        ),
      ),
    );
  }
}

/// Names the app used before every activity named its own picture, kept so an
/// old stored value still draws instead of showing a blank ring.
const _oldNames = <String, String>{
  'face': 'happy', 'toy': 'blocks', 'food': 'plate', 'hands': 'hand',
  'water': 'cup', 'basket-laundry': 'laundry', 'school': 'school-bag',
};

/// Which picture each activity shows. One entry per activity, so the drawing
/// is a decision about that activity rather than a side effect of the words in
/// its title. Anything missing falls back to [artForActivity]'s word list.
/// Generated from the "art" field of assets/activities.json by
/// tools/art_map.py; edit the content, not this block.
// <art-map>
const artByActivity = <String, String>{
  'a001': 'nappy',
  'a002': 'talk',
  'a003': 'music',
  'a005': 'book',
  'a007': 'ear',
  'a011': 'teddy',
  'a015': 'board-book',
  'a018': 'talk',
  'a203': 'bottle',
  'a204': 'sponge',
  'a207': 'whisper',
  'a212': 'clock',
  'a216': 'laundry',
  'a219': 'socks',
  'a226': 'home',
  'a230': 'pot',
  'a004': 'hand',
  'a009': 'home',
  'a012': 'hand',
  'a016': 'talk',
  'a020': 'blocks',
  'a205': 'towel',
  'a209': 'footprints',
  'a211': 'cards',
  'a215': 'bed',
  'a220': 'hat',
  'a225': 'spoon',
  'a229': 'bib',
  'a567': 'milk',
  'a568': 'stairs',
  'a569': 'moon',
  'a217': 'name-tag',
  'a223': 'ball',
  'a231': 'milk',
  'a400': 'name-tag',
  'a401': 'hand',
  'a402': 'teddy',
  'a403': 'duck',
  'a404': 'ball',
  'a439': 'banana',
  'a454': 'bathtub',
  'a455': 'socks',
  'a471': 'spoon',
  'a472': 'eye',
  'a488': 'hair',
  'a539': 'cup',
  'a540': 'book',
  'a008': 'speaking',
  'a013': 'dog',
  'a017': 'mouth',
  'a206': 'mouth',
  'a214': 'hug',
  'a221': 'cloud-rain',
  'a227': 'speaking',
  'a232': 'drum',
  'a456': 'drum',
  'a536': 'ball',
  'a537': 'duck',
  'a538': 'spoon',
  'a564': 'name-tag',
  'a565': 'whisper',
  'a566': 'ball',
  'a006': 'mirror',
  'a010': 'hand',
  'a014': 'sun',
  'a019': 'happy',
  'a208': 'happy',
  'a213': 'photo',
  'a218': 'door',
  'a222': 'foot',
  'a228': 'eye',
  'a233': 'sad',
  'a234': 'wave',
  'a210': 'family',
  'a224': 'teddy',
  'a413': 'blanket',
  'a414': 'nappy',
  'a415': 'moon',
  'a438': 'bottle',
  'a452': 'blanket',
  'a453': 'sippy',
  'a469': 'family',
  'a470': 'hand',
  'a486': 'bed',
  'a487': 'sun',
  'a023': 'tree',
  'a029': 'plate',
  'a034': 'music',
  'a039': 'teddy',
  'a237': 'dog',
  'a243': 'bookshelf',
  'a250': 'tap',
  'a255': 'bowl',
  'a264': 'blanket',
  'a460': 'phone',
  'a475': 'music',
  'a534': 'door',
  'a535': 'tree',
  'a021': 'name-tag',
  'a025': 'cards',
  'a030': 'box',
  'a033': 'cards',
  'a038': 'blocks',
  'a235': 'box',
  'a239': 'shoe',
  'a244': 'cot',
  'a249': 'stairs',
  'a251': 'bin',
  'a256': 'zip',
  'a261': 'flower',
  'a265': 'egg',
  'a022': 'clock',
  'a027': 'basket',
  'a031': 'cow',
  'a037': 'cup',
  'a236': 'duck',
  'a240': 'apple',
  'a246': 'banana',
  'a252': 'teddy',
  'a257': 'blocks',
  'a262': 'bread',
  'a441': 'bubbles',
  'a459': 'plate',
  'a491': 'milk',
  'a026': 'shop',
  'a035': 'bubbles',
  'a241': 'bird',
  'a247': 'sheep',
  'a254': 'car-seat',
  'a260': 'frog',
  'a266': 'puddle',
  'a530': 'music',
  'a531': 'whisper',
  'a532': 'drum',
  'a533': 'mouth',
  'a560': 'ball',
  'a561': 'mirror',
  'a562': 'teddy',
  'a563': 'name-tag',
  'a024': 'box',
  'a028': 'clap',
  'a032': 'bathtub',
  'a036': 'phone',
  'a040': 'moon',
  'a238': 'hand',
  'a242': 'clock',
  'a248': 'jar',
  'a253': 'nose',
  'a258': 'hug',
  'a263': 'photo',
  'a245': 'cup',
  'a259': 'hair',
  'a399': 'bathtub',
  'a410': 'jar',
  'a416': 'door',
  'a417': 'dog',
  'a418': 'happy',
  'a440': 'sponge',
  'a457': 'apple',
  'a458': 'shoe',
  'a473': 'cat',
  'a474': 'bowl',
  'a489': 'ball',
  'a490': 'bin',
  'a049': 'pot',
  'a056': 'music',
  'a273': 'shop',
  'a288': 'ant',
  'a397': 'drum',
  'a444': 'pot',
  'a464': 'clock',
  'a546': 'hand',
  'a547': 'clap',
  'a548': 'music',
  'a549': 'door',
  'a550': 'whisper',
  'a551': 'box',
  'a042': 'door',
  'a046': 'hand',
  'a051': 'box',
  'a055': 'blocks',
  'a059': 'photo',
  'a267': 'shoe',
  'a271': 'hat',
  'a276': 'stairs',
  'a279': 'home',
  'a282': 'tunnel',
  'a283': 'basket',
  'a286': 'trousers',
  'a291': 'sandbox',
  'a294': 'lamp',
  'a295': 'slide',
  'a298': 'glasses',
  'a041': 'name-tag',
  'a044': 'mouth',
  'a048': 'board-book',
  'a052': 'photo',
  'a057': 'calendar',
  'a268': 'cup',
  'a272': 'cat',
  'a277': 'bus',
  'a280': 'spoon',
  'a287': 'plate',
  'a292': 'snack-box',
  'a296': 'moon',
  'a443': 'toy-car',
  'a462': 'hat',
  'a463': 'bowl',
  'a478': 'highchair',
  'a479': 'cup',
  'a494': 'bookshelf',
  'a045': 'dog',
  'a053': 'bubbles',
  'a060': 'whisper',
  'a270': 'music',
  'a278': 'pencil',
  'a285': 'bubble',
  'a293': 'train',
  'a518': 'duck',
  'a519': 'blocks',
  'a541': 'sheep',
  'a542': 'frog',
  'a543': 'train',
  'a043': 'ball',
  'a047': 'speaking',
  'a050': 'snack-box',
  'a054': 'bathtub',
  'a058': 'door',
  'a269': 'happy',
  'a274': 'hand',
  'a281': 'board-book',
  'a284': 'name-tag',
  'a289': 'calm-corner',
  'a297': 'phone',
  'a161': 'family',
  'a275': 'pot',
  'a290': 'shapes',
  'a398': 'spoon',
  'a419': 'tree',
  'a420': 'foot',
  'a421': 'bed',
  'a442': 'flower',
  'a461': 'jar',
  'a476': 'teddy',
  'a477': 'box',
  'a492': 'stairs',
  'a493': 'sandbox',
  'a069': 'book',
  'a077': 'cards',
  'a393': 'shower',
  'a394': 'tree',
  'a433': 'car-seat',
  'a434': 'tap',
  'a435': 'pot',
  'a446': 'cat',
  'a466': 'laundry',
  'a552': 'hand',
  'a553': 'book',
  'a554': 'jar',
  'a555': 'home',
  'a062': 'cards',
  'a066': 'pot',
  'a070': 'cards',
  'a074': 'hand',
  'a078': 'cup',
  'a201': 'puzzle',
  'a300': 'shop',
  'a305': 'puzzle',
  'a313': 'map',
  'a316': 'highchair',
  'a317': 'hairbrush',
  'a321': 'broom',
  'a326': 'calendar',
  'a061': 'milk',
  'a064': 'footprints',
  'a068': 'happy',
  'a072': 'home',
  'a076': 'jar',
  'a202': 'cards',
  'a302': 'dog',
  'a310': 'fish',
  'a323': 'kite',
  'a324': 'bike',
  'a482': 'basket',
  'a497': 'spoon',
  'a065': 'basket',
  'a073': 'clap',
  'a079': 'mouth',
  'a303': 'mouth',
  'a395': 'bubble',
  'a396': 'cow',
  'a503': 'sheep',
  'a504': 'broom',
  'a505': 'blocks',
  'a506': 'ball',
  'a299': 'socks',
  'a304': 'cup',
  'a308': 'car-seat',
  'a309': 'bubbles',
  'a311': 'coat',
  'a314': 'toothbrush',
  'a315': 'sippy',
  'a318': 'shirt',
  'a322': 'plaster',
  'a507': 'cup',
  'a508': 'shoe',
  'a509': 'door',
  'a544': 'door',
  'a545': 'apple',
  'a063': 'talk',
  'a067': 'phone',
  'a071': 'music',
  'a075': 'footprints',
  'a080': 'footprints',
  'a301': 'doll',
  'a306': 'home',
  'a312': 'angry',
  'a319': 'toy-car',
  'a320': 'swing',
  'a325': 'school-bag',
  'a328': 'phone',
  'a162': 'board-book',
  'a168': 'family',
  'a307': 'coin',
  'a327': 'shower',
  'a411': 'puzzle',
  'a422': 'hand',
  'a423': 'bus',
  'a445': 'plate',
  'a465': 'photo',
  'a480': 'coat',
  'a481': 'duck',
  'a495': 'shop',
  'a496': 'tree',
  'a088': 'footprints',
  'a099': 'book',
  'a105': 'music',
  'a115': 'footprints',
  'a191': 'footprints',
  'a193': 'ear',
  'a510': 'home',
  'a511': 'phone',
  'a512': 'music',
  'a556': 'basket',
  'a557': 'music',
  'a558': 'drum',
  'a559': 'clock',
  'a085': 'bathtub',
  'a092': 'shapes',
  'a096': 'box',
  'a102': 'puzzle',
  'a108': 'pot',
  'a112': 'coat',
  'a118': 'cards',
  'a189': 'shapes',
  'a195': 'photo',
  'a329': 'sandbox',
  'a332': 'shapes',
  'a336': 'clock',
  'a340': 'basket',
  'a344': 'stairs',
  'a347': 'flower',
  'a333': 'apple',
  'a341': 'car-seat',
  'a348': 'milk',
  'a426': 'toy-car',
  'a427': 'shop',
  'a428': 'pot',
  'a429': 'bed',
  'a448': 'foot',
  'a483': 'clock',
  'a484': 'bus',
  'a500': 'puzzle',
  'a520': 'apple',
  'a521': 'shoe',
  'a522': 'door',
  'a523': 'basket',
  'a524': 'spoon',
  'a525': 'bathtub',
  'a526': 'blocks',
  'a527': 'bed',
  'a528': 'flower',
  'a529': 'bus',
  'a083': 'ear',
  'a089': 'basket',
  'a094': 'mouth',
  'a100': 'whisper',
  'a106': 'music',
  'a111': 'drum',
  'a116': 'cards',
  'a120': 'toy-car',
  'a171': 'calendar',
  'a173': 'pencil',
  'a175': 'puzzle',
  'a334': 'drum',
  'a342': 'bug',
  'a081': 'talk',
  'a084': 'book',
  'a087': 'photo',
  'a091': 'talk',
  'a095': 'pot',
  'a098': 'cards',
  'a101': 'basket',
  'a104': 'stethoscope',
  'a107': 'book',
  'a110': 'book',
  'a114': 'cup',
  'a117': 'photo',
  'a178': 'cloud-rain',
  'a179': 'ball',
  'a182': 'ear',
  'a331': 'blocks',
  'a337': 'coat',
  'a345': 'towel',
  'a082': 'name-tag',
  'a086': 'shop',
  'a090': 'calendar',
  'a093': 'happy',
  'a097': 'phone',
  'a103': 'clock',
  'a109': 'dog',
  'a113': 'clock',
  'a119': 'hand',
  'a185': 'bubble',
  'a187': 'wave',
  'a199': 'broom',
  'a330': 'doll',
  'a335': 'photo',
  'a338': 'sad',
  'a343': 'door',
  'a346': 'happy',
  'a163': 'pot',
  'a164': 'music',
  'a169': 'bubble',
  'a339': 'book',
  'a424': 'clock',
  'a436': 'basket',
  'a437': 'footprints',
  'a447': 'music',
  'a467': 'car-seat',
  'a498': 'socks',
  'a499': 'happy',
  'a192': 'clock',
  'a194': 'cards',
  'a391': 'pot',
  'a392': 'ear',
  'a430': 'music',
  'a431': 'whisper',
  'a432': 'clock',
  'a451': 'drum',
  'a468': 'bird',
  'a485': 'music',
  'a502': 'whisper',
  'a124': 'cards',
  'a128': 'shapes',
  'a133': 'ear',
  'a137': 'box',
  'a141': 'sun',
  'a145': 'map',
  'a149': 'clock',
  'a153': 'shapes',
  'a157': 'pot',
  'a188': 'bubble',
  'a190': 'cloud-rain',
  'a198': 'cards',
  'a349': 'puzzle',
  'a353': 'basket',
  'a356': 'clock',
  'a359': 'fish',
  'a362': 'stairs',
  'a365': 'blocks',
  'a368': 'flower',
  'a369': 'calendar',
  'a373': 'sandbox',
  'a376': 'puzzle',
  'a380': 'stairs',
  'a384': 'flower',
  'a387': 'blocks',
  'a377': 'shop',
  'a388': 'broom',
  'a389': 'cloud-rain',
  'a390': 'car-seat',
  'a405': 'plate',
  'a406': 'shoe',
  'a407': 'blocks',
  'a408': 'apple',
  'a409': 'clock',
  'a450': 'sandbox',
  'a513': 'flower',
  'a514': 'bus',
  'a515': 'spoon',
  'a122': 'shoe',
  'a126': 'clap',
  'a130': 'mouth',
  'a134': 'shop',
  'a138': 'cat',
  'a142': 'talk',
  'a146': 'clap',
  'a150': 'music',
  'a154': 'whisper',
  'a158': 'cards',
  'a172': 'ear',
  'a174': 'whisper',
  'a176': 'ear',
  'a177': 'clap',
  'a352': 'kite',
  'a358': 'train',
  'a367': 'whisper',
  'a372': 'train',
  'a379': 'drum',
  'a386': 'frog',
  'a123': 'talk',
  'a127': 'book',
  'a131': 'photo',
  'a135': 'family',
  'a139': 'shapes',
  'a143': 'phone',
  'a147': 'pot',
  'a151': 'dog',
  'a155': 'calendar',
  'a159': 'map',
  'a180': 'cup',
  'a181': 'talk',
  'a196': 'bubble',
  'a200': 'book',
  'a350': 'jar',
  'a355': 'towel',
  'a360': 'coat',
  'a366': 'milk',
  'a370': 'basket',
  'a374': 'shirt',
  'a381': 'towel',
  'a385': 'cup',
  'a121': 'family',
  'a125': 'ball',
  'a129': 'bubble',
  'a132': 'talk',
  'a136': 'sad',
  'a140': 'ball',
  'a144': 'tv',
  'a148': 'book',
  'a152': 'family',
  'a156': 'bubble',
  'a160': 'cards',
  'a183': 'book',
  'a184': 'bubble',
  'a186': 'clock',
  'a197': 'happy',
  'a351': 'teddy',
  'a354': 'book',
  'a357': 'happy',
  'a361': 'phone',
  'a364': 'sad',
  'a371': 'mirror',
  'a375': 'board-book',
  'a378': 'phone',
  'a383': 'happy',
  'a165': 'bubble',
  'a166': 'family',
  'a167': 'calendar',
  'a170': 'blocks',
  'a363': 'calendar',
  'a382': 'shapes',
  'a412': 'family',
  'a425': 'ball',
  'a449': 'blocks',
  'a501': 'moon',
  'a516': 'jar',
  'a517': 'cloud-rain',
};
// </art-map>

/// The picture for an activity: the explicit assignment first, then the words
/// in its title, then the picture for its language goal.
String artForActivity(String title, String goal, {String? id}) {
  final assigned = id == null ? null : artByActivity[id];
  if (assigned != null) return assigned;
  final tokens = title
      .toLowerCase()
      .split(RegExp(r'[^a-z]+'))
      .where((w) => w.isNotEmpty);
  for (final word in tokens) {
    final kind = _byWord[word];
    if (kind != null) return kind;
  }
  return _byGoal[goal] ?? 'speaking';
}

const _byGoal = <String, String>{
  'listening': 'ear',
  'understanding': 'ear',
  'firstwords': 'speaking',
  'sounds': 'speaking',
  'phrases': 'talk',
  'conversation': 'talk',
  'bilingual': 'talk',
};

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.kind,
    required this.ink,
    required this.accent,
    required this.light,
  });

  final String kind;
  final Color ink, accent, light;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    // A soft field behind the object and a shadow under it, so the picture
    // sits in a scene instead of floating in empty ground.
    canvas.drawCircle(
      center.translate(0, -side * .03),
      side * .46,
      Paint()..color = accent.withValues(alpha: .09),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, side * .37),
        width: side * .54,
        height: side * .09,
      ),
      Paint()..color = accent.withValues(alpha: .16),
    );
    final p = _P(
      c: canvas,
      origin: center,
      s: side * .94,
      ink: ink,
      accent: accent,
      light: light,
    );
    (_subjects[kind] ?? _sSpeaking)(p);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.kind != kind || old.ink != ink || old.accent != accent;
}

/// The drawing tools every picture is built from. Coordinates are fractions of
/// the picture box: (0, 0) is the top-left corner and (1, 1) the bottom-right,
/// so one drawing works at 24 pixels in a list and at 300 on a hero panel.
class _P {
  _P({
    required this.c,
    required this.origin,
    required this.s,
    required this.ink,
    required this.accent,
    required this.light,
  });

  final Canvas c;
  final Offset origin;
  final double s;
  final Color ink, accent, light;

  double get k => s / 132;
  Offset o(double x, double y) => origin + Offset((x - .5) * s, (y - .5) * s);
  double d(double v) => v * s;

  Paint get outline => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.6 * k
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = ink;

  Paint get solid => Paint()..color = accent;
  Paint get soft => Paint()..color = light;
  Paint get white => Paint()..color = Colors.white;

  Path poly(List<double> xy, {bool close = true}) {
    final path = Path()..moveTo(o(xy[0], xy[1]).dx, o(xy[0], xy[1]).dy);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(o(xy[i], xy[i + 1]).dx, o(xy[i], xy[i + 1]).dy);
    }
    if (close) path.close();
    return path;
  }

  Path box(double l, double t, double w, double h, [double r = .04]) =>
      Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(o(l, t).dx, o(l, t).dy, d(w), d(h)),
            Radius.circular(d(r)),
          ),
        );

  Paint _paint(Color color) => Paint()..color = color;

  /// A solid shape with the shared ink outline.
  void shape(Path path, {Color? fill}) {
    c.drawPath(path, _paint(fill ?? accent));
    c.drawPath(path, outline);
  }

  void disc(double x, double y, double r, {Color? fill}) {
    c.drawCircle(o(x, y), d(r), _paint(fill ?? accent));
    c.drawCircle(o(x, y), d(r), outline);
  }

  void plainDisc(double x, double y, double r, {Color? fill}) =>
      c.drawCircle(o(x, y), d(r), _paint(fill ?? accent));

  void oval(double x, double y, double rx, double ry, {Color? fill}) {
    final rect = Rect.fromCenter(
      center: o(x, y),
      width: d(rx * 2),
      height: d(ry * 2),
    );
    c.drawOval(rect, _paint(fill ?? accent));
    c.drawOval(rect, outline);
  }

  void line(double x1, double y1, double x2, double y2, {double w = 4.6, Color? color}) {
    c.drawLine(
      o(x1, y1),
      o(x2, y2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * k
        ..strokeCap = StrokeCap.round
        ..color = color ?? ink,
    );
  }

  void arc(double x, double y, double r, double from, double to, {double w = 4.6, Color? color}) {
    c.drawArc(
      Rect.fromCircle(center: o(x, y), radius: d(r)),
      from,
      to - from,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * k
        ..strokeCap = StrokeCap.round
        ..color = color ?? ink,
    );
  }

  void dot(double x, double y, double r) => c.drawCircle(o(x, y), d(r), white);

  void inkDot(double x, double y, double r) => c.drawCircle(o(x, y), d(r), Paint()..color = ink);
}

const _rad = 0.0174532925199433;
double _deg(double degrees) => degrees * _rad;

/// A part-circle path, used for bowls, basins and domes.
Path _arcPath(_P p, double x, double y, double rx, double ry, double fromDeg, double toDeg, {bool close = true}) {
  final rect = Rect.fromCenter(center: p.o(x, y), width: p.d(rx * 2), height: p.d(ry * 2));
  final path = Path()..addArc(rect, _deg(fromDeg), _deg(toDeg - fromDeg));
  if (close) path.close();
  return path;
}

// ---------------------------------------------------------------- feeding ---

void _sBottle(_P p) {
  p.oval(.5, .13, .075, .065, fill: p.light);
  p.shape(p.box(.37, .19, .26, .09, .03));
  p.shape(p.box(.29, .26, .42, .64, .14));
  p.c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(p.o(.335, .52).dx, p.o(.335, .52).dy, p.d(.33), p.d(.34)),
      Radius.circular(p.d(.10)),
    ),
    p.white,
  );
  p.line(.37, .64, .43, .64, w: 3.2);
  p.line(.37, .73, .43, .73, w: 3.2);
}

void _sCup(_P p) {
  p.arc(.79, .54, .14, -78, 78, w: 5.2);
  p.shape(p.poly([.28, .30, .72, .30, .63, .86, .37, .86]));
  p.line(.24, .30, .76, .30, w: 5.4);
  p.c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(p.o(.315, .40).dx, p.o(.315, .40).dy, p.d(.37), p.d(.42)),
      Radius.circular(p.d(.06)),
    ),
    p.soft,
  );
}

void _sSippy(_P p) {
  p.oval(.5, .19, .085, .05, fill: p.light);
  p.shape(p.box(.40, .23, .20, .10, .04));
  p.arc(.28, .52, .10, -90, 90, w: 5);
  p.arc(.72, .52, .10, 90, 270, w: 5);
  p.shape(p.poly([.34, .32, .66, .32, .60, .84, .40, .84]));
  p.c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(p.o(.375, .46).dx, p.o(.375, .46).dy, p.d(.25), p.d(.34)),
      Radius.circular(p.d(.05)),
    ),
    p.soft,
  );
}

void _sSpoon(_P p) {
  p.line(.60, .48, .70, .86, w: 9);
  p.oval(.50, .30, .18, .22);
  p.oval(.50, .30, .10, .13, fill: p.light);
}

void _sBowl(_P p) {
  p.shape(_arcPath(p, .5, .52, .34, .26, 0, 180));
  p.oval(.5, .50, .24, .11, fill: p.light);
  p.line(.14, .52, .86, .52, w: 4.4);
}

void _sPlate(_P p) {
  p.disc(.5, .56, .34);
  p.plainDisc(.5, .56, .24, fill: p.light);
  p.plainDisc(.43, .52, .07, fill: Colors.white);
  p.plainDisc(.58, .60, .06, fill: Colors.white);
}

void _sHighchair(_P p) {
  p.shape(p.box(.26, .16, .12, .50, .05));
  p.shape(p.box(.26, .54, .46, .10, .04));
  p.shape(p.box(.62, .44, .30, .07, .03));
  p.line(.32, .64, .30, .90, w: 5);
  p.line(.66, .64, .68, .90, w: 5);
  p.line(.46, .64, .46, .90, w: 5);
  p.plainDisc(.66, .40, .045, fill: p.light);
}

void _sBib(_P p) {
  p.arc(.5, .26, .13, 200, 340, w: 5.4);
  p.shape(p.poly([.30, .30, .40, .26, .50, .30, .60, .26, .70, .30, .78, .62,
    .64, .88, .36, .88, .22, .62]));
  p.plainDisc(.5, .60, .10, fill: Colors.white);
  p.plainDisc(.5, .60, .04, fill: p.light);
}

void _sSnackBox(_P p) {
  p.shape(p.box(.16, .50, .56, .36, .06));
  p.shape(p.poly([.72, .50, .84, .18, .90, .22, .78, .52]));
  p.plainDisc(.32, .60, .07, fill: Colors.white);
  p.plainDisc(.46, .66, .06, fill: Colors.white);
  p.line(.16, .58, .72, .58, w: 3.6);
}

void _sApple(_P p) {
  p.shape(_arcPath(p, .42, .58, .22, .24, 0, 360));
  p.shape(_arcPath(p, .60, .58, .22, .24, 0, 360));
  p.shape(p.poly([.52, .26, .70, .16, .76, .24, .56, .34]), fill: p.light);
  p.line(.50, .38, .50, .22, w: 5.4);
  p.plainDisc(.36, .52, .04, fill: Colors.white);
}

void _sBanana(_P p) {
  final path = Path()
    ..moveTo(p.o(.20, .28).dx, p.o(.20, .28).dy)
    ..quadraticBezierTo(p.o(.36, .98).dx, p.o(.36, .98).dy, p.o(.88, .64).dx, p.o(.88, .64).dy)
    ..quadraticBezierTo(p.o(.56, .78).dx, p.o(.56, .78).dy, p.o(.34, .24).dx, p.o(.34, .24).dy)
    ..close();
  p.shape(path);
  p.line(.32, .34, .40, .74, w: 3.4, color: Colors.white);
}

void _sBread(_P p) {
  p.shape(p.box(.12, .34, .76, .52, .18));
  p.line(.28, .44, .36, .60, w: 3.6, color: Colors.white);
  p.line(.44, .42, .52, .58, w: 3.6, color: Colors.white);
  p.line(.60, .44, .68, .60, w: 3.6, color: Colors.white);
  p.c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(p.o(.16, .70).dx, p.o(.16, .70).dy, p.d(.68), p.d(.12)),
      Radius.circular(p.d(.06)),
    ),
    p.soft,
  );
}

void _sEgg(_P p) {
  p.shape(_arcPath(p, .5, .50, .22, .28, 0, 360));
  p.shape(p.box(.30, .72, .40, .10, .04));
  p.shape(p.poly([.34, .72, .66, .72, .58, .92, .42, .92]), fill: p.light);
}

void _sMilk(_P p) {
  p.shape(p.poly([.28, .36, .72, .36, .72, .90, .28, .90]));
  p.shape(p.poly([.28, .36, .50, .14, .72, .36]));
  p.c.drawRect(
    Rect.fromLTWH(p.o(.28, .56).dx, p.o(.28, .56).dy, p.d(.44), p.d(.16)),
    p.white,
  );
  p.line(.28, .56, .72, .56, w: 3.2);
  p.line(.28, .72, .72, .72, w: 3.2);
}

// ---------------------------------------------------------------- bathing ---

void _sBathtub(_P p) {
  p.shape(_arcPath(p, .5, .44, .42, .36, 0, 180));
  p.shape(_arcPath(p, .5, .44, .34, .12, 0, 180), fill: p.light);
  p.line(.06, .44, .94, .44, w: 5.4);
  p.line(.24, .80, .22, .92, w: 5);
  p.line(.76, .80, .78, .92, w: 5);
  p.oval(.40, .38, .10, .07);
  p.disc(.50, .28, .06, fill: p.light);
  p.shape(p.poly([.55, .27, .66, .31, .55, .33]), fill: p.light);
  p.inkDot(.52, .26, .02);
}

void _sSponge(_P p) {
  p.shape(p.box(.20, .44, .58, .38, .10), fill: p.light);
  p.line(.20, .58, .78, .58, w: 3.2);
  p.plainDisc(.34, .52, .028, fill: Colors.white);
  p.plainDisc(.46, .50, .022, fill: Colors.white);
  p.plainDisc(.56, .54, .026, fill: Colors.white);
  p.disc(.70, .26, .09, fill: p.accent);
  p.disc(.84, .40, .06, fill: p.accent);
  p.disc(.60, .18, .05, fill: p.accent);
}

void _sShower(_P p) {
  p.line(.14, .18, .58, .18, w: 5.4);
  p.line(.14, .18, .14, .40, w: 5.4);
  p.shape(p.poly([.52, .18, .84, .18, .74, .34, .62, .34]));
  for (final x in [.30, .44, .58, .72]) {
    p.line(x, .42, x - .03, .62, w: 4, color: p.accent);
    p.plainDisc(x - .04, .70, .035, fill: p.light);
  }
  p.shape(_arcPath(p, .5, .92, .34, .10, 180, 360), fill: p.light);
}

void _sTowel(_P p) {
  p.shape(p.box(.42, .10, .16, .10, .04), fill: p.light);
  p.shape(p.box(.30, .18, .40, .68, .06));
  p.c.drawRect(
    Rect.fromLTWH(p.o(.30, .50).dx, p.o(.30, .50).dy, p.d(.40), p.d(.12)),
    p.white,
  );
  p.line(.30, .50, .70, .50, w: 3);
  p.line(.30, .62, .70, .62, w: 3);
  p.line(.44, .18, .44, .50, w: 3);
  p.line(.56, .18, .56, .50, w: 3);
}

void _sToothbrush(_P p) {
  p.line(.36, .88, .56, .30, w: 8);
  p.shape(p.box(.50, .20, .26, .11, .05));
  for (final x in [.55, .61, .67, .73]) {
    p.line(x, .20, x, .12, w: 3);
  }
  p.c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(p.o(.52, .13).dx, p.o(.52, .13).dy, p.d(.22), p.d(.06)),
      Radius.circular(p.d(.03)),
    ),
    p.soft,
  );
}

void _sHairbrush(_P p) {
  p.shape(p.box(.30, .52, .40, .16, .08));
  p.shape(p.box(.28, .26, .44, .26, .10));
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 2; j++) {
      p.line(.34 + i * .11, .30 + j * .10, .34 + i * .11, .36 + j * .10, w: 3.4);
    }
  }
  p.line(.50, .68, .50, .88, w: 5);
}

void _sTap(_P p) {
  p.line(.22, .20, .62, .20, w: 5.4);
  p.line(.22, .20, .22, .34, w: 5.4);
  p.shape(p.box(.52, .16, .10, .10, .03));
  p.shape(p.poly([.30, .34, .56, .34, .56, .46, .30, .46]), fill: p.light);
  p.line(.40, .46, .40, .74, w: 4.4, color: p.accent);
  p.line(.34, .46, .34, .62, w: 3.2, color: p.light);
  p.shape(_arcPath(p, .5, .90, .34, .10, 180, 360), fill: p.light);
}

void _sSpeaking(_P p) {
  p.disc(.42, .56, .26);
  p.dot(.34, .52, .026);
  p.dot(.50, .52, .026);
  p.arc(.42, .64, .10, 20, 160, w: 3.6, color: Colors.white);
  final bubble = p.box(.56, .18, .34, .24, .09);
  p.shape(bubble, fill: p.light);
  p.shape(p.poly([.62, .40, .58, .52, .70, .42]), fill: p.light);
}

// --------------------------------------------------------------- dressing ---

void _sShirt(_P p) {
  p.shape(p.poly([.32, .26, .42, .20, .50, .28, .58, .20, .68, .26, .84, .44,
    .70, .54, .68, .46, .68, .88, .32, .88, .32, .46, .30, .54, .16, .44]));
  p.arc(.5, .28, .09, 20, 160, w: 3.4, color: Colors.white);
  p.plainDisc(.5, .56, .028, fill: Colors.white);
  p.plainDisc(.5, .70, .028, fill: Colors.white);
}

void _sTrousers(_P p) {
  p.shape(p.poly([.32, .18, .68, .18, .68, .58, .62, .90, .50, .90, .50, .56,
    .50, .90, .38, .90, .32, .58]));
  p.line(.32, .28, .68, .28, w: 3.4, color: Colors.white);
}

void _sSocks(_P p) {
  p.shape(p.poly([.20, .16, .40, .16, .40, .56, .56, .66, .54, .84, .24, .84,
    .20, .66]));
  p.shape(p.poly([.58, .24, .78, .24, .78, .56, .88, .64, .86, .80, .62, .80,
    .58, .64]), fill: p.light);
  p.line(.20, .26, .40, .26, w: 3.4, color: Colors.white);
}

void _sShoe(_P p) {
  p.shape(p.poly([.18, .72, .24, .48, .46, .46, .56, .60, .84, .64, .88, .80,
    .18, .80]));
  p.line(.18, .80, .88, .80, w: 5);
  p.line(.40, .56, .56, .54, w: 3.4, color: Colors.white);
  p.line(.44, .66, .60, .64, w: 3.4, color: Colors.white);
}

void _sCoat(_P p) {
  p.shape(p.poly([.34, .22, .44, .16, .50, .26, .56, .16, .66, .22, .86, .40,
    .72, .50, .70, .44, .70, .92, .30, .92, .30, .44, .28, .50, .14, .40]));
  p.line(.50, .26, .50, .92, w: 3.4, color: Colors.white);
  p.plainDisc(.40, .46, .03, fill: Colors.white);
  p.plainDisc(.40, .62, .03, fill: Colors.white);
  p.plainDisc(.40, .78, .03, fill: Colors.white);
}

void _sHat(_P p) {
  p.shape(p.box(.20, .62, .60, .12, .06));
  p.shape(p.poly([.34, .62, .38, .28, .62, .28, .66, .62]));
  p.shape(p.box(.34, .34, .32, .09, .04), fill: p.light);
}

void _sNappy(_P p) {
  // A nappy, not a bucket: two tabs that fold over the hips, sides that pinch
  // in at the leg openings, and a wider seat below.
  final cloth = Path()
    ..moveTo(p.o(.22, .30).dx, p.o(.22, .30).dy)
    ..lineTo(p.o(.78, .30).dx, p.o(.78, .30).dy)
    ..cubicTo(p.o(.78, .52).dx, p.o(.78, .52).dy, p.o(.66, .58).dx, p.o(.66, .58).dy, p.o(.68, .66).dx, p.o(.68, .66).dy)
    ..cubicTo(p.o(.70, .82).dx, p.o(.70, .82).dy, p.o(.60, .90).dx, p.o(.60, .90).dy, p.o(.50, .90).dx, p.o(.50, .90).dy)
    ..cubicTo(p.o(.40, .90).dx, p.o(.40, .90).dy, p.o(.30, .82).dx, p.o(.30, .82).dy, p.o(.32, .66).dx, p.o(.32, .66).dy)
    ..cubicTo(p.o(.34, .58).dx, p.o(.34, .58).dy, p.o(.22, .52).dx, p.o(.22, .52).dy, p.o(.22, .30).dx, p.o(.22, .30).dy)
    ..close();
  p.shape(cloth);
  p.shape(p.poly([.22, .28, .06, .34, .08, .46, .24, .42]), fill: p.light);
  p.shape(p.poly([.78, .28, .94, .34, .92, .46, .76, .42]), fill: p.light);
  p.plainDisc(.15, .37, .025, fill: Colors.white);
  p.plainDisc(.85, .37, .025, fill: Colors.white);
  p.c.drawRect(
    Rect.fromLTWH(p.o(.22, .30).dx, p.o(.22, .30).dy, p.d(.56), p.d(.09)),
    p.white,
  );
  p.line(.22, .30, .78, .30, w: 3);
  p.line(.22, .39, .78, .39, w: 3);
  p.arc(.5, .70, .10, 200, 340, w: 3.4, color: Colors.white);
}

void _sZip(_P p) {
  p.shape(p.poly([.30, .22, .44, .16, .50, .24, .56, .16, .70, .22, .70, .90,
    .30, .90]));
  p.line(.50, .24, .50, .84, w: 4.6, color: Colors.white);
  p.shape(p.box(.45, .58, .10, .18, .04), fill: p.light);
}

// ------------------------------------------------------------------ sleep ---

void _sBed(_P p) {
  p.shape(p.box(.10, .26, .10, .58, .04));
  p.shape(p.box(.16, .56, .72, .18, .06));
  p.shape(p.box(.20, .44, .22, .14, .07), fill: p.light);
  p.shape(p.box(.42, .48, .44, .16, .05), fill: p.light);
  p.line(.20, .74, .20, .90, w: 5);
  p.line(.84, .74, .84, .90, w: 5);
}

void _sCot(_P p) {
  p.shape(p.box(.14, .30, .08, .56, .03));
  p.shape(p.box(.78, .30, .08, .56, .03));
  p.shape(p.box(.18, .58, .64, .14, .05), fill: p.light);
  for (final x in [.26, .38, .50, .62, .74]) {
    p.line(x, .30, x, .58, w: 3.6);
  }
  p.line(.14, .30, .86, .30, w: 5);
  p.line(.50, .10, .50, .30, w: 3.4);
  p.plainDisc(.38, .14, .05, fill: p.light);
  p.plainDisc(.62, .14, .05, fill: p.light);
}

void _sBlanket(_P p) {
  p.shape(p.box(.12, .52, .76, .30, .08), fill: p.light);
  p.shape(p.box(.18, .34, .64, .26, .08));
  for (final x in [.30, .42, .54, .66]) {
    p.plainDisc(x, .66, .028, fill: Colors.white);
  }
  p.line(.18, .46, .82, .46, w: 3, color: Colors.white);
}

void _sMoon(_P p) {
  final big = Path()..addOval(Rect.fromCircle(center: p.o(.48, .52), radius: p.d(.32)));
  final cut = Path()..addOval(Rect.fromCircle(center: p.o(.64, .40), radius: p.d(.26)));
  p.shape(Path.combine(PathOperation.difference, big, cut));
  for (final (x, y, r) in [(.74, .74, .045), (.84, .58, .03), (.66, .86, .028)]) {
    p.shape(p.poly([x, y - r, x + r, y, x, y + r, x - r, y]), fill: p.light);
  }
}

void _sLamp(_P p) {
  p.disc(.5, .40, .30, fill: p.light);
  p.shape(p.poly([.36, .16, .64, .16, .74, .46, .26, .46]));
  p.shape(p.box(.44, .46, .12, .34, .03));
  p.shape(p.box(.30, .78, .40, .12, .05));
}

void _sTeddy(_P p) {
  p.disc(.30, .50, .09, fill: p.light);
  p.disc(.70, .50, .09, fill: p.light);
  p.shape(p.box(.34, .42, .32, .36, .14));
  p.disc(.5, .28, .18);
  p.disc(.36, .14, .07, fill: p.light);
  p.disc(.64, .14, .07, fill: p.light);
  p.oval(.5, .34, .09, .07, fill: p.light);
  p.dot(.44, .26, .022);
  p.dot(.56, .26, .022);
  p.inkDot(.5, .33, .028);
  p.plainDisc(.40, .74, .05, fill: p.light);
  p.plainDisc(.60, .74, .05, fill: p.light);
}

// ------------------------------------------------------------------- play ---

void _sBall(_P p) {
  p.disc(.5, .52, .32);
  for (final (rx, ry) in [(.09, .32), (.32, .09)]) {
    p.c.drawOval(
      Rect.fromCenter(center: p.o(.5, .52), width: p.d(rx * 2), height: p.d(ry * 2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * p.k
        ..color = Colors.white,
    );
  }
  p.plainDisc(.34, .40, .05, fill: Colors.white);
}

void _sBlocks(_P p) {
  p.shape(p.box(.16, .60, .32, .30, .05));
  p.shape(p.box(.52, .60, .32, .30, .05), fill: p.light);
  p.shape(p.box(.34, .28, .32, .30, .05), fill: p.light);
  p.plainDisc(.32, .75, .05, fill: Colors.white);
  p.plainDisc(.68, .75, .05, fill: Colors.white);
  p.plainDisc(.50, .43, .05, fill: Colors.white);
}

void _sPuzzle(_P p) {
  final base = p.box(.16, .18, .56, .56, .08);
  final knob = Path()..addOval(Rect.fromCircle(center: p.o(.72, .46), radius: p.d(.10)));
  final joined = Path.combine(PathOperation.union, base, knob);
  final notch = Path()..addOval(Rect.fromCircle(center: p.o(.30, .74), radius: p.d(.10)));
  p.shape(Path.combine(PathOperation.difference, joined, notch));
}

void _sBubbles(_P p) {
  p.line(.24, .86, .46, .56, w: 5.4);
  p.shape(_arcPath(p, .50, .50, .11, .11, 0, 360));
  p.disc(.66, .34, .14, fill: p.light);
  p.disc(.82, .56, .09, fill: p.light);
  p.disc(.58, .16, .07, fill: p.light);
}

void _sDrum(_P p) {
  p.shape(p.box(.22, .34, .56, .40, .06));
  p.oval(.5, .34, .28, .09, fill: p.light);
  p.line(.22, .48, .78, .48, w: 3.4, color: Colors.white);
  p.line(.26, .62, .40, .80, w: 4.4);
  p.line(.74, .62, .60, .80, w: 4.4);
}

void _sToyCar(_P p) {
  p.shape(p.poly([.14, .70, .18, .52, .40, .50, .48, .34, .68, .34, .74, .50,
    .88, .54, .90, .70]));
  p.disc(.32, .76, .10, fill: p.light);
  p.disc(.70, .76, .10, fill: p.light);
  p.shape(p.box(.50, .38, .14, .10, .03), fill: Colors.white);
}

void _sDoll(_P p) {
  p.line(.42, .52, .24, .66, w: 6);
  p.line(.58, .52, .76, .66, w: 6);
  p.shape(p.poly([.50, .44, .68, .88, .32, .88]));
  p.disc(.5, .28, .16);
  p.dot(.44, .28, .022);
  p.dot(.56, .28, .022);
  p.arc(.5, .34, .06, 20, 160, w: 3, color: Colors.white);
}

void _sTrain(_P p) {
  p.shape(p.box(.10, .46, .44, .26, .05));
  p.shape(p.box(.54, .30, .32, .42, .05));
  p.shape(p.box(.60, .34, .20, .14, .03), fill: Colors.white);
  p.shape(p.box(.18, .30, .10, .16, .03), fill: p.light);
  p.disc(.24, .76, .09, fill: p.light);
  p.disc(.56, .76, .09, fill: p.light);
  p.disc(.76, .76, .09, fill: p.light);
  p.plainDisc(.20, .18, .06, fill: p.light);
  p.plainDisc(.32, .10, .04, fill: p.light);
}

void _sKite(_P p) {
  p.shape(p.poly([.50, .10, .82, .40, .50, .74, .18, .40]));
  p.line(.50, .10, .50, .74, w: 3.4, color: Colors.white);
  p.line(.18, .40, .82, .40, w: 3.4, color: Colors.white);
  p.arc(.52, .78, .14, 40, 140, w: 3.4);
  p.shape(p.poly([.60, .86, .70, .80, .66, .92]), fill: p.light);
}

void _sTunnel(_P p) {
  p.shape(_arcPath(p, .5, .74, .38, .34, 180, 360));
  p.shape(_arcPath(p, .5, .74, .22, .20, 180, 360), fill: Colors.white);
  p.line(.12, .74, .12, .86, w: 5);
  p.line(.88, .74, .88, .86, w: 5);
}

void _sSandbox(_P p) {
  p.shape(p.box(.10, .52, .80, .12, .04), fill: p.light);
  p.shape(p.box(.08, .60, .84, .28, .05));
  p.shape(p.poly([.56, .50, .80, .50, .76, .26, .60, .26]));
  p.line(.68, .26, .64, .10, w: 4.4);
  p.plainDisc(.26, .44, .07, fill: p.light);
  p.plainDisc(.40, .46, .05, fill: p.light);
}

void _sSwing(_P p) {
  p.line(.20, .18, .34, .90, w: 5.4);
  p.line(.80, .18, .66, .90, w: 5.4);
  p.line(.14, .18, .86, .18, w: 5.4);
  p.line(.40, .18, .40, .62, w: 3.6);
  p.line(.60, .18, .60, .62, w: 3.6);
  p.shape(p.box(.34, .62, .32, .10, .04));
}

// ---------------------------------------------------------------- reading ---

void _sBook(_P p) {
  final left = p.poly([.5, .34, .16, .26, .16, .76, .5, .84]);
  final right = p.poly([.5, .34, .84, .26, .84, .76, .5, .84]);
  p.shape(left, fill: p.light);
  p.shape(right);
  p.line(.5, .34, .5, .84, w: 4.4);
  p.line(.24, .40, .42, .44, w: 3, color: Colors.white);
  p.line(.24, .52, .42, .56, w: 3, color: Colors.white);
  p.line(.58, .44, .76, .40, w: 3, color: Colors.white);
}

void _sBoardBook(_P p) {
  p.shape(p.box(.20, .14, .60, .74, .06));
  p.shape(p.box(.26, .14, .10, .74, .03), fill: p.light);
  p.shape(p.box(.40, .28, .34, .26, .04), fill: Colors.white);
  p.plainDisc(.50, .40, .05, fill: p.light);
  p.line(.40, .66, .74, .66, w: 3.4, color: Colors.white);
  p.line(.40, .76, .64, .76, w: 3.4, color: Colors.white);
}

void _sBookshelf(_P p) {
  p.shape(p.box(.12, .20, .76, .68, .05), fill: p.light);
  p.line(.12, .56, .88, .56, w: 4.4);
  for (final (l, w, h) in [(.18, .13, .30), (.34, .12, .24), (.49, .14, .28), (.66, .15, .22)]) {
    p.shape(p.box(l, .56 - h, w, h, .02));
  }
  for (final (l, w, h) in [(.18, .14, .26), (.35, .12, .20), (.50, .16, .24)]) {
    p.shape(p.box(l, .88 - h, w, h, .02), fill: p.light);
  }
}

void _sPhoto(_P p) {
  p.shape(p.box(.10, .16, .80, .66, .06));
  p.shape(p.box(.18, .24, .64, .50, .03), fill: Colors.white);
  p.disc(.36, .48, .09, fill: p.light);
  p.shape(_arcPath(p, .36, .70, .12, .14, 0, 180), fill: p.light);
  p.disc(.60, .44, .07);
  p.shape(_arcPath(p, .60, .70, .10, .16, 0, 180));
  p.line(.24, .70, .76, .70, w: 3.4, color: p.accent);
}

// ---------------------------------------------------- moving and outdoors ---

void _sStairs(_P p) {
  p.shape(p.poly([.10, .90, .10, .74, .36, .74, .36, .58, .62, .58, .62, .42,
    .88, .42, .88, .90]));
  p.line(.10, .90, .88, .90, w: 4.6);
}

void _sSlide(_P p) {
  p.line(.24, .14, .24, .90, w: 5.4);
  p.line(.24, .14, .34, .14, w: 5);
  p.line(.30, .20, .78, .72, w: 7);
  p.shape(p.poly([.68, .74, .90, .74, .90, .86, .62, .86]), fill: p.light);
  p.line(.24, .40, .24, .40, w: 4);
}

void _sBike(_P p) {
  p.disc(.30, .70, .16, fill: p.light);
  p.disc(.74, .70, .16, fill: p.light);
  p.line(.30, .70, .46, .44, w: 4.6);
  p.line(.46, .44, .68, .44, w: 4.6);
  p.line(.68, .44, .74, .70, w: 4.6);
  p.line(.46, .44, .40, .70, w: 4.6);
  p.line(.40, .36, .54, .36, w: 4.6);
  p.line(.62, .36, .70, .44, w: 4.6);
}

void _sFootprints(_P p) {
  p.shape(_arcPath(p, .34, .40, .13, .20, 0, 360));
  for (final (x, y) in [(.26, .20), (.34, .17), (.42, .20)]) {
    p.plainDisc(x, y, .04, fill: p.light);
  }
  p.shape(_arcPath(p, .66, .68, .13, .20, 0, 360), fill: p.light);
  for (final (x, y) in [(.58, .48), (.66, .45), (.74, .48)]) {
    p.plainDisc(x, y, .04, fill: Colors.white);
  }
}

void _sPuddle(_P p) {
  p.shape(_arcPath(p, .5, .68, .42, .18, 0, 360), fill: p.light);
  p.arc(.5, .68, .28, 200, 340, w: 3.4, color: p.accent);
  p.arc(.5, .68, .14, 200, 340, w: 3.4, color: p.accent);
  p.shape(_arcPath(p, .5, .24, .09, .09, 0, 360));
  p.shape(p.poly([.5, .06, .58, .22, .42, .22]));
}

void _sSun(_P p) {
  for (var i = 0; i < 8; i++) {
    final a = _deg(i * 45);
    final x = .5 + 0.40 * _cos(a), y = .5 + 0.40 * _sin(a);
    final x2 = .5 + 0.28 * _cos(a), y2 = .5 + 0.28 * _sin(a);
    p.line(x2, y2, x, y, w: 5, color: p.accent);
  }
  p.disc(.5, .5, .22);
  p.plainDisc(.42, .46, .025, fill: Colors.white);
  p.plainDisc(.58, .46, .025, fill: Colors.white);
  p.arc(.5, .56, .09, 20, 160, w: 3.2, color: Colors.white);
}

void _sCloudRain(_P p) {
  p.disc(.38, .38, .16, fill: p.light);
  p.disc(.58, .34, .19, fill: p.light);
  p.disc(.72, .42, .14, fill: p.light);
  p.shape(p.box(.26, .42, .56, .18, .09), fill: p.light);
  for (final x in [.34, .50, .66]) {
    p.line(x, .66, x - .04, .84, w: 4.4, color: p.accent);
  }
}

void _sTree(_P p) {
  p.shape(p.box(.44, .50, .12, .40, .04));
  p.disc(.34, .44, .16);
  p.disc(.66, .44, .16);
  p.disc(.5, .34, .20);
  p.plainDisc(.44, .30, .03, fill: Colors.white);
  p.plainDisc(.60, .40, .025, fill: Colors.white);
}

void _sFlower(_P p) {
  p.line(.5, .52, .5, .92, w: 4.6);
  p.shape(p.poly([.5, .72, .72, .62, .56, .80]), fill: p.light);
  for (var i = 0; i < 6; i++) {
    final a = _deg(i * 60);
    p.disc(.5 + 0.18 * _cos(a), .38 + 0.18 * _sin(a), .10);
  }
  p.disc(.5, .38, .11, fill: p.light);
}

void _sBug(_P p) {
  p.oval(.5, .58, .24, .22);
  p.disc(.5, .30, .12, fill: p.light);
  p.line(.5, .36, .5, .80, w: 3.6, color: Colors.white);
  p.line(.34, .48, .22, .34, w: 3.6);
  p.line(.66, .48, .78, .34, w: 3.6);
  p.inkDot(.46, .28, .022);
  p.inkDot(.54, .28, .022);
  for (final (x, y) in [(.40, .50), (.60, .50), (.40, .66), (.60, .66)]) {
    p.plainDisc(x, y, .035, fill: Colors.white);
  }
}

// The ant reads from its three body segments, bent antennae and six legs.
void _sAnt(_P p) {
  for (final side in [-1, 1]) {
    for (final (y, knee, foot) in [(.42, .34, .31), (.48, .48, .50), (.53, .58, .69)]) {
      p.line(.5, y, .5 + side * .20, knee);
      p.line(.5 + side * .20, knee, .5 + side * .30, foot);
    }
    p.line(.5 + side * .06, .23, .5 + side * .13, .11);
    p.line(.5 + side * .13, .11, .5 + side * .21, .10);
  }
  p.oval(.5, .67, .16, .21);
  p.oval(.5, .46, .11, .13);
  p.oval(.5, .29, .13, .12, fill: p.light);
  p.inkDot(.45, .27, .023);
  p.inkDot(.55, .27, .023);
  p.arc(.5, .30, .047, 20, 160, w: 2.7);
}

// ---------------------------------------------------------------- medical ---

void _sDoctorBag(_P p) {
  p.arc(.5, .30, .12, 190, 350, w: 4.6);
  p.shape(p.box(.16, .32, .68, .52, .08));
  p.shape(p.box(.42, .30, .16, .10, .03), fill: p.light);
  p.c.drawRect(Rect.fromCenter(center: p.o(.5, .58), width: p.d(.09), height: p.d(.30)), p.white);
  p.c.drawRect(Rect.fromCenter(center: p.o(.5, .58), width: p.d(.30), height: p.d(.09)), p.white);
}

void _sThermometer(_P p) {
  p.shape(p.box(.44, .12, .12, .58, .06), fill: Colors.white);
  p.shape(p.box(.42, .10, .16, .62, .08));
  p.shape(_arcPath(p, .5, .80, .12, .12, 0, 360));
  p.line(.50, .30, .50, .72, w: 4, color: p.accent);
  for (final y in [.24, .32, .40, .48]) {
    p.line(.58, y, .64, y, w: 2.8);
  }
}

void _sMedicine(_P p) {
  p.shape(p.box(.28, .26, .44, .60, .08));
  p.shape(p.box(.38, .12, .24, .14, .04), fill: p.light);
  p.shape(p.box(.34, .40, .32, .30, .03), fill: Colors.white);
  p.c.drawRect(Rect.fromCenter(center: p.o(.5, .55), width: p.d(.07), height: p.d(.22)), Paint()..color = p.accent);
  p.c.drawRect(Rect.fromCenter(center: p.o(.5, .55), width: p.d(.22), height: p.d(.07)), Paint()..color = p.accent);
}

void _sPlaster(_P p) {
  p.shape(p.box(.14, .40, .72, .24, .11), fill: p.light);
  p.shape(p.box(.36, .38, .28, .28, .05), fill: Colors.white);
  for (final x in [.42, .50, .58]) {
    for (final y in [.44, .52, .60]) {
      p.plainDisc(x, y, .014, fill: p.light);
    }
  }
}

void _sStethoscope(_P p) {
  p.line(.34, .12, .34, .44, w: 5);
  p.line(.66, .12, .66, .44, w: 5);
  p.arc(.5, .44, .16, 0, 180, w: 5);
  p.line(.50, .60, .50, .70, w: 5);
  p.arc(.58, .70, .08, 180, 360, w: 5);
  p.line(.66, .70, .66, .78, w: 5);
  p.disc(.66, .84, .11);
  p.plainDisc(.66, .84, .05, fill: p.light);
}

void _sGlasses(_P p) {
  p.disc(.32, .50, .16, fill: Colors.white);
  p.disc(.68, .50, .16, fill: Colors.white);
  p.arc(.5, .50, .10, 200, 340, w: 4);
  p.line(.16, .46, .08, .38, w: 4);
  p.line(.84, .46, .92, .38, w: 4);
}

// ---------------------------------------------------------------- animals ---

void _sDog(_P p) {
  p.oval(.40, .62, .26, .18);
  p.line(.30, .78, .28, .90, w: 5);
  p.line(.50, .78, .52, .90, w: 5);
  p.line(.18, .58, .08, .44, w: 5);
  p.disc(.70, .34, .15);
  p.shape(p.poly([.60, .24, .54, .10, .70, .20]), fill: p.light);
  p.shape(p.poly([.78, .24, .86, .12, .84, .30]), fill: p.light);
  p.inkDot(.76, .30, .024);
  p.plainDisc(.86, .38, .035, fill: Colors.white);
  p.line(.84, .44, .90, .50, w: 3.4);
}

void _sCat(_P p) {
  p.oval(.38, .62, .24, .17);
  p.line(.28, .76, .26, .90, w: 5);
  p.line(.48, .76, .50, .90, w: 5);
  p.arc(.20, .50, .16, 200, 340, w: 5);
  p.disc(.68, .34, .15);
  p.shape(p.poly([.58, .24, .58, .08, .70, .20]), fill: p.light);
  p.shape(p.poly([.76, .20, .88, .10, .86, .28]), fill: p.light);
  p.inkDot(.62, .32, .024);
  p.inkDot(.74, .32, .024);
  p.line(.82, .36, .94, .32, w: 2.8);
  p.line(.82, .40, .94, .42, w: 2.8);
}

void _sDuck(_P p) {
  p.shape(_arcPath(p, .46, .62, .28, .22, 0, 360));
  p.disc(.66, .34, .14, fill: p.light);
  p.shape(p.poly([.76, .32, .94, .38, .76, .42]), fill: p.light);
  p.inkDot(.70, .30, .022);
  p.shape(p.poly([.30, .62, .20, .50, .34, .52]), fill: p.light);
  p.line(.40, .82, .38, .90, w: 4);
  p.line(.58, .82, .60, .90, w: 4);
}

void _sCow(_P p) {
  p.shape(p.box(.16, .40, .44, .34, .08));
  p.disc(.72, .44, .16, fill: p.light);
  p.shape(p.poly([.62, .30, .58, .16, .70, .22]), fill: p.accent);
  p.shape(p.poly([.80, .30, .86, .16, .88, .32]), fill: p.accent);
  p.inkDot(.68, .42, .022);
  p.inkDot(.78, .42, .022);
  p.shape(p.box(.20, .50, .12, .10, .02), fill: Colors.white);
  p.shape(p.box(.40, .58, .12, .10, .02), fill: Colors.white);
  for (final x in [.24, .40, .54]) {
    p.line(x, .74, x, .90, w: 4.4);
  }
}

void _sBird(_P p) {
  p.shape(_arcPath(p, .46, .56, .26, .20, 0, 360));
  p.disc(.70, .36, .12, fill: p.light);
  p.shape(p.poly([.80, .34, .94, .40, .80, .44]), fill: p.light);
  p.inkDot(.74, .32, .02);
  p.shape(p.poly([.40, .46, .30, .34, .48, .38]), fill: p.light);
  p.line(.44, .72, .42, .86, w: 4);
  p.line(.54, .72, .56, .86, w: 4);
}

void _sFish(_P p) {
  p.shape(_arcPath(p, .48, .52, .28, .20, 0, 360));
  p.shape(p.poly([.76, .52, .94, .36, .94, .68]), fill: p.light);
  p.inkDot(.34, .48, .022);
  p.arc(.44, .56, .12, 20, 120, w: 3.2, color: Colors.white);
  p.shape(p.poly([.50, .36, .58, .22, .62, .38]), fill: p.light);
}

void _sSheep(_P p) {
  for (final (x, y, r) in [(.34, .50, .14), (.48, .44, .15), (.60, .52, .14), (.44, .60, .14)]) {
    p.disc(x, y, r, fill: p.light);
  }
  p.disc(.74, .42, .11);
  p.shape(p.poly([.66, .34, .62, .24, .72, .28]), fill: p.light);
  p.inkDot(.78, .40, .02);
  for (final x in [.36, .52]) {
    p.line(x, .70, x, .88, w: 4.4);
  }
}

void _sFrog(_P p) {
  p.shape(_arcPath(p, .5, .62, .30, .22, 0, 360));
  p.disc(.36, .40, .10, fill: p.light);
  p.disc(.64, .40, .10, fill: p.light);
  p.inkDot(.36, .38, .03);
  p.inkDot(.64, .38, .03);
  p.arc(.5, .64, .14, 20, 160, w: 3.4, color: Colors.white);
  p.line(.26, .80, .20, .90, w: 4.2);
  p.line(.74, .80, .80, .90, w: 4.2);
}

double _cos(double a) => math.cos(a);
double _sin(double a) => math.sin(a);

// ---------------------------------------------------------------- talking ---

void _faceShape(_P p, {double x = .5, double y = .5, double r = .30}) {
  p.disc(x, y, r);
  p.dot(x - r * .34, y - r * .18, r * .10);
  p.dot(x + r * .34, y - r * .18, r * .10);
}

void _sEar(_P p) {
  final outer = Path()
    ..moveTo(p.o(.66, .22).dx, p.o(.66, .22).dy)
    ..cubicTo(p.o(.34, .12).dx, p.o(.34, .12).dy, p.o(.22, .52).dx, p.o(.22, .52).dy, p.o(.36, .70).dx, p.o(.36, .70).dy)
    ..cubicTo(p.o(.46, .82).dx, p.o(.46, .82).dy, p.o(.62, .78).dx, p.o(.62, .78).dy, p.o(.58, .64).dx, p.o(.58, .64).dy);
  p.c.drawPath(
    outer,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12 * p.k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = p.accent,
  );
  p.c.drawPath(
    outer,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4 * p.k
      ..strokeCap = StrokeCap.round
      ..color = p.ink,
  );
  p.arc(.44, .46, .12, 200, 340, w: 4.2, color: Colors.white);
}

void _sTalk(_P p) {
  p.disc(.28, .66, .17);
  p.dot(.22, .62, .022);
  p.dot(.34, .62, .022);
  p.arc(.28, .74, .07, 20, 160, w: 3, color: Colors.white);
  p.disc(.72, .66, .17, fill: p.light);
  p.inkDot(.66, .62, .022);
  p.inkDot(.78, .62, .022);
  p.arc(.72, .74, .07, 20, 160, w: 3, color: Colors.white);
  p.shape(p.box(.10, .16, .30, .22, .08), fill: p.light);
  p.shape(p.poly([.20, .38, .16, .50, .30, .40]), fill: p.light);
  p.shape(p.box(.58, .12, .32, .22, .08));
  p.shape(p.poly([.74, .34, .86, .46, .84, .30]));
}

void _sWhisper(_P p) {
  _faceShape(p, y: .54);
  p.shape(p.box(.44, .58, .12, .26, .06), fill: p.light);
  p.line(.36, .70, .48, .66, w: 4);
  p.arc(.5, .88, .16, 200, 340, w: 4, color: p.accent);
  p.line(.20, .30, .14, .22, w: 3.4, color: p.accent);
  p.line(.80, .30, .86, .22, w: 3.4, color: p.accent);
}

void _sClap(_P p) {
  p.shape(p.box(.12, .46, .26, .30, .10));
  for (final x in [.16, .24, .32]) {
    p.shape(p.box(x, .30, .06, .20, .03));
  }
  p.shape(p.box(.62, .46, .26, .30, .10), fill: p.light);
  for (final x in [.66, .74, .82]) {
    p.shape(p.box(x, .30, .06, .20, .03), fill: p.light);
  }
  p.line(.42, .34, .40, .22, w: 4, color: p.accent);
  p.line(.58, .34, .60, .22, w: 4, color: p.accent);
  p.line(.50, .30, .50, .16, w: 4, color: p.accent);
}

void _sWave(_P p) {
  p.shape(p.box(.34, .40, .32, .30, .12));
  for (final (x, t) in [(.38, .30), (.46, .24), (.54, .24), (.62, .28)]) {
    p.shape(p.box(x - .045, t, .09, .22, .045));
  }
  p.shape(p.poly([.34, .58, .20, .50, .22, .64, .34, .66]), fill: p.light);
  p.arc(.30, .20, .10, 200, 320, w: 4, color: p.accent);
}

void _sHug(_P p) {
  p.shape(_arcPath(p, .38, .74, .17, .24, 0, 360));
  p.shape(_arcPath(p, .62, .74, .17, .24, 0, 360), fill: p.light);
  p.disc(.38, .34, .14);
  p.disc(.62, .34, .14, fill: p.light);
  p.c.drawArc(
    Rect.fromCircle(center: p.o(.5, .46), radius: p.d(.26)),
    _deg(200),
    _deg(140),
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * p.k
      ..strokeCap = StrokeCap.round
      ..color = p.accent,
  );
  p.dot(.33, .32, .022);
  p.dot(.43, .32, .022);
}

void _sFamily(_P p) {
  p.disc(.20, .34, .11);
  p.shape(_arcPath(p, .20, .74, .12, .22, 0, 360));
  p.disc(.50, .24, .12, fill: p.light);
  p.shape(_arcPath(p, .50, .70, .13, .26, 0, 360), fill: p.light);
  p.disc(.80, .36, .10);
  p.shape(_arcPath(p, .80, .76, .11, .20, 0, 360));
  p.line(.10, .92, .90, .92, w: 4, color: p.accent);
}

void _sPhone(_P p) {
  p.shape(p.box(.28, .10, .44, .78, .08));
  p.shape(p.box(.34, .18, .32, .56, .03), fill: Colors.white);
  p.shape(p.box(.38, .24, .24, .16, .05), fill: p.light);
  p.plainDisc(.5, .82, .035, fill: Colors.white);
  p.plainDisc(.5, .46, .03, fill: p.accent);
  p.plainDisc(.5, .56, .03, fill: p.accent);
}

void _sBubble(_P p) {
  p.shape(p.box(.14, .20, .62, .42, .12), fill: p.light);
  p.shape(p.poly([.30, .60, .26, .78, .44, .62]), fill: p.light);
  p.plainDisc(.32, .41, .045, fill: p.accent);
  p.plainDisc(.45, .41, .045, fill: p.accent);
  p.plainDisc(.58, .41, .045, fill: p.accent);
  p.arc(.80, .72, .10, 140, 280, w: 3.4, color: p.accent);
}

void _sMirror(_P p) {
  p.shape(_arcPath(p, .5, .44, .28, .34, 0, 360));
  p.shape(_arcPath(p, .5, .44, .22, .28, 0, 360), fill: Colors.white);
  p.disc(.5, .40, .12, fill: p.light);
  p.dot(.46, .36, .02);
  p.dot(.56, .36, .02);
  p.line(.5, .78, .5, .90, w: 5);
  p.shape(p.box(.34, .86, .32, .08, .04), fill: p.light);
}

void _sNameTag(_P p) {
  p.shape(p.box(.18, .34, .64, .36, .08), fill: p.light);
  p.shape(p.poly([.34, .34, .50, .16, .66, .34]), fill: p.light);
  p.plainDisc(.34, .52, .05, fill: p.accent);
  p.line(.46, .52, .72, .52, w: 4, color: p.accent);
}

// ------------------------------------------------------------------- home ---

void _sBroom(_P p) {
  p.line(.30, .10, .62, .62, w: 7);
  p.shape(p.poly([.52, .58, .76, .44, .88, .88, .50, .92]));
  for (final x in [.60, .68, .76]) {
    p.line(x, .62, x + .04, .88, w: 2.8, color: Colors.white);
  }
}

void _sLaundry(_P p) {
  p.shape(p.box(.32, .26, .20, .20, .04), fill: p.light);
  p.shape(p.box(.52, .30, .16, .16, .04), fill: Colors.white);
  p.shape(p.poly([.14, .44, .86, .44, .78, .90, .22, .90]));
  p.line(.18, .58, .82, .58, w: 3, color: Colors.white);
  p.line(.20, .72, .80, .72, w: 3, color: Colors.white);
  p.arc(.5, .44, .36, 200, 340, w: 4.6);
}

void _sBin(_P p) {
  p.shape(p.poly([.24, .34, .76, .34, .70, .90, .30, .90]));
  p.shape(p.box(.18, .24, .64, .12, .05), fill: p.light);
  p.shape(p.box(.44, .14, .12, .12, .03), fill: p.light);
  for (final x in [.40, .50, .60]) {
    p.line(x, .46, x - .02, .80, w: 3);
  }
}

void _sClock(_P p) {
  p.disc(.5, .54, .32);
  p.plainDisc(.5, .54, .24, fill: Colors.white);
  p.line(.5, .54, .5, .36, w: 5);
  p.line(.5, .54, .64, .60, w: 4);
  p.plainDisc(.5, .54, .03, fill: p.accent);
  p.shape(p.box(.40, .10, .20, .08, .03), fill: p.light);
}

void _sCalendar(_P p) {
  p.shape(p.box(.14, .22, .72, .64, .06));
  p.shape(p.box(.14, .22, .72, .16, .05), fill: p.light);
  for (var row = 0; row < 3; row++) {
    for (var col = 0; col < 4; col++) {
      p.plainDisc(.26 + col * .16, .50 + row * .14, .035, fill: Colors.white);
    }
  }
  p.plainDisc(.42, .50, .035, fill: p.light);
  p.line(.30, .18, .30, .26, w: 4);
  p.line(.70, .18, .70, .26, w: 4);
}

void _sPot(_P p) {
  p.shape(p.box(.18, .44, .64, .40, .10));
  p.shape(p.box(.14, .36, .72, .10, .05), fill: p.light);
  p.shape(p.box(.44, .24, .12, .12, .04), fill: p.light);
  p.arc(.10, .58, .10, -90, 90, w: 5);
  p.arc(.90, .58, .10, 90, 270, w: 5);
}

void _sDoor(_P p) {
  p.shape(p.box(.20, .10, .60, .82, .04));
  p.shape(p.box(.28, .18, .44, .34, .03), fill: p.light);
  p.shape(p.box(.28, .58, .44, .26, .03), fill: p.light);
  p.plainDisc(.70, .56, .035, fill: Colors.white);
}

void _sHome(_P p) {
  p.shape(p.poly([.50, .12, .90, .46, .10, .46]), fill: p.light);
  p.shape(p.box(.18, .44, .64, .46, .03));
  p.shape(p.box(.42, .60, .18, .30, .02), fill: p.light);
  p.shape(p.box(.26, .54, .14, .14, .02), fill: Colors.white);
}

void _sShop(_P p) {
  p.shape(p.box(.14, .40, .72, .50, .04));
  for (var i = 0; i < 4; i++) {
    p.shape(p.poly([.14 + i * .18, .40, .32 + i * .18, .40, .28 + i * .18, .24,
      .10 + i * .18, .24]), fill: i.isEven ? p.light : p.accent.withValues(alpha: .35));
  }
  p.shape(p.box(.22, .56, .26, .24, .02), fill: Colors.white);
  p.shape(p.box(.56, .56, .20, .34, .02), fill: Colors.white);
}

void _sCoin(_P p) {
  p.disc(.5, .54, .30);
  p.plainDisc(.5, .54, .22, fill: p.light);
  p.plainDisc(.5, .54, .10, fill: Colors.white);
  p.arc(.5, .54, .16, _deg(200), _deg(340), w: 3.2, color: p.accent);
}

void _sCarSeat(_P p) {
  p.shape(p.box(.26, .14, .34, .50, .12));
  p.shape(p.box(.26, .50, .56, .26, .08));
  p.shape(p.box(.32, .22, .22, .30, .06), fill: p.light);
  p.line(.36, .22, .48, .54, w: 4.4, color: Colors.white);
  p.line(.54, .22, .48, .54, w: 4.4, color: Colors.white);
  p.shape(p.box(.43, .52, .10, .10, .03), fill: Colors.white);
}

void _sBus(_P p) {
  p.shape(p.box(.10, .26, .80, .52, .08));
  p.shape(p.box(.16, .32, .30, .18, .03), fill: Colors.white);
  p.shape(p.box(.52, .32, .30, .18, .03), fill: Colors.white);
  p.shape(p.box(.16, .58, .66, .08, .02), fill: p.light);
  p.disc(.28, .80, .10, fill: p.light);
  p.disc(.72, .80, .10, fill: p.light);
}

void _sMap(_P p) {
  p.shape(p.poly([.12, .26, .38, .18, .62, .28, .88, .20, .88, .76, .62, .84,
    .38, .74, .12, .82]));
  p.line(.38, .18, .38, .74, w: 3.4, color: Colors.white);
  p.line(.62, .28, .62, .84, w: 3.4, color: Colors.white);
  p.line(.24, .62, .48, .48, w: 4, color: p.accent);
  p.line(.48, .48, .72, .40, w: 4, color: p.accent);
  p.plainDisc(.24, .62, .05, fill: p.light);
  p.plainDisc(.74, .38, .05, fill: p.light);
}

void _sTv(_P p) {
  p.shape(p.box(.10, .20, .80, .54, .06));
  p.shape(p.box(.16, .26, .68, .42, .03), fill: Colors.white);
  p.shape(p.box(.46, .74, .08, .10, .02), fill: p.light);
  p.shape(p.box(.32, .82, .36, .06, .03), fill: p.light);
  p.plainDisc(.5, .47, .10, fill: p.light);
}

void _sMusic(_P p) {
  p.oval(.34, .72, .14, .11);
  p.oval(.66, .64, .14, .11);
  p.line(.46, .70, .46, .26, w: 4.6);
  p.line(.78, .62, .78, .18, w: 4.6);
  p.line(.46, .26, .78, .18, w: 4.6);
}

void _sTablet(_P p) {
  p.shape(p.box(.16, .18, .68, .64, .08));
  p.shape(p.box(.22, .24, .56, .48, .04), fill: Colors.white);
  p.shape(p.box(.30, .32, .40, .10, .03), fill: p.light);
  p.shape(p.box(.30, .48, .28, .08, .03), fill: p.light);
  p.shape(p.box(.30, .60, .34, .06, .03), fill: p.light);
}

// ------------------------------------------------------------------- body ---

void _sEye(_P p) {
  p.shape(_arcPath(p, .5, .52, .36, .24, 0, 360), fill: Colors.white);
  p.disc(.5, .52, .16);
  p.plainDisc(.5, .52, .07, fill: Colors.white);
  p.arc(.5, .52, .30, _deg(200), _deg(340), w: 4.4);
}

void _sNose(_P p) {
  p.shape(p.poly([.50, .14, .78, .60, .66, .76, .34, .76, .22, .60]));
  p.plainDisc(.42, .64, .045, fill: p.light);
  p.plainDisc(.58, .64, .045, fill: p.light);
  p.line(.50, .22, .50, .36, w: 4, color: Colors.white);
}

void _sMouth(_P p) {
  p.shape(_arcPath(p, .5, .52, .34, .26, 0, 360));
  p.shape(p.box(.26, .32, .48, .14, .03), fill: Colors.white);
  p.shape(_arcPath(p, .5, .72, .16, .09, 0, 360), fill: p.light);
}

void _sHand(_P p) {
  for (final (x, t) in [(.30, .26), (.40, .18), (.50, .16), (.60, .22)]) {
    p.shape(p.box(x, t, .09, .28, .045));
  }
  p.shape(p.box(.26, .42, .48, .34, .14));
  p.shape(p.box(.62, .44, .20, .10, .05), fill: p.light);
}

void _sFoot(_P p) {
  p.shape(_arcPath(p, .5, .60, .16, .24, 0, 360));
  p.shape(_arcPath(p, .5, .40, .17, .15, 0, 360));
  for (final (x, y) in [(.36, .24), (.44, .19), (.53, .19), (.61, .24)]) {
    p.plainDisc(x, y, .045, fill: p.light);
  }
  p.plainDisc(.5, .68, .05, fill: Colors.white);
}

void _sHair(_P p) {
  p.disc(.5, .56, .30, fill: p.light);
  final hair = Path()
    ..moveTo(p.o(.20, .52).dx, p.o(.20, .52).dy)
    ..cubicTo(p.o(.16, .14).dx, p.o(.16, .14).dy, p.o(.84, .14).dx, p.o(.84, .14).dy, p.o(.80, .52).dx, p.o(.80, .52).dy)
    ..cubicTo(p.o(.72, .34).dx, p.o(.72, .34).dy, p.o(.28, .34).dx, p.o(.28, .34).dy, p.o(.20, .52).dx, p.o(.20, .52).dy);
  p.shape(hair);
  p.dot(.40, .62, .028);
  p.dot(.60, .62, .028);
  p.arc(.5, .72, .10, 20, 160, w: 3.4, color: Colors.white);
}

// --------------------------------------------------------------- feelings ---

void _sHappy(_P p) {
  _faceShape(p);
  p.arc(.5, .58, .13, 20, 160, w: 4, color: Colors.white);
}

void _sSad(_P p) {
  _faceShape(p, y: .48);
  p.arc(.5, .68, .13, 200, 340, w: 4, color: Colors.white);
  p.shape(p.poly([.34, .60, .40, .72, .30, .74]), fill: p.light);
}

void _sAngry(_P p) {
  _faceShape(p);
  p.line(.32, .34, .44, .40, w: 4.6, color: Colors.white);
  p.line(.68, .34, .56, .40, w: 4.6, color: Colors.white);
  p.arc(.5, .72, .12, 200, 340, w: 4, color: Colors.white);
}

void _sCalmCorner(_P p) {
  p.shape(p.box(.12, .62, .76, .26, .13));
  p.shape(p.box(.24, .44, .52, .22, .11), fill: p.light);
  p.shape(p.box(.36, .28, .28, .18, .09));
  p.plainDisc(.44, .36, .025, fill: Colors.white);
  p.plainDisc(.56, .36, .025, fill: Colors.white);
}

// ---------------------------------------------------------------- school ---

void _sSchoolBag(_P p) {
  p.shape(p.box(.24, .26, .52, .60, .10));
  p.shape(p.box(.34, .36, .32, .22, .06), fill: Colors.white);
  p.arc(.5, .26, .14, 200, 340, w: 5);
  p.line(.34, .34, .34, .58, w: 4.4);
  p.line(.66, .34, .66, .58, w: 4.4);
  p.shape(p.box(.40, .66, .20, .10, .03), fill: p.light);
}

void _sPencil(_P p) {
  p.shape(p.poly([.30, .72, .66, .18, .78, .28, .42, .82]));
  p.shape(p.poly([.30, .72, .42, .82, .24, .90]), fill: p.light);
  p.shape(p.poly([.60, .24, .72, .34, .66, .18, .78, .28]));
  p.line(.36, .66, .46, .74, w: 3, color: Colors.white);
}

void _sScissors(_P p) {
  p.disc(.30, .34, .12, fill: p.light);
  p.disc(.30, .74, .12, fill: p.light);
  p.line(.40, .38, .84, .68, w: 5);
  p.line(.40, .70, .84, .40, w: 5);
  p.plainDisc(.5, .54, .04, fill: p.accent);
}

void _sStar(_P p) {
  final points = <double>[];
  for (var i = 0; i < 10; i++) {
    final a = _deg(-90 + i * 36);
    final r = i.isEven ? .40 : .17;
    points..add(.5 + r * _cos(a))..add(.5 + r * _sin(a));
  }
  p.shape(p.poly(points));
  p.plainDisc(.5, .52, .05, fill: Colors.white);
}

void _sShapes(_P p) {
  p.shape(p.poly([.30, .16, .52, .52, .08, .52]), fill: p.light);
  p.shape(p.box(.56, .18, .30, .30, .05));
  p.shape(_arcPath(p, .34, .76, .16, .16, 0, 360), fill: p.light);
}

void _sCards(_P p) {
  p.shape(p.box(.16, .24, .36, .52, .06), fill: p.light);
  p.shape(p.box(.44, .34, .36, .52, .06));
  p.plainDisc(.62, .52, .06, fill: Colors.white);
  p.line(.52, .68, .72, .68, w: 3.4, color: Colors.white);
  p.plainDisc(.34, .44, .05, fill: Colors.white);
}

void _sJar(_P p) {
  p.shape(p.box(.26, .30, .48, .58, .10));
  p.shape(p.box(.22, .20, .56, .12, .04), fill: p.light);
  p.plainDisc(.40, .62, .05, fill: p.light);
  p.plainDisc(.56, .70, .05, fill: p.light);
  p.plainDisc(.50, .54, .045, fill: p.light);
  p.c.drawRect(
    Rect.fromLTWH(p.o(.30, .40).dx, p.o(.30, .40).dy, p.d(.40), p.d(.10)),
    p.white,
  );
}

void _sBasket(_P p) {
  p.shape(p.poly([.14, .44, .86, .44, .76, .88, .24, .88]));
  p.arc(.5, .44, .34, 200, 340, w: 5.4);
  p.line(.18, .58, .82, .58, w: 3, color: Colors.white);
  p.line(.20, .72, .80, .72, w: 3, color: Colors.white);
  p.shape(p.box(.34, .34, .18, .12, .04), fill: p.light);
  p.shape(p.box(.54, .36, .14, .10, .04), fill: Colors.white);
}

void _sBox(_P p) {
  p.shape(p.poly([.16, .46, .50, .34, .84, .46, .84, .84, .50, .94, .16, .84]));
  p.shape(p.poly([.16, .46, .50, .34, .84, .46, .50, .56]), fill: p.light);
  p.shape(p.box(.40, .12, .20, .20, .04), fill: p.light);
  p.line(.16, .46, .50, .56, w: 4);
  p.line(.84, .46, .50, .56, w: 4);
}

/// Every picture this file can draw, by name.
const _subjects = <String, void Function(_P)>{
  'bottle': _sBottle, 'cup': _sCup, 'sippy': _sSippy, 'spoon': _sSpoon,
  'bowl': _sBowl, 'plate': _sPlate, 'highchair': _sHighchair, 'bib': _sBib,
  'snack-box': _sSnackBox, 'apple': _sApple, 'banana': _sBanana, 'bread': _sBread,
  'egg': _sEgg, 'milk': _sMilk, 'bathtub': _sBathtub, 'sponge': _sSponge,
  'shower': _sShower, 'towel': _sTowel, 'toothbrush': _sToothbrush, 'hairbrush': _sHairbrush,
  'tap': _sTap, 'shirt': _sShirt, 'trousers': _sTrousers, 'socks': _sSocks,
  'shoe': _sShoe, 'coat': _sCoat, 'hat': _sHat, 'nappy': _sNappy,
  'zip': _sZip, 'bed': _sBed, 'cot': _sCot, 'blanket': _sBlanket,
  'moon': _sMoon, 'lamp': _sLamp, 'teddy': _sTeddy, 'ball': _sBall,
  'blocks': _sBlocks, 'puzzle': _sPuzzle, 'bubbles': _sBubbles, 'drum': _sDrum,
  'toy-car': _sToyCar, 'doll': _sDoll, 'train': _sTrain, 'kite': _sKite,
  'tunnel': _sTunnel, 'sandbox': _sSandbox, 'swing': _sSwing, 'book': _sBook,
  'board-book': _sBoardBook, 'bookshelf': _sBookshelf, 'photo': _sPhoto, 'stairs': _sStairs,
  'slide': _sSlide, 'bike': _sBike, 'footprints': _sFootprints, 'puddle': _sPuddle,
  'sun': _sSun, 'cloud-rain': _sCloudRain, 'tree': _sTree, 'flower': _sFlower,
  'bug': _sBug, 'doctor-bag': _sDoctorBag, 'thermometer': _sThermometer, 'medicine': _sMedicine,
  'plaster': _sPlaster, 'stethoscope': _sStethoscope, 'glasses': _sGlasses, 'dog': _sDog,
  'cat': _sCat, 'duck': _sDuck, 'cow': _sCow, 'bird': _sBird,
  'fish': _sFish, 'sheep': _sSheep, 'frog': _sFrog, 'ear': _sEar,
  'talk': _sTalk, 'whisper': _sWhisper, 'clap': _sClap, 'wave': _sWave,
  'hug': _sHug, 'family': _sFamily, 'phone': _sPhone, 'bubble': _sBubble,
  'mirror': _sMirror, 'name-tag': _sNameTag, 'speaking': _sSpeaking, 'broom': _sBroom,
  'laundry': _sLaundry, 'bin': _sBin, 'clock': _sClock, 'calendar': _sCalendar,
  'pot': _sPot, 'door': _sDoor, 'home': _sHome, 'shop': _sShop,
  'coin': _sCoin, 'car-seat': _sCarSeat, 'bus': _sBus, 'map': _sMap,
  'tv': _sTv, 'music': _sMusic, 'tablet': _sTablet, 'eye': _sEye,
  'nose': _sNose, 'mouth': _sMouth, 'hand': _sHand, 'foot': _sFoot,
  'hair': _sHair, 'happy': _sHappy, 'sad': _sSad, 'angry': _sAngry,
  'calm-corner': _sCalmCorner, 'school-bag': _sSchoolBag, 'pencil': _sPencil, 'scissors': _sScissors,
  'star': _sStar, 'shapes': _sShapes, 'cards': _sCards, 'jar': _sJar,
  'basket': _sBasket, 'box': _sBox, 'ant': _sAnt,
};

/// Every picture name, for the drawing sheet the tests render.
const artSubjects = <String>[
  'bottle', 'cup', 'sippy', 'spoon', 'bowl',
  'plate', 'highchair', 'bib', 'snack-box', 'apple',
  'banana', 'bread', 'egg', 'milk', 'bathtub',
  'sponge', 'shower', 'towel', 'toothbrush', 'hairbrush',
  'tap', 'shirt', 'trousers', 'socks', 'shoe',
  'coat', 'hat', 'nappy', 'zip', 'bed',
  'cot', 'blanket', 'moon', 'lamp', 'teddy',
  'ball', 'blocks', 'puzzle', 'bubbles', 'drum',
  'toy-car', 'doll', 'train', 'kite', 'tunnel',
  'sandbox', 'swing', 'book', 'board-book', 'bookshelf',
  'photo', 'stairs', 'slide', 'bike', 'footprints',
  'puddle', 'sun', 'cloud-rain', 'tree', 'flower',
  'bug', 'doctor-bag', 'thermometer', 'medicine', 'plaster',
  'stethoscope', 'glasses', 'dog', 'cat', 'duck',
  'cow', 'bird', 'fish', 'sheep', 'frog',
  'ear', 'talk', 'whisper', 'clap', 'wave',
  'hug', 'family', 'phone', 'bubble', 'mirror',
  'name-tag', 'speaking', 'broom', 'laundry', 'bin',
  'clock', 'calendar', 'pot', 'door', 'home',
  'shop', 'coin', 'car-seat', 'bus', 'map',
  'tv', 'music', 'tablet', 'eye', 'nose',
  'mouth', 'hand', 'foot', 'hair', 'happy',
  'sad', 'angry', 'calm-corner', 'school-bag', 'pencil',
  'scissors', 'star', 'shapes', 'cards', 'jar',
  'basket', 'box', 'ant',
];

/// The words a title can carry, each mapped to the picture that shows it.
/// A word is listed once, with the object it really means, so a title about
/// changing a nappy never pulls in the wrong object.
const _byWord = <String, String>{
  'bath': 'bathtub', 'bathing': 'bathtub', 'bathtub': 'bathtub', 'wash': 'sponge',
  'washing': 'sponge', 'soap': 'sponge', 'shower': 'shower', 'splash': 'puddle',
  'splashing': 'puddle', 'water': 'tap', 'tap': 'tap', 'bubbles': 'bubbles',
  'bubble': 'bubbles', 'toothbrush': 'toothbrush', 'teeth': 'toothbrush', 'tooth': 'toothbrush',
  'towel': 'towel', 'nappy': 'nappy', 'nappies': 'nappy', 'book': 'book',
  'books': 'bookshelf', 'story': 'book', 'stories': 'book', 'read': 'book',
  'reading': 'book', 'page': 'board-book', 'pages': 'board-book', 'rhyme': 'music',
  'rhymes': 'music', 'song': 'music', 'songs': 'music', 'sing': 'music',
  'singing': 'music', 'hum': 'music', 'humming': 'music', 'drink': 'cup',
  'drinking': 'cup', 'cup': 'cup', 'milk': 'milk', 'juice': 'cup',
  'bottle': 'bottle', 'eat': 'plate', 'eating': 'plate', 'food': 'plate',
  'meal': 'plate', 'breakfast': 'bowl', 'lunch': 'plate', 'dinner': 'plate',
  'spoon': 'spoon', 'snack': 'snack-box', 'apple': 'apple', 'banana': 'banana',
  'bread': 'bread', 'egg': 'egg', 'shoe': 'shoe', 'shoes': 'shoe',
  'socks': 'socks', 'sock': 'socks', 'coat': 'coat', 'jacket': 'coat',
  'hat': 'hat', 'shirt': 'shirt', 'trousers': 'trousers', 'dress': 'shirt',
  'zip': 'zip', 'button': 'zip', 'buttons': 'zip', 'bed': 'bed',
  'sleep': 'bed', 'nap': 'cot', 'cot': 'cot', 'rest': 'bed',
  'blanket': 'blanket', 'pillow': 'bed', 'goodnight': 'moon', 'ball': 'ball',
  'blocks': 'blocks', 'puzzle': 'puzzle', 'drum': 'drum', 'car': 'toy-car',
  'cars': 'toy-car', 'bus': 'bus', 'train': 'train', 'kite': 'kite',
  'tunnel': 'tunnel', 'sandbox': 'sandbox', 'swing': 'swing', 'slide': 'slide',
  'bike': 'bike', 'stairs': 'stairs', 'walk': 'footprints', 'walking': 'footprints',
  'run': 'footprints', 'jump': 'footprints', 'dance': 'music', 'climb': 'stairs',
  'dog': 'dog', 'cat': 'cat', 'duck': 'duck', 'cow': 'cow',
  'bird': 'bird', 'fish': 'fish', 'sheep': 'sheep', 'frog': 'frog',
  'animal': 'dog', 'animals': 'dog', 'pet': 'cat', 'sun': 'sun',
  'weather': 'cloud-rain', 'rain': 'cloud-rain', 'tree': 'tree', 'flower': 'flower',
  'flowers': 'flower', 'park': 'tree', 'outside': 'sun', 'puddle': 'puddle',
  'bug': 'bug', 'insect': 'bug', 'doctor': 'doctor-bag', 'medicine': 'medicine',
  'thermometer': 'thermometer', 'plaster': 'plaster', 'bandage': 'plaster', 'glasses': 'glasses',
  'ear': 'ear', 'ears': 'ear', 'listen': 'ear', 'listening': 'ear',
  'hear': 'ear', 'sound': 'ear', 'sounds': 'ear', 'noise': 'ear',
  'whisper': 'whisper', 'quiet': 'whisper', 'clap': 'clap', 'clapping': 'clap',
  'syllables': 'clap', 'syllable': 'clap', 'hello': 'wave', 'bye': 'wave',
  'goodbye': 'wave', 'wave': 'wave', 'hug': 'hug', 'cuddle': 'hug',
  'family': 'family', 'grandma': 'family', 'grandparent': 'family', 'phone': 'phone',
  'call': 'phone', 'mirror': 'mirror', 'name': 'name-tag', 'names': 'name-tag',
  'photo': 'photo', 'picture': 'photo', 'pictures': 'photo', 'shop': 'shop',
  'shopping': 'shop', 'money': 'coin', 'pay': 'coin', 'seat': 'car-seat',
  'map': 'map', 'tv': 'tv', 'tablet': 'tablet', 'screen': 'tablet',
  'clock': 'clock', 'time': 'clock', 'calendar': 'calendar', 'cook': 'pot',
  'cooking': 'pot', 'kitchen': 'pot', 'recipe': 'pot', 'door': 'door',
  'knock': 'door', 'home': 'home', 'house': 'home', 'tidy': 'broom',
  'broom': 'broom', 'laundry': 'laundry', 'bin': 'bin', 'basket': 'basket',
  'jar': 'jar', 'cards': 'cards', 'card': 'cards', 'box': 'box',
  'eye': 'eye', 'eyes': 'eye', 'nose': 'nose', 'mouth': 'mouth',
  'hand': 'hand', 'hands': 'hand', 'foot': 'foot', 'feet': 'foot',
  'hair': 'hair', 'body': 'hand', 'happy': 'happy', 'sad': 'sad',
  'angry': 'angry', 'feelings': 'happy', 'feeling': 'happy', 'calm': 'calm-corner',
  'scared': 'sad', 'tired': 'sad', 'school': 'school-bag', 'bag': 'school-bag',
  'pencil': 'pencil', 'scissors': 'scissors', 'star': 'star', 'shapes': 'shapes',
  'colour': 'shapes', 'colours': 'shapes', 'letter': 'pencil', 'letters': 'pencil',
};
