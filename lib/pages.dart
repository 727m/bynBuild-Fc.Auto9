import 'package:flutter/material.dart';
import 'data.dart';

// ───────────────────────── الرئيسية ─────────────────────────
class HomePage extends StatelessWidget {
  final void Function(int) go;
  const HomePage({super.key, required this.go});

  Widget _ring(String label, int done, int total) {
    return hubCard(
      Column(children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Stack(children: [
            Positioned.fill(
              child: CircularProgressIndicator(value: total == 0 ? 0 : done / total, strokeWidth: 6, backgroundColor: Colors.white12),
            ),
            Center(child: Text('$done/$total', style: const TextStyle(fontWeight: FontWeight.bold))),
          ]),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
      ]),
      margin: EdgeInsets.zero,
    );
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final d = app.dailies, w = app.weeklies;
        final adv = app.advice();
        return SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            const Text('FC AUTO PRO', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kAccent, letterSpacing: 1)),
            const Text('Your FC Mobile Progress, Automated.', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _ring('مهام اليوم', d.where((m) => m.done).length, d.length)),
              const SizedBox(width: 8),
              Expanded(child: _ring('مهام الأسبوع', w.where((m) => m.done).length, w.length)),
              const SizedBox(width: 8),
              Expanded(
                child: hubCard(
                  Column(children: [
                    const SizedBox(height: 6),
                    const Icon(Icons.local_fire_department, color: Colors.orange, size: 34),
                    Text('${app.streakNow}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Text('يوم متتالي', style: TextStyle(fontSize: 12, color: Colors.white60)),
                    const SizedBox(height: 4),
                  ]),
                  margin: EdgeInsets.zero,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            hubCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.auto_awesome, color: kAccent, size: 20),
                SizedBox(width: 8),
                Text('المساعد الذكي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ]),
              const SizedBox(height: 10),
              for (final a in adv)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(a.level == 2 ? Icons.priority_high : Icons.info_outline,
                        size: 18, color: a.level == 2 ? Colors.redAccent : (a.level == 1 ? Colors.orangeAccent : Colors.white54)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(a.text, style: const TextStyle(height: 1.4))),
                  ]),
                ),
            ])),
            Wrap(spacing: 8, children: [
              ActionChip(avatar: const Icon(Icons.checklist, size: 18), label: const Text('المهام'), onPressed: () => go(1)),
              ActionChip(avatar: const Icon(Icons.emoji_events, size: 18), label: const Text('الأحداث'), onPressed: () => go(2)),
              ActionChip(avatar: const Icon(Icons.sports_soccer, size: 18), label: const Text('التشكيلة'), onPressed: () => go(3)),
            ]),
            const SizedBox(height: 14),
            const Text(
              'التطبيق يتابع تقدمك ويخطط معك، ولا يلعب المباريات ولا يتصل بحسابك في اللعبة. تُسجَّل التحديثات يدويًا وتُحفظ على جهازك فقط.',
              style: TextStyle(fontSize: 11, color: Colors.white38, height: 1.5),
            ),
          ]),
        );
      });
}

// ───────────────────────── المهام ─────────────────────────
class MissionsPage extends StatefulWidget {
  const MissionsPage({super.key});
  @override
  State<MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends State<MissionsPage> {
  bool weekly = false;

  Future<void> _add() async {
    final t = await askText(context, weekly ? 'مهمة أسبوعية جديدة' : 'مهمة يومية جديدة', hint: 'اسم المهمة');
    if (t == null || t.isEmpty) return;
    app.missions.add(Mission(newId(), t, weekly));
    app.touch();
  }

  Future<void> _del(Mission m) async {
    final ok = await confirm(context, 'حذف "${m.title}"؟');
    if (ok) app.removeMission(m);
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final list = weekly ? app.weeklies : app.dailies;
        return SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('يومية'), icon: Icon(Icons.today)),
                ButtonSegment(value: true, label: Text('أسبوعية'), icon: Icon(Icons.date_range)),
              ],
              selected: {weekly},
              onSelectionChanged: (s) => setState(() => weekly = s.first),
            ),
            const SizedBox(height: 12),
            if (list.isEmpty) hubCard(const Text('لا توجد مهام بعد. أضف المهام التي تظهر لك في اللعبة وتابع إنجازها من هنا.', style: TextStyle(height: 1.5))),
            for (final m in list)
              hubCard(
                Row(children: [
                  Checkbox(value: m.done, onChanged: (_) => app.toggle(m)),
                  Expanded(
                    child: Text(m.title,
                        style: TextStyle(
                            fontSize: 15,
                            color: m.done ? Colors.white38 : Colors.white,
                            decoration: m.done ? TextDecoration.lineThrough : null)),
                  ),
                  IconButton(icon: const Icon(Icons.delete_outline, size: 20), onPressed: () => _del(m)),
                ]),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                margin: const EdgeInsets.only(bottom: 8),
              ),
            const SizedBox(height: 4),
            FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('إضافة مهمة')),
            const SizedBox(height: 10),
            Text(
              weekly ? 'تُصفَّر المهام الأسبوعية تلقائيًا كل يوم اثنين.' : 'تُصفَّر المهام اليومية تلقائيًا كل يوم جديد. إنجاز كل المهام اليومية يزيد سلسلتك.',
              style: const TextStyle(fontSize: 11, color: Colors.white38),
            ),
          ]),
        );
      });
}

// ───────────────────────── الأحداث والمكافآت ─────────────────────────
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});
  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  bool rewards = false;

  Future<void> _eventDialog({EventItem? e}) async {
    final name = TextEditingController(text: e?.name ?? '');
    final total = TextEditingController(text: e == null ? '' : '${e.total}');
    final reward = TextEditingController(text: e?.reward ?? '');
    DateTime? end = e == null ? null : DateTime.fromMillisecondsSinceEpoch(e.endTs);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(e == null ? 'حدث جديد' : 'تعديل الحدث'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الحدث')),
              TextField(controller: total, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد المراحل')),
              TextField(controller: reward, decoration: const InputDecoration(labelText: 'الجائزة (اختياري)')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: end ?? DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) setS(() => end = d);
                },
                icon: const Icon(Icons.event),
                label: Text(end == null ? 'تاريخ انتهاء الحدث' : dstr(end!)),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final n = name.text.trim();
    final t = int.tryParse(total.text.trim());
    final en = end;
    if (n.isEmpty || t == null || t < 1 || en == null) {
      toast(context, 'أدخل الاسم وعدد المراحل وتاريخ الانتهاء');
      return;
    }
    if (e == null) {
      app.events.add(EventItem(newId(), n, en.millisecondsSinceEpoch, t, reward: reward.text.trim()));
    } else {
      e.name = n;
      e.total = t;
      e.endTs = en.millisecondsSinceEpoch;
      e.reward = reward.text.trim();
      if (e.done > e.total) e.done = e.total;
    }
    app.touch();
  }

  Future<void> _rewardDialog() async {
    final title = TextEditingController();
    final source = TextEditingController();
    DateTime? end;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('مكافأة جديدة'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: const InputDecoration(labelText: 'المكافأة')),
              TextField(controller: source, decoration: const InputDecoration(labelText: 'المصدر (اختياري)')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: end ?? DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) setS(() => end = d);
                },
                icon: const Icon(Icons.event),
                label: Text(end == null ? 'تاريخ الانتهاء (اختياري)' : dstr(end!)),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    if (title.text.trim().isEmpty) {
      toast(context, 'اكتب اسم المكافأة');
      return;
    }
    app.rewards.add(RewardItem(newId(), title.text.trim(), source.text.trim(), expiryTs: end?.millisecondsSinceEpoch));
    app.touch();
  }

  void _step(EventItem e, int d) {
    final v = e.done + d;
    if (v < 0 || v > e.total) return;
    e.done = v;
    app.touch();
  }

  Widget _eventCard(EventItem e) {
    final left = e.daysLeft;
    final double need = e.remaining == 0 ? 0 : e.remaining / (left < 0 ? 1 : left + 1);
    final status = e.remaining == 0
        ? 'مكتمل ✅'
        : left < 0
            ? 'انتهى'
            : left == 0
                ? 'ينتهي اليوم'
                : 'متبقي $left يوم';
    return hubCard(
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(e.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                await _eventDialog(e: e);
              } else {
                final ok = await confirm(context, 'حذف "${e.name}"؟');
                if (ok) {
                  app.events.remove(e);
                  app.touch();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('تعديل')),
              PopupMenuItem(value: 'del', child: Text('حذف')),
            ],
          ),
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: e.total == 0 ? 0 : e.done / e.total, minHeight: 8, borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 8),
        Text('${e.done}/${e.total} مرحلة • $status'),
        if (e.remaining > 0 && left >= 0) Text('المطلوب ≈ ${need.ceil()} مرحلة يوميًا', style: const TextStyle(color: kAccent)),
        if (e.reward.isNotEmpty) Text('الجائزة: ${e.reward}', style: const TextStyle(color: Colors.white60)),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          IconButton.filledTonal(onPressed: () => _step(e, -1), icon: const Icon(Icons.remove)),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: () => _step(e, 1), icon: const Icon(Icons.add)),
        ]),
      ]),
    );
  }

  Widget _rewardTile(RewardItem r) {
    final d = r.daysLeft;
    final urgent = !r.claimed && d != null && d >= 0 && d <= 2;
    final parts = <String>[
      if (r.source.isNotEmpty) r.source,
      if (r.expiryTs != null) 'ينتهي ${dstr(DateTime.fromMillisecondsSinceEpoch(r.expiryTs!))}',
    ];
    return hubCard(
      Row(children: [
        Checkbox(value: r.claimed, onChanged: (v) {
          r.claimed = v ?? false;
          app.touch();
        }),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title,
                style: TextStyle(
                    fontSize: 15,
                    color: r.claimed ? Colors.white38 : Colors.white,
                    decoration: r.claimed ? TextDecoration.lineThrough : null)),
            if (parts.isNotEmpty) Text(parts.join(' • '), style: TextStyle(fontSize: 12, color: urgent ? Colors.redAccent : Colors.white54)),
          ]),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, size: 20),
          onPressed: () {
            app.rewards.remove(r);
            app.touch();
          },
        ),
      ]),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      margin: const EdgeInsets.only(bottom: 8),
    );
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final evs = [...app.events]..sort((a, b) {
            final ra = a.remaining == 0 ? 1 : 0, rb = b.remaining == 0 ? 1 : 0;
            if (ra != rb) return ra.compareTo(rb);
            return a.endTs.compareTo(b.endTs);
          });
        return SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('الأحداث'), icon: Icon(Icons.emoji_events)),
                ButtonSegment(value: true, label: Text('المكافآت'), icon: Icon(Icons.card_giftcard)),
              ],
              selected: {rewards},
              onSelectionChanged: (s) => setState(() => rewards = s.first),
            ),
            const SizedBox(height: 12),
            if (!rewards) ...[
              if (evs.isEmpty) hubCard(const Text('لا توجد أحداث. أضف حدثًا بعدد مراحله وتاريخ انتهائه ليحسب لك الإيقاع اليومي المطلوب.', style: TextStyle(height: 1.5))),
              for (final e in evs) _eventCard(e),
              FilledButton.icon(onPressed: () => _eventDialog(), icon: const Icon(Icons.add), label: const Text('إضافة حدث')),
            ] else ...[
              if (app.rewards.isEmpty) hubCard(const Text('سجّل المكافآت المتاحة لك وعلّم ما استلمته.', style: TextStyle(height: 1.5))),
              for (final r in app.rewards) _rewardTile(r),
              FilledButton.icon(onPressed: _rewardDialog, icon: const Icon(Icons.add), label: const Text('إضافة مكافأة')),
            ],
          ]),
        );
      });
}

// ───────────────────────── التشكيلة ─────────────────────────
class PitchView extends StatelessWidget {
  final String formation;
  final List<Player?> xi;
  const PitchView({super.key, required this.formation, required this.xi});

  @override
  Widget build(BuildContext context) {
    final rows = kFormations[formation] ?? kFormations['4-3-3']!;
    var k = 0;
    final lines = <Widget>[];
    for (final row in rows) {
      final cells = <Widget>[];
      for (final pos in row) {
        final i = k++;
        cells.add(Expanded(child: _Slot(pos: pos, p: i < xi.length ? xi[i] : null)));
      }
      lines.add(Expanded(child: Row(children: cells)));
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AspectRatio(
        aspectRatio: 0.82,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1E8E4A), Color(0xFF14653A)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(children: lines),
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  final String pos;
  final Player? p;
  const _Slot({required this.pos, required this.p});

  @override
  Widget build(BuildContext context) {
    final pl = p;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pl == null ? Colors.black26 : kAccent,
              border: Border.all(color: Colors.white54),
            ),
            child: Text(pl == null ? pos : '${pl.ovr}',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: pl == null ? 11 : 15, color: pl == null ? Colors.white70 : Colors.black)),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: 64,
            child: Text(pl == null ? '' : (pl.name.isEmpty ? pl.pos : pl.name),
                textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          Text(pl == null ? '' : pos, style: const TextStyle(color: Colors.white60, fontSize: 9)),
        ]),
      ),
    );
  }
}

class SquadPage extends StatelessWidget {
  const SquadPage({super.key});

  Future<void> _edit(BuildContext context, {int? idx}) async {
    final cur = idx == null ? null : app.pool[idx];
    final name = TextEditingController(text: cur?.name ?? '');
    final ovr = TextEditingController(text: cur == null ? '' : '${cur.ovr}');
    String pos = cur?.pos ?? 'ST';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(cur == null ? 'لاعب جديد' : 'تعديل اللاعب'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
              DropdownButtonFormField<String>(
                value: pos,
                decoration: const InputDecoration(labelText: 'المركز'),
                items: [for (final p in kPositions) DropdownMenuItem(value: p, child: Text(p))],
                onChanged: (v) => setS(() => pos = v ?? pos),
              ),
              TextField(controller: ovr, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'OVR')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final o = int.tryParse(ovr.text.trim());
    if (o == null || o < 1 || o > 200) {
      if (context.mounted) toast(context, 'أدخل OVR صحيحًا');
      return;
    }
    final p = Player(name.text.trim(), pos, o);
    if (idx == null) {
      app.pool.add(p);
    } else {
      app.pool[idx] = p;
    }
    app.touch();
  }

  @override
  Widget build(BuildContext context) => Live((context) {
        final res = buildBest(app.pool, app.formation);
        return SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            const Text('منشئ التشكيلة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('أدخل لاعبيك وسيقترح التطبيق أفضل 11 حسب المراكز والتقييم.', style: TextStyle(fontSize: 12, color: Colors.white54)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final f in kFormations.keys)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: app.formation == f,
                      onSelected: (_) {
                        app.formation = f;
                        app.touch();
                      },
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
            if (app.pool.isEmpty)
              hubCard(const Text('لا يوجد لاعبون بعد. أضف لاعبيك (الاسم، المركز، OVR) لتظهر التشكيلة المقترحة.', style: TextStyle(height: 1.5)))
            else ...[
              PitchView(formation: app.formation, xi: res.xi),
              const SizedBox(height: 10),
              hubCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('متوسط التشكيلة المقترحة: ${res.avg == null ? "—" : res.avg!.toStringAsFixed(1)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: kAccent)),
                for (final n in res.notes)
                  Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $n', style: const TextStyle(fontSize: 12, color: Colors.white70))),
              ])),
            ],
            Row(children: [
              Expanded(child: Text('لاعبوك (${app.pool.length})', style: const TextStyle(fontWeight: FontWeight.bold))),
              FilledButton.tonalIcon(onPressed: () => _edit(context), icon: const Icon(Icons.add), label: const Text('لاعب')),
            ]),
            const SizedBox(height: 8),
            for (var i = 0; i < app.pool.length; i++)
              hubCard(
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: CircleAvatar(backgroundColor: kAccent, foregroundColor: Colors.black, child: Text('${app.pool[i].ovr}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  title: Text(app.pool[i].name.isEmpty ? '(بدون اسم)' : app.pool[i].name),
                  subtitle: Text(app.pool[i].pos),
                  onTap: () => _edit(context, idx: i),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () {
                      app.pool.removeAt(i);
                      app.touch();
                    },
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                margin: const EdgeInsets.only(bottom: 8),
              ),
          ]),
        );
      });
}
