import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/book_classifier.dart';
import 'core/design.dart';
import 'core/supabase_data.dart';

class FeatureHub extends StatelessWidget {
  const FeatureHub({super.key});
  @override
  Widget build(BuildContext context) {
    final cards =
        <({String title, String subtitle, IconData icon, Widget screen})>[
          (
            title: 'পড়ার পরিকল্পনা',
            subtitle: 'তারিখ ও আপনার লক্ষ্য',
            icon: Icons.event_note,
            screen: const PlannerScreen(),
          ),
          (
            title: 'শেখার মিডিয়া',
            subtitle: 'ভিডিও ও অডিও শুনুন',
            icon: Icons.play_circle_outline,
            screen: const MediaScreen(),
          ),
          (
            title: 'লাইব্রেরি মানচিত্র',
            subtitle: 'মানচিত্র ও আপনার অবস্থান',
            icon: Icons.map_outlined,
            screen: const LibraryMapScreen(),
          ),
          (
            title: 'বইয়ের বিষয় অনুমান',
            subtitle: 'অফলাইনে ছোট ML মডেল',
            icon: Icons.psychology_outlined,
            screen: const PredictionScreen(),
          ),
          (
            title: 'Reading Studio',
            subtitle: 'আপনার পাঠের চিত্র',
            icon: Icons.auto_awesome,
            screen: const ReadingStudioScreen(),
          ),
          (
            title: 'পড়ার রিপোর্ট',
            subtitle: 'সারসংক্ষেপ ও PDF',
            icon: Icons.picture_as_pdf_outlined,
            screen: const ReportScreen(),
          ),
          (
            title: 'GraphQL ক্যাটালগ',
            subtitle: 'বিকল্প API থেকে বই',
            icon: Icons.account_tree_outlined,
            screen: const GraphqlScreen(),
          ),
          (
            title: 'AI পাঠ সহকারী',
            subtitle: 'বই ও পড়াশোনার পরামর্শ',
            icon: Icons.chat_bubble_outline,
            screen: const AssistantScreen(),
          ),
        ];
    return Scaffold(
      appBar: AppBar(title: const Text('আপনার Reading Space')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ReadingHero(
            title: 'আরও শিখুন,\nনিজের মতো করে।',
            subtitle: 'পরিকল্পনা, মিডিয়া ও শেখার নতুন উপায়।',
          ),
          const SizedBox(height: 24),
          Text(
            'আপনার প্রয়োজন, এক জায়গায়',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          const Text(
            'পড়ার পরিকল্পনা থেকে শেখার নতুন উপায়',
            style: TextStyle(color: Color(0xff697e72), fontSize: 13),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final two =
                  constraints.maxWidth >= 330 &&
                  MediaQuery.textScalerOf(context).scale(1) <= 1.3;
              final width = two
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: width,
                      child: Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => card.screen),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(11),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffeaf2ea),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        card.icon,
                                        color: LibraryDesign.ink,
                                        size: 24,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(
                                      Icons.north_east,
                                      size: 16,
                                      color: Color(0xff849589),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  card.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  card.subtitle,
                                  style: const TextStyle(
                                    color: Color(0xff6a7c70),
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class RatingPanel extends StatefulWidget {
  const RatingPanel({super.key, required this.book});
  final Map<String, dynamic> book;
  @override
  State<RatingPanel> createState() => _RatingPanelState();
}

class _RatingPanelState extends State<RatingPanel> {
  int stars = 0;
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    LibraryData()
        .myRating(widget.book['id'])
        .then((v) {
          if (mounted) setState(() => stars = v);
        })
        .catchError((Object e) {
          if (mounted) setState(() => message = 'আপনার Rating পাওয়া যায়নি।');
        });
  }

  Future<void> save(int value) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await LibraryData().rate(widget.book['id'], value);
      if (mounted) setState(() => stars = value);
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Rating সংরক্ষণ হয়নি। আবার চেষ্টা করুন।');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = (widget.book['rating_count'] as num?)?.toInt() ?? 0;
    final sum = (widget.book['rating_sum'] as num?)?.toDouble() ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              count == 0
                  ? 'প্রথম Rating দিন'
                  : '${(sum / count).toStringAsFixed(1)} / 5 • $count জনের Rating',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i তারকা',
                    onPressed: busy ? null : () => save(i),
                    icon: Icon(
                      i <= stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: LibraryDesign.gold,
                      size: 30,
                    ),
                  ),
              ],
            ),
            if (busy) const LinearProgressIndicator(),
            if (message != null) Text(message!),
          ],
        ),
      ),
    );
  }
}

class BookSchedule extends StatefulWidget {
  const BookSchedule({super.key, required this.bookId});
  final String bookId;
  @override
  State<BookSchedule> createState() => _BookScheduleState();
}

class _BookScheduleState extends State<BookSchedule> {
  DateTime? date;
  bool completed = false, busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    LibraryData()
        .plan(widget.bookId)
        .then((p) {
          if (mounted && p != null) {
            setState(() {
              date = DateTime.parse(p['target_date']);
              completed = p['completed'] == true;
            });
          }
        })
        .catchError((Object e) {
          if (mounted) setState(() => error = 'পরিকল্পনা লোড হয়নি।');
        });
  }

  Future<void> save(DateTime next, bool done) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await LibraryData().savePlan(widget.bookId, next, done);
      if (mounted) {
        setState(() {
          date = next;
          completed = done;
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = 'পরিকল্পনা সংরক্ষণ হয়নি।');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.calendar_month_outlined),
          title: const Text('পড়ার পরিকল্পনা'),
          subtitle: Text(
            date == null
                ? 'কবে বইটি শেষ করবেন?'
                : date!.toIso8601String().split('T').first,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.edit_calendar),
            onPressed: busy
                ? null
                : () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: date ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100, 12, 31),
                    );
                    if (selected != null && mounted) {
                      await save(selected, completed);
                    }
                  },
          ),
        ),
        if (date != null)
          CheckboxListTile(
            value: completed,
            title: const Text('বইটি পড়া শেষ হয়েছে'),
            onChanged: busy ? null : (v) => save(date!, v ?? false),
          ),
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          Padding(padding: const EdgeInsets.all(12), child: Text(error!)),
      ],
    ),
  );
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late Future<List<Map<String, dynamic>>> rows = LibraryData().plans();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('পড়ার পরিকল্পনা'),
      actions: [
        IconButton(
          onPressed: () => setState(() => rows = LibraryData().plans()),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder(
      future: rows,
      builder: (context, s) {
        if (s.hasError) {
          return const Center(
            child: Text('পরিকল্পনা লোড হয়নি। আবার চেষ্টা করুন।'),
          );
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final data = s.data!;
        if (data.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text('একটি বই খুলে ক্যালেন্ডার থেকে পড়ার তারিখ ঠিক করুন।'),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final row in data)
              Card(
                child: ListTile(
                  leading: Icon(
                    row['completed'] == true ? Icons.check_circle : Icons.event,
                    color: LibraryDesign.ink,
                  ),
                  title: Text(row['library_books']?['title'] ?? 'বই'),
                  subtitle: Text(row['target_date']),
                  trailing: Checkbox(
                    value: row['completed'],
                    onChanged: (v) async {
                      try {
                        await LibraryData().savePlan(
                          row['book_id'],
                          DateTime.parse(row['target_date']),
                          v ?? false,
                        );
                        if (mounted) {
                          setState(() => rows = LibraryData().plans());
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'পরিকল্পনা সেভ হয়নি। আবার চেষ্টা করুন।',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});
  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  late final rows = LibraryData().media();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('শেখার মিডিয়া')),
    body: FutureBuilder(
      future: rows,
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('মিডিয়া লোড হয়নি।'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ReadingHero(
              title: 'শুনুন, দেখুন,\nআরও জানুন।',
              subtitle: 'লাইব্রেরির শেখার অডিও ও ভিডিও।',
            ),
            const SizedBox(height: 20),
            for (final row in s.data!)
              Card(
                child: ListTile(
                  leading: Icon(
                    row['kind'] == 'audio'
                        ? Icons.headphones
                        : Icons.ondemand_video,
                    color: LibraryDesign.ink,
                  ),
                  title: Text(row['title']),
                  subtitle: Text(row['credit']),
                  trailing: const Icon(Icons.play_circle_fill),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MediaPlayerScreen(row: row),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({super.key, required this.row});
  final Map<String, dynamic> row;
  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  late final VideoPlayerController player;
  late final Future<void> ready;
  @override
  void initState() {
    super.initState();
    player = VideoPlayerController.networkUrl(
      Uri.parse(widget.row['source_url']),
    );
    ready = player.initialize();
    player.addListener(changed);
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    player.removeListener(changed);
    unawaited(player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.row['title'])),
    body: FutureBuilder(
      future: ready,
      builder: (context, s) {
        if (s.hasError || player.value.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'মিডিয়া চালানো যায়নি। ইন্টারনেট সংযোগ দেখে আবার খুলুন।',
              ),
            ),
          );
        }
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.row['kind'] == 'video')
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: player.value.aspectRatio > 0
                      ? player.value.aspectRatio
                      : 16 / 9,
                  child: VideoPlayer(player),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.all(50),
                child: Icon(
                  Icons.headphones_rounded,
                  size: 100,
                  color: LibraryDesign.gold,
                ),
              ),
            const SizedBox(height: 24),
            Text(
              widget.row['title'],
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            VideoProgressIndicator(
              player,
              allowScrubbing: true,
              colors: const VideoProgressColors(playedColor: LibraryDesign.ink),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.replay_10),
                  onPressed: () => player.seekTo(
                    Duration(
                      seconds: (player.value.position.inSeconds - 10).clamp(
                        0,
                        player.value.duration.inSeconds,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  iconSize: 60,
                  icon: Icon(
                    player.value.isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                  ),
                  onPressed: () =>
                      player.value.isPlaying ? player.pause() : player.play(),
                ),
                IconButton(
                  icon: const Icon(Icons.forward_10),
                  onPressed: () => player.seekTo(
                    Duration(
                      seconds: (player.value.position.inSeconds + 10).clamp(
                        0,
                        player.value.duration.inSeconds,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '${player.value.position.toString().split('.').first} / ${player.value.duration.toString().split('.').first}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(widget.row['credit']),
          ],
        );
      },
    ),
  );
}

class LibraryMapScreen extends StatefulWidget {
  const LibraryMapScreen({super.key});
  @override
  State<LibraryMapScreen> createState() => _LibraryMapScreenState();
}

class _LibraryMapScreenState extends State<LibraryMapScreen> {
  late final WebViewController map;
  StreamSubscription<Position>? subscription;
  String status = 'স্থির মানচিত্র: চট্টগ্রাম বিশ্ববিদ্যালয়';
  bool busy = false;
  @override
  void initState() {
    super.initState();
    map = WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted);
    showMap(22.4707, 91.7906);
  }

  void showMap(double lat, double lon) {
    map.loadHtmlString(
      '<html><head><meta name="viewport" content="width=device-width,initial-scale=1"></head><body style="margin:0"><iframe width="100%" height="100%" style="border:0" src="https://maps.google.com/maps?q=$lat,$lon&amp;z=15&amp;output=embed"></iframe></body></html>',
    );
  }

  Future<void> locate() async {
    setState(() => busy = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('ফোনের Location চালু করুন।');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Location-এর অনুমতি দেওয়া হয়নি।');
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      updatePosition(p);
      await subscription?.cancel();
      subscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 25,
            ),
          ).listen(
            updatePosition,
            onError: (Object e) {
              if (mounted) {
                setState(() => status = 'Live অবস্থান পাওয়া যাচ্ছে না।');
              }
            },
          );
    } catch (_) {
      if (mounted) {
        setState(
          () => status =
              'Location পাওয়া যায়নি। ফোনের Location ও অনুমতি পরীক্ষা করুন।',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void updatePosition(Position p) {
    if (!mounted) return;
    setState(
      () => status =
          'Live: ${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)} • ±${p.accuracy.round()} m',
    );
    showMap(p.latitude, p.longitude);
  }

  @override
  void dispose() {
    unawaited(subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('লাইব্রেরি মানচিত্র')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(status),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: busy ? null : locate,
                icon: const Icon(Icons.my_location),
                label: const Text('আমার Live অবস্থান দেখুন'),
              ),
              const Text(
                'আপনার অবস্থান সংরক্ষণ করা হয় না।',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
        Expanded(child: WebViewWidget(controller: map)),
      ],
    ),
  );
}

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key, this.classifier});
  final Future<BookClassifier>? classifier;
  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  final input = TextEditingController();
  late final model = widget.classifier ?? BookClassifier.load();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('বইয়ের বিষয় অনুমান')),
    body: FutureBuilder(
      future: model,
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('মডেল পাওয়া যায়নি।'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final prediction = s.data!.predict(input.text);
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ReadingHero(
              title: 'বইটির বিষয়\nকী হতে পারে?',
              subtitle: 'ফোনেই চলে ছোট Naive Bayes ML মডেল।',
            ),
            const SizedBox(height: 20),
            TextField(
              controller: input,
              maxLength: 500,
              minLines: 3,
              maxLines: 6,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'বইয়ের নাম বা কয়েকটি বিষয় লিখুন',
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final sample in [
                  'biology chemistry science',
                  'প্রযুক্তি কম্পিউটার প্রোগ্রামিং',
                  'novel poem story',
                ])
                  ActionChip(
                    label: Text(sample),
                    onPressed: () => setState(() => input.text = sample),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              prediction.knownWords == 0
                  ? 'চেনা বিষয় লিখলে অনুমান দেখাবে।'
                  : 'মডেলের অনুমান: ${prediction.category}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final p in prediction.probability.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.key),
                        Text(
                          prediction.knownWords == 0
                              ? '—'
                              : '${(p.value * 100).toStringAsFixed(1)}%',
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: prediction.knownWords == 0 ? 0 : p.value,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'ছোট শিক্ষামূলক মডেল: ৪০টি নিজস্ব উদাহরণে Training, ১০টি পৃথক উদাহরণে পরীক্ষা। নতুন সব বইয়ে সঠিক হওয়ার নিশ্চয়তা নেই। ইন্টারনেট বা API লাগে না।',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        );
      },
    ),
  );
}

class ReadingStudioScreen extends StatefulWidget {
  const ReadingStudioScreen({super.key});
  @override
  State<ReadingStudioScreen> createState() => _ReadingStudioScreenState();
}

class _ReadingStudioScreenState extends State<ReadingStudioScreen> {
  late final WebViewController studio;
  String? error;
  static const url =
      'https://wifoldjrgtltiibdsasr.supabase.co/functions/v1/reading-studio';
  @override
  void initState() {
    super.initState();
    studio = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (r) => (r.url == url || r.url == 'about:blank')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (_) async {
            final current = await studio.currentUrl();
            if (current != url && current != 'about:blank') return;
            final token = await FirebaseAuth.instance.currentUser?.getIdToken();
            if (token == null) return;
            await studio.runJavaScript(
              'window.setLibrarySession(${jsonEncode(token)});',
            );
          },
          onWebResourceError: (e) {
            if (e.isForMainFrame == true && mounted) {
              setState(() => error = 'Studio লোড হয়নি। আবার খুলুন।');
            }
          },
        ),
      );
    rootBundle
        .loadString('assets/studio/index.html')
        .then((html) => studio.loadHtmlString(html, baseUrl: url));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reading Studio')),
    body: error == null
        ? WebViewWidget(controller: studio)
        : Center(child: Text(error!)),
  );
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late final result = LibraryData().summary();
  bool busy = false;
  String? error;
  Future<void> export(Map<String, dynamic> r) async {
    setState(() => busy = true);
    try {
      final document = pw.Document();
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Modern Digital Library',
                style: pw.TextStyle(
                  fontSize: 26,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Text('Reading activity report'),
              pw.Text(
                'Generated: ${DateTime.now().toIso8601String().split('.').first}',
              ),
              pw.SizedBox(height: 24),
              for (final key in [
                'books',
                'my_uploads',
                'comments',
                'ratings',
                'planned',
                'completed',
              ])
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 9),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(key.replaceAll('_', ' ').toUpperCase()),
                      pw.Text('${r[key]}'),
                    ],
                  ),
                ),
              pw.SizedBox(height: 24),
              pw.Text(
                'This PDF report is generated from the authenticated library database. It is not a SAP Crystal Report.',
              ),
            ],
          ),
        ),
      );
      await Printing.sharePdf(
        bytes: await document.save(),
        filename: 'modern-library-reading-report.pdf',
      );
    } catch (_) {
      if (mounted) setState(() => error = 'Report তৈরি বা Share করা যায়নি।');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('পড়ার রিপোর্ট')),
    body: FutureBuilder(
      future: result,
      builder: (context, s) {
        if (s.hasError) {
          return const Center(child: Text('রিপোর্ট পাওয়া যায়নি।'));
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final r = s.data!;
        final labels = {
          'books': 'লাইব্রেরির বই',
          'my_uploads': 'আপনার Upload',
          'comments': 'আপনার Comment',
          'ratings': 'আপনার Rating',
          'planned': 'পড়ার পরিকল্পনা',
          'completed': 'পড়া শেষ',
        };
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ReadingHero(
              title: 'আপনার পাঠের\nঅগ্রগতি এক নজরে।',
              subtitle: 'লাইব্রেরি থেকে বর্তমান তথ্য।',
            ),
            const SizedBox(height: 20),
            for (final e in labels.entries)
              Card(
                child: ListTile(
                  title: Text(e.value),
                  trailing: Text(
                    '${r[e.key]}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: LibraryDesign.ink,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: busy ? null : () => export(r),
              icon: const Icon(Icons.ios_share),
              label: const Text('PDF Report Share করুন'),
            ),
            if (error != null) Text(error!),
          ],
        );
      },
    ),
  );
}

class GraphqlScreen extends StatefulWidget {
  const GraphqlScreen({super.key});
  @override
  State<GraphqlScreen> createState() => _GraphqlScreenState();
}

class _GraphqlScreenState extends State<GraphqlScreen> {
  late final result = Supabase.instance.client.functions.invoke(
    'library-graphql',
    body: {
      'query':
          '{ books { total items { id title author category } } readingSummary { books completed } }',
    },
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('GraphQL ক্যাটালগ')),
    body: FutureBuilder(
      future: result,
      builder: (context, s) {
        if (s.hasError) {
          return const Center(child: Text('GraphQL সংযোগ পাওয়া যায়নি।'));
        }
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final response = s.data!.data as Map;
        final payload = response['data'];
        if (payload == null || response['errors'] != null) {
          return const Center(child: Text('Query সম্পন্ন হয়নি।'));
        }
        final books = payload['books'];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ReadingHero(
              title: 'এক Query-তে\nআপনার লাইব্রেরি।',
              subtitle: 'GraphQL API থেকে বই ও পড়ার তথ্য।',
            ),
            const SizedBox(height: 20),
            Text(
              'মোট ${books['total']}টি বই',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final b in books['items'])
              Card(
                child: ListTile(
                  leading: BookCover(
                    title: b['title'],
                    category: b['category'],
                    height: 60,
                  ),
                  title: Text(b['title']),
                  subtitle: Text(b['author']),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final input = TextEditingController();
  final messages = <({String question, String answer})>[];
  bool busy = false;
  String? error;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> ask() async {
    final question = input.text.trim();
    if (question.isEmpty || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'reading-assistant',
        body: {'question': question},
      );
      final answer = response.data['answer'];
      if (answer is! String || answer.isEmpty) throw StateError('No answer');
      if (mounted) {
        setState(() {
          messages.add((question: question, answer: answer));
          input.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e.toString().contains('ai_setup_required')
              ? 'AI সংযোগের সেটআপ এখনো শেষ হয়নি।'
              : e.toString().contains('quota') || e.toString().contains('limit')
              ? 'AI ব্যবহারের সীমা শেষ। কিছুক্ষণ পর চেষ্টা করুন।'
              : 'AI থেকে উত্তর পাওয়া যায়নি। আবার চেষ্টা করুন।',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AI পাঠ সহকারী')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const ReadingHero(
          title: 'পরের বইটি\nকোনটি পড়বেন?',
          subtitle: 'বই ও পড়াশোনা নিয়ে Gemini-কে প্রশ্ন করুন।',
        ),
        const SizedBox(height: 20),
        for (final m in messages) ...[
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xffe1ece4),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(m.question),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: SelectableText(m.answer),
            ),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: input,
          minLines: 2,
          maxLines: 5,
          maxLength: 800,
          decoration: const InputDecoration(labelText: 'আপনার প্রশ্ন'),
        ),
        FilledButton.icon(
          onPressed: busy ? null : ask,
          icon: const Icon(Icons.send_rounded),
          label: Text(busy ? 'উত্তর আসছে…' : 'প্রশ্ন পাঠান'),
        ),
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          Padding(padding: const EdgeInsets.all(12), child: Text(error!)),
        const SizedBox(height: 12),
        const Text(
          'AI ভুল করতে পারে। গুরুত্বপূর্ণ তথ্য বই থেকে যাচাই করুন।',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    ),
  );
}
