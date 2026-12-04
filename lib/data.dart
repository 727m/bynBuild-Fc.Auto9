import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kAccent = Color(0xFF00E676);
const kBg = Color(0xFF0A0F1F);
const kCard = Color(0xFF151C33);

const Map<String, List<List<String>>> kFormations = {
  '4-3-3': [['LW', 'ST', 'RW'], ['CM', 'CM', 'CM'], ['LB', 'CB', 'CB', 'RB'], ['GK']],
  '4-4-2': [['ST', 'ST'], ['LM', 'CM', 'CM', 'RM'], ['LB', 'CB', 'CB', 'RB'], ['GK']],
  '4-2-3-1': [['ST'], ['LM', 'CAM', 'RM'], ['CDM', 'CDM'], ['LB', 'CB', 'CB', 'RB'], ['GK']],
  '3-5-2': [['ST', 'ST'], ['LM', 'CM', 'CDM', 'CM', 'RM'], ['CB', 'CB', 'CB'], ['GK']],
  '5-3-2': [['ST', 'ST'], ['CM', 'CM', 'CM'], ['LB', 'CB', 'CB', 'CB', 'RB'], ['GK']],
};
const List<String> kPositions = ['GK', 'CB', 'LB', 'RB', 'CDM', 'CM', 'CAM', 'LM', 'RM', 'LW', 'RW', 'CF', 'ST'];

List<String> slotsOf(String f) => (kFormations[f] ?? kFormations['4-3-3']!).expand((r) => r).toList();

String lineOf(String pos) {
  switch (pos) {
    case 'GK':
      return 'gk';
    case 'CB':
    case 'LB':
    case 'RB':
      return 'def';
    case 'CM':
    case 'CDM':
    case 'CAM':
    case 'LM':
    case 'RM':
      return 'mid';
    default:
      return 'att';
  }
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
String dstr(DateTime d) => '${d.year}/${d.month}/${d.day}';
String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
DateTime _monday(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
String periodKey(bool weekly) {
  final n = DateTime.now();
  return weekly ? 'w${dayKey(_monday(n))}' : dayKey(n);
}

int daysUntil(int ts) {
  final n = DateTime.now();
  final e = DateTime.fromMillisecondsSinceEpoch(ts);
  return DateTime(e.year, e.month, e.day).difference(DateTime(n.year, n.month, n.day)).inDays;
}

class Mission {
  String id;
  String title;
  bool weekly;
  String? doneKey;
  Mission(this.id, this.title, this.weekly, [this.doneKey]);
  bool get done => doneKey == periodKey(weekly);
  Map<String, dynamic> toJson() => {'i': id, 't': title, 'w': weekly, 'd': doneKey};
  factory Mission.fromJson(Map<String, dynamic> j) =>
      Mission((j['i'] ?? newId()).toString(), (j['t'] ?? '').toString(), j['w'] == true, j['d'] as String?);
}

class EventItem {
  String id;
  String name;
  int endTs;
  int total;
  int done;
  String reward;
  EventItem(this.id, this.name, this.endTs, this.total, {this.done = 0, this.reward = ''});
  int get remaining => total - done < 0 ? 0 : total - done;
  int get daysLeft => daysUntil(endTs);
  Map<String, dynamic> toJson() => {'i': id, 'n': name, 'e': endTs, 't': total, 'd': done, 'r': reward};
  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
      (j['i'] ?? newId()).toString(), (j['n'] ?? '').toString(), (j['e'] as num?)?.toInt() ?? 0, (j['t'] as num?)?.toInt() ?? 1,
      done: (j['d'] as num?)?.toInt() ?? 0, reward: (j['r'] ?? '').toString());
}

class RewardItem {
  String id;
  String title;
  String source;
  int? expiryTs;
  bool claimed;
  RewardItem(this.id, this.title, this.source, {this.expiryTs, this.claimed = false});
  int? get daysLeft => expiryTs == null ? null : daysUntil(expiryTs!);
  Map<String, dynamic> toJson() => {'i': id, 't': title, 's': source, 'e': expiryTs, 'c': claimed};
  factory RewardItem.fromJson(Map<String, dynamic> j) => RewardItem(
      (j['i'] ?? newId()).toString(), (j['t'] ?? '').toString(), (j['s'] ?? '').toString(),
      expiryTs: (j['e'] as num?)?.toInt(), claimed: j['c'] == true);
}

class Player {
  String name;
  String pos;
  int ovr;
  Player(this.name, this.pos, this.ovr);
  Map<String, dynamic> toJson() => {'n': name, 'p': pos, 'o': ovr};
  factory Player.fromJson(Map<String, dynamic> j) =>
      Player((j['n'] ?? '').toString(), (j['p'] ?? 'CM').toString(), (j['o'] as num?)?.toInt() ?? 0);
}

class Advice {
  final int level; // 2 عاجل، 1 مهم، 0 معلومة
  final String text;
  Advice(this.level, this.text);
}

class BuildResult {
  final List<Player?> xi;
  final List<String> notes;
  final double? avg;
  BuildResult(this.xi, this.notes, this.avg);
}

int _score(Player p, String slot) {
  if (p.pos == slot) return p.ovr;
  final a = lineOf(p.pos), b = lineOf(slot);
  if (a == 'gk' || b == 'gk') return p.ovr - 60;
  if (a == b) return p.ovr - 4;
  return p.ovr - 12;
}

BuildResult buildBest(List<Player> pool, String formation) {
  final slots = slotsOf(formation);
  final xi = List<Player?>.filled(11, null);
  final cands = <List<int>>[];
  for (var s = 0; s < slots.length; s++) {
    for (var p = 0; p < pool.length; p++) {
      cands.add([s, p, _score(pool[p], slots[s])]);
    }
  }
  cands.sort((a, b) => b[2].compareTo(a[2]));
  final usedS = <int>{};
  final usedP = <int>{};
  for (final c in cands) {
    if (usedS.contains(c[0]) || usedP.contains(c[1])) continue;
    xi[c[0]] = pool[c[1]];
    usedS.add(c[0]);
    usedP.add(c[1]);
    if (usedS.length == 11) break;
  }
  final notes = <String>[];
  var sum = 0;
  var n = 0;
  for (var i = 0; i < 11; i++) {
    final p = xi[i];
    if (p == null) continue;
    sum += p.ovr;
    n++;
    if (p.pos != slots[i]) notes.add('${p.name.isEmpty ? p.pos : p.name} (${p.pos}) يلعب كـ ${slots[i]}');
  }
  if (n < 11) notes.add('ينقصك ${11 - n} لاعبين لإكمال التشكيلة');
  return BuildResult(xi, notes, n == 0 ? null : sum / n);
}

class AppState extends ChangeNotifier {
  List<Mission> missions = [];
  List<EventItem> events = [];
  List<RewardItem> rewards = [];
  List<Player> pool = [];
  String formation = '4-3-3';
  int streak = 0;
  String? lastFull;
  bool loaded = false;

  List<Mission> get dailies => missions.where((m) => !m.weekly).toList();
  List<Mission> get weeklies => missions.where((m) => m.weekly).toList();

  int get streakNow {
    if (lastFull == null) return 0;
    final n = DateTime.now();
    final y = dayKey(DateTime(n.year, n.month, n.day - 1));
    return (lastFull == dayKey(n) || lastFull == y) ? streak : 0;
  }

  void toggle(Mission m) {
    m.doneKey = m.done ? null : periodKey(m.weekly);
    _streak();
    touch();
  }

  void removeMission(Mission m) {
    missions.remove(m);
    _streak();
    touch();
  }

  void _streak() {
    final d = dailies;
    final n = DateTime.now();
    final today = dayKey(n);
    final y = dayKey(DateTime(n.year, n.month, n.day - 1));
    final all = d.isNotEmpty && d.every((m) => m.done);
    if (all && lastFull != today) {
      streak = lastFull == y ? streak + 1 : 1;
      lastFull = today;
    } else if (!all && lastFull == today) {
      streak = streak > 0 ? streak - 1 : 0;
      lastFull = streak > 0 ? y : null;
    }
  }

  List<Advice> advice() {
    final out = <Advice>[];
    final evs = events.where((e) => e.remaining > 0 && e.daysLeft >= 0).toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    for (final e in evs) {
      final need = (e.remaining / (e.daysLeft + 1)).ceil();
      if (e.daysLeft == 0) {
        out.add(Advice(2, 'حدث "${e.name}" ينتهي اليوم وباقي ${e.remaining} مرحلة.'));
      } else {
        out.add(Advice(need >= 6 ? 2 : 1, 'حدث "${e.name}": باقي ${e.remaining} مرحلة خلال ${e.daysLeft} يوم، المطلوب ≈ $need يوميًا.'));
      }
    }
    final missed = events.where((e) => e.remaining > 0 && e.daysLeft < 0).length;
    if (missed > 0) out.add(Advice(0, '$missed حدث انتهى قبل اكتماله.'));
    for (final r in rewards) {
      final d = r.daysLeft;
      if (!r.claimed && d != null && d >= 0 && d <= 2) {
        out.add(Advice(2, 'استلم "${r.title}" قبل انتهائه خلال $d يوم.'));
      }
    }
    final un = rewards.where((r) => !r.claimed).length;
    if (un > 0) out.add(Advice(1, 'لديك $un مكافآت لم تُستلم بعد.'));
    final dl = dailies.where((m) => !m.done).length;
    if (dl > 0) {
      out.add(Advice(1, 'باقي $dl مهام يومية اليوم.'));
      if (streakNow > 0) out.add(Advice(2, 'أنجزها لتحافظ على سلسلة $streakNow يوم.'));
    }
    final wl = weeklies.where((m) => !m.done).length;
    if (wl > 0) {
      out.add(Advice(DateTime.now().weekday >= 5 ? 2 : 0, 'باقي $wl مهام أسبوعية${DateTime.now().weekday >= 5 ? " والأسبوع يقترب من نهايته" : ""}.'));
    }
    if (pool.isEmpty) out.add(Advice(0, 'أضف لاعبيك في تبويب التشكيلة ليقترح لك التطبيق أفضل 11.'));
    if (missions.isEmpty && events.isEmpty) out.add(Advice(0, 'ابدأ بإضافة مهامك وأحداثك لتظهر لك خطة التقدم.'));
    if (out.isEmpty) out.add(Advice(0, 'كل شيء مكتمل حاليًا 👌'));
    out.sort((a, b) => b.level.compareTo(a.level));
    return out;
  }

  Map<String, dynamic> toJson() => {
        'missions': missions.map((e) => e.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
        'rewards': rewards.map((e) => e.toJson()).toList(),
        'pool': pool.map((e) => e.toJson()).toList(),
        'formation': formation,
        'streak': streak,
        'lastFull': lastFull,
      };

  List<T> _list<T>(dynamic v, T Function(Map<String, dynamic>) f) =>
      v is List ? v.whereType<Map>().map((e) => f(Map<String, dynamic>.from(e))).toList() : <T>[];

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString('fcauto_v1');
      if (s != null) {
        final j = jsonDecode(s) as Map<String, dynamic>;
        missions = _list(j['missions'], Mission.fromJson);
        events = _list(j['events'], EventItem.fromJson);
        rewards = _list(j['rewards'], RewardItem.fromJson);
        pool = _list(j['pool'], Player.fromJson);
        final f = j['formation'];
        formation = f is String && kFormations.containsKey(f) ? f : '4-3-3';
        streak = (j['streak'] as num?)?.toInt() ?? 0;
        lastFull = j['lastFull'] as String?;
      }
    } catch (_) {}
    loaded = true;
    notifyListeners();
  }

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('fcauto_v1', jsonEncode(toJson()));
    } catch (_) {}
  }

  void touch() {
    save();
    notifyListeners();
  }
}

final AppState app = AppState();

class Live extends StatelessWidget {
  final Widget Function(BuildContext) builder;
  const Live(this.builder, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: app, builder: (c, _) => builder(c));
}

Widget hubCard(Widget child, {EdgeInsets padding = const EdgeInsets.all(14), EdgeInsets margin = const EdgeInsets.only(bottom: 12)}) =>
    Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
      child: child,
    );

void toast(BuildContext c, String m) {
  ScaffoldMessenger.of(c).hideCurrentSnackBar();
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
}

Future<String?> askText(BuildContext c, String title, {String initial = '', String hint = ''}) {
  final ctl = TextEditingController(text: initial);
  return showDialog<String>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(controller: ctl, autofocus: true, decoration: InputDecoration(hintText: hint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: const Text('حفظ')),
      ],
    ),
  );
}

Future<bool> confirm(BuildContext c, String msg) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (ctx) => AlertDialog(
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد')),
      ],
    ),
  );
  return r == true;
}
