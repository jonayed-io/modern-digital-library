import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'core/supabase_data.dart';
import 'core/catalog_card.dart';
import 'showcase_screen.dart';

const categories = [
  'General',
  'Literature',
  'Science',
  'Technology',
  'History',
  'Islamic',
  'Grammar',
  'Health',
  'Education',
];

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final data = LibraryData();
  final search = TextEditingController();
  String? category;
  int page = 0;
  late Future<Map<String, dynamic>> result;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    result = data.books(page, category, search.text);
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('বইয়ের লাইব্রেরি'),
      actions: [
        IconButton(
          tooltip: 'Reading Space',
          icon: const Icon(Icons.dashboard_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FeatureHub()),
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: () => setState(reload),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      icon: const Icon(Icons.add_rounded),
      label: const Text('বই যোগ করুন'),
      onPressed: () async {
        final saved = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const UploadBookScreen()),
        );
        if (saved == true && mounted) {
          setState(() {
            page = 0;
            reload();
          });
        }
      },
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'আজ কী পড়তে চান?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: search,
                decoration: InputDecoration(
                  labelText: 'বই বা লেখক খুঁজুন',
                  prefixIcon: const Icon(Icons.search),

                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => setState(() {
                      page = 0;
                      reload();
                    }),
                  ),
                ),
                onSubmitted: (_) => setState(() {
                  page = 0;
                  reload();
                }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: 'All',
                decoration: const InputDecoration(labelText: 'বিষয়'),
                items: ['All', ...categories]
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c == 'All' ? 'সব বিষয়' : c),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  category = v == 'All' ? null : v;
                  page = 0;
                  reload();
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, dynamic>>(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'বই লোড হয়নি। সংযোগ যাচাই করে আবার চেষ্টা করুন।',
                      ),
                      TextButton(
                        onPressed: () => setState(reload),
                        child: const Text('আবার চেষ্টা'),
                      ),
                    ],
                  ),
                );
              }
              final items = (snapshot.data!['items'] as List)
                  .cast<Map<String, dynamic>>();
              final total = snapshot.data!['total'] as int;
              return Column(
                children: [
                  Expanded(
                    child: items.isEmpty
                        ? const Center(
                            child: Text(
                              'এখনো কোনো বই নেই। প্রথম বইটি যোগ করুন।',
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                            itemCount: items.length,
                            itemBuilder: (context, i) {
                              final b = items[i];
                              return CatalogCard(
                                book: b,
                                loadCover: (path) =>
                                    data.signedUrl('library-images', path),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BookScreen(book: b),
                                    ),
                                  );
                                  if (mounted) setState(reload);
                                },
                              );
                            },
                          ),
                  ),
                  SafeArea(
                    top: false,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'আগের পৃষ্ঠা',
                          onPressed: page > 0
                              ? () => setState(() {
                                  page--;
                                  reload();
                                })
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          'পৃষ্ঠা ${page + 1} / ${((total + 5) ~/ 6).clamp(1, 100000)} • মোট $total',
                        ),
                        IconButton(
                          tooltip: 'পরের পৃষ্ঠা',
                          onPressed: (page + 1) * 6 < total
                              ? () => setState(() {
                                  page++;
                                  reload();
                                })
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class BookScreen extends StatefulWidget {
  const BookScreen({super.key, required this.book});
  final Map<String, dynamic> book;
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final data = LibraryData();
  final body = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> bookUpdates;
  late final Stream<List<Map<String, dynamic>>> comments;
  late final Future<String?> cover;
  String? parent;
  String? error;
  bool busy = false;
  int reaction = 0;
  @override
  void initState() {
    super.initState();
    bookUpdates = data.bookStream(widget.book['id']);
    comments = data.comments(widget.book['id']);
    final path = widget.book['cover_path'] as String?;
    cover = path == null
        ? Future.value(null)
        : data.signedUrl('library-images', path);
    data
        .reaction(widget.book['id'])
        .then((v) {
          if (mounted) setState(() => reaction = v);
        })
        .catchError((Object e) {
          if (mounted) setState(() => error = 'Reaction লোড হয়নি।');
        });
  }

  @override
  void dispose() {
    body.dispose();
    super.dispose();
  }

  Future<void> perform(Future<void> Function() task) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await task();
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'কাজটি হয়নি। সংযোগ ও তথ্য যাচাই করে আবার চেষ্টা করুন।',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.book['title'])),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FutureBuilder<String?>(
          future: cover,
          builder: (_, s) => s.data == null
              ? const Icon(Icons.auto_stories, size: 90)
              : Image.network(
                  s.data!,
                  height: 210,
                  fit: BoxFit.contain,
                  errorBuilder: (_, e, st) =>
                      const Icon(Icons.broken_image, size: 90),
                ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.book['title'],
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text('${widget.book['author']} • ${widget.book['category']}'),
        const SizedBox(height: 12),
        Text(widget.book['description']),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.open_in_new),
          label: const Text('বই খুলুন / ডাউনলোড'),
          onPressed: busy || widget.book['file_path'] == null
              ? null
              : () => perform(() async {
                  final url = await data.signedUrl(
                    'library-files',
                    widget.book['file_path'],
                  );
                  if (!await launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  )) {
                    throw StateError('Cannot open file');
                  }
                }),
        ),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: bookUpdates,
          builder: (_, s) {
            final b = s.data?.firstOrNull ?? widget.book;
            return Column(
              children: [
                if (s.hasError)
                  const Text(
                    'Live count সংযোগ বিচ্ছিন্ন। ফিরে এসে আবার খুলুন।',
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final v in [1, -1])
                      TextButton.icon(
                        onPressed: busy
                            ? null
                            : () => perform(() async {
                                final next = reaction == v ? 0 : v;
                                await data.react(widget.book['id'], next);
                                if (mounted) setState(() => reaction = next);
                              }),
                        icon: Icon(
                          v == 1 ? Icons.thumb_up : Icons.thumb_down,
                          color: reaction == v
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                        ),
                        label: Text('${b[v == 1 ? 'likes' : 'dislikes']}'),
                      ),
                  ],
                ),
                RatingPanel(book: b),
              ],
            );
          },
        ),
        BookSchedule(bookId: widget.book['id']),
        const Divider(),
        Text('আলোচনা', style: Theme.of(context).textTheme.titleLarge),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: comments,
          builder: (_, s) {
            if (s.hasError) {
              return const Text('Comment-এর Live সংযোগ পাওয়া যায়নি।');
            }
            if (!s.hasData) return const LinearProgressIndicator();
            if (s.data!.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('প্রথম মন্তব্যটি করুন।'),
              );
            }
            final rows = s.data!;
            Widget tile(Map<String, dynamic> row, bool reply) => Padding(
              padding: EdgeInsets.only(left: reply ? 24 : 0),
              child: Card(
                child: ListTile(
                  title: Text(row['body']),
                  subtitle: Text(
                    '${row['created_at']}'
                        .replaceFirst('T', ' ')
                        .split('.')
                        .first,
                  ),
                  trailing: reply
                      ? null
                      : IconButton(
                          tooltip: 'Reply',
                          icon: const Icon(Icons.reply),
                          onPressed: () => setState(() => parent = row['id']),
                        ),
                ),
              ),
            );
            return Column(
              children: [
                for (final row in rows.where(
                  (r) => r['parent_id'] == null,
                )) ...[
                  tile(row, false),
                  for (final reply in rows.where(
                    (r) => r['parent_id'] == row['id'],
                  ))
                    tile(reply, true),
                ],
              ],
            );
          },
        ),
        if (parent != null)
          Row(
            children: [
              const Text('উত্তর লিখছেন'),
              TextButton(
                onPressed: () => setState(() => parent = null),
                child: const Text('বাতিল'),
              ),
            ],
          ),
        TextField(
          controller: body,
          maxLength: 2000,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'আপনার মন্তব্য',
            border: OutlineInputBorder(),
          ),
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => perform(() async {
                  if (body.text.trim().isEmpty) {
                    throw ArgumentError('Empty comment');
                  }
                  await data.comment(widget.book['id'], body.text, parent);
                  if (mounted) {
                    setState(() {
                      body.clear();
                      parent = null;
                    });
                  }
                }),
          child: const Text('মন্তব্য পাঠান'),
        ),
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    ),
  );
}

class UploadBookScreen extends StatefulWidget {
  const UploadBookScreen({super.key});
  @override
  State<UploadBookScreen> createState() => _UploadBookScreenState();
}

class _UploadBookScreenState extends State<UploadBookScreen> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final author = TextEditingController();
  final description = TextEditingController();
  String category = categories.first;
  String documentType = 'pdf';
  PlatformFile? file;
  PlatformFile? image;
  String? error;
  bool busy = false;
  @override
  void dispose() {
    title.dispose();
    author.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> pick(bool isImage) async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: isImage
            ? ['jpg', 'jpeg', 'png', 'webp']
            : [documentType],
      );
      if (picked == null || !mounted) return;
      final f = picked.files.single;
      if (f.size > (isImage ? 5 : 10) * 1024 * 1024) {
        throw ArgumentError('File too large');
      }
      setState(() {
        if (isImage) {
          image = f;
        } else {
          file = f;
        }
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'ফাইল বেছে নেওয়া যায়নি। বই সর্বোচ্চ 10 MB, ছবি 5 MB।',
        );
      }
    }
  }

  Future<String> upload(PlatformFile f, bool isImage) async {
    final ext = f.extension!.toLowerCase();
    final mime = {
      'pdf': 'application/pdf',
      'epub': 'application/epub+zip',
      'png': 'image/png',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'webp': 'image/webp',
    }[ext]!;
    final bytes = f.bytes ?? await File(f.path!).readAsBytes();
    final path =
        '${FirebaseAuth.instance.currentUser!.uid}/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await Supabase.instance.client.storage
        .from(isImage ? 'library-images' : 'library-files')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mime, upsert: false),
        );
    return path;
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || busy) return;
    if (file == null) {
      setState(() => error = 'PDF বা EPUB বেছে নিন।');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final data = LibraryData();
      await data.initializeAccount();
      final profile = await data.profile();
      if (profile == null || (profile['username'] as String? ?? '').isEmpty) {
        if (mounted) {
          setState(
            () => error =
                'আগে অ্যাকাউন্টের পর্দায় গিয়ে একটি Username সংরক্ষণ করুন। তারপর বই যোগ করুন। আপনার ফাইল এখন upload করা হয়নি।',
          );
        }
        return;
      }
      final filePath = await upload(file!, false);
      final imagePath = image == null ? null : await upload(image!, true);
      await Supabase.instance.client.rpc(
        'library_publish_book',
        params: {
          'p_title': title.text.trim(),
          'p_author': author.text.trim(),
          'p_category': category,
          'p_description': description.text.trim(),
          'p_file_path': filePath,
          'p_cover_path': imagePath,
        },
      );
      if (mounted) Navigator.pop(context, true);
    } on PostgrestException catch (e) {
      if (mounted) {
        setState(
          () => error = e.message.contains('username')
              ? 'আগে অ্যাকাউন্টের পর্দায় গিয়ে Username সংরক্ষণ করুন।'
              : e.message.contains('limit')
              ? 'অল্প সময়ে বেশি চেষ্টা হয়েছে। এক মিনিট পরে আবার চেষ্টা করুন।'
              : 'বই প্রকাশ হয়নি (${e.code})। ইন্টারনেট সংযোগ যাচাই করে আবার চেষ্টা করুন।',
        );
      }
    } on StorageException catch (e) {
      if (mounted) {
        setState(
          () => error =
              'ফাইল upload হয়নি (${e.statusCode ?? 'storage'})। বই সর্বোচ্চ 10 MB, ছবি 5 MB। সংযোগ ও ফাইলের ধরন যাচাই করুন।',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'সংযোগ বা ফাইল পড়তে সমস্যা হয়েছে। আবার চেষ্টা করুন।',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('বই যোগ করুন')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('নিজের লেখা বা শেয়ার করার অনুমতি আছে এমন বই যোগ করুন।'),
          const SizedBox(height: 16),
          for (final entry in [
            (title, 'বইয়ের নাম', 200),
            (author, 'লেখক', 120),
          ]) ...[
            TextFormField(
              controller: entry.$1,
              maxLength: entry.$3,
              decoration: InputDecoration(
                labelText: entry.$2,
                border: const OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'এই তথ্যটি লিখুন' : null,
            ),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(
              labelText: 'বিষয়',
              border: OutlineInputBorder(),
            ),
            items: categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: busy ? null : (v) => setState(() => category = v!),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: documentType,
            decoration: const InputDecoration(labelText: 'বইয়ের ফাইলের ধরন'),
            items: const [
              DropdownMenuItem(value: 'pdf', child: Text('PDF')),
              DropdownMenuItem(value: 'epub', child: Text('EPUB')),
            ],
            onChanged: busy
                ? null
                : (v) => setState(() {
                    documentType = v!;
                    file = null;
                  }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: description,
            maxLength: 5000,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'বই সম্পর্কে',
              border: OutlineInputBorder(),
            ),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : () => pick(false),
            icon: const Icon(Icons.attach_file),
            label: Text(file?.name ?? 'PDF / EPUB বেছে নিন (10 MB)'),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : () => pick(true),
            icon: const Icon(Icons.image),
            label: Text(image?.name ?? 'প্রচ্ছদ বেছে নিন (ঐচ্ছিক, 5 MB)'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : save,
            child: const Text('Upload ও প্রকাশ করুন'),
          ),
          if (busy) const LinearProgressIndicator(),
          if (error != null) Text(error!),
        ],
      ),
    ),
  );
}
