import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../backend.dart';

class RedesignedSubjectDetailPage extends StatefulWidget {
  final Map<String, dynamic> subject;
  const RedesignedSubjectDetailPage({super.key, required this.subject});
  @override
  State<RedesignedSubjectDetailPage> createState() => _SubjectDetailPageState();
}

class _SubjectDetailPageState extends State<RedesignedSubjectDetailPage> {
  late Future<_SubjectContent> _future;
  @override
  void initState() { super.initState(); _future = _load(); }

  Future<_SubjectContent> _load() async {
    final id = widget.subject['id'];
    final result = await Future.wait([
      supabase.from('lectures').select('id,title,topic,description,notes,lecture_number').eq('subject_id', id).eq('is_active', true).isFilter('deleted_at', null).order('display_order'),
      supabase.from('youtube_resources').select('id,title,youtube_url,lecture_id,description,channel').eq('subject_id', id).eq('is_active', true).isFilter('deleted_at', null).order('display_order'),
      supabase.from('drive_folders').select('id,folder_name,folder_url,description,lecture_id').eq('subject_id', id).eq('is_active', true).isFilter('deleted_at', null).order('display_order'),
    ]);
    return _SubjectContent(
      lectures: List<Map<String, dynamic>>.from(result[0]),
      videos: List<Map<String, dynamic>>.from(result[1]),
      materials: List<Map<String, dynamic>>.from(result[2]),
    );
  }

  Future<void> _openExternal(String raw) async {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _message('الرابط غير صالح.'); return;
    }
    try {
      // Avoid canLaunchUrl: Android package visibility can report false even
      // when YouTube or the browser is able to open the supplied HTTPS URL.
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _message('تعذر فتح الرابط. حاول مرة أخرى.');
    } catch (_) { _message('تعذر فتح الرابط. تحقق من اتصال الإنترنت.'); }
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.subject['name_en'] ?? 'Subject').toString();
    return Scaffold(
      appBar: AppBar(title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FutureBuilder<_SubjectContent>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _EmptyState(
            icon: Icons.cloud_off_rounded, title: 'Unable to load subject content',
            subtitle: 'Check your connection and try again.',
            action: TextButton.icon(onPressed: () => setState(() => _future = _load()), icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
          );
          final data = snapshot.data ?? _SubjectContent.empty();
          final ids = data.lectures.map((x) => x['id'].toString()).toSet();
          final generalVideos = data.videos.where((x) => x['lecture_id'] == null || !ids.contains(x['lecture_id'].toString())).toList();
          final generalFiles = data.materials.where((x) => x['lecture_id'] == null || !ids.contains(x['lecture_id'].toString())).toList();
          return RefreshIndicator(
            onRefresh: () async { setState(() => _future = _load()); await _future; },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
              children: [
                _SubjectHero(name: name, lectureCount: data.lectures.length, videoCount: data.videos.length, fileCount: data.materials.length),
                const SizedBox(height: 24),
                _SectionHeading(title: 'Lectures', subtitle: 'اختر المحاضرة لفتح شرحها والفيديو والملفات في صفحة واحدة', count: data.lectures.length),
                const SizedBox(height: 12),
                if (data.lectures.isEmpty)
                  const _EmptyState(icon: Icons.menu_book_rounded, title: 'No lectures yet', subtitle: 'New lectures will appear here when they are added.')
                else
                  ...List.generate(data.lectures.length, (index) {
                    final lecture = data.lectures[index];
                    final id = lecture['id'].toString();
                    final videos = data.videos.where((x) => x['lecture_id']?.toString() == id).length;
                    final files = data.materials.where((x) => x['lecture_id']?.toString() == id).length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LectureTile(
                        lecture: lecture, index: index + 1, videoCount: videos, fileCount: files,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => _LectureDetailsPage(subjectName: name, lecture: lecture, onOpen: _openExternal),
                        )),
                      ),
                    );
                  }),
                if (generalVideos.isNotEmpty || generalFiles.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const _SectionHeading(title: 'Subject resources', subtitle: 'مراجع إضافية غير مرتبطة بمحاضرة محددة'),
                  const SizedBox(height: 10),
                  ...generalVideos.map((x) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ResourceTile(icon: Icons.play_circle_fill_rounded, title: (x['title'] ?? 'YouTube video').toString(), subtitle: (x['description'] ?? x['channel'] ?? '').toString(), accent: Colors.red, onTap: () => _openExternal((x['youtube_url'] ?? '').toString())),
                  )),
                  ...generalFiles.map((x) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ResourceTile(icon: Icons.folder_open_rounded, title: (x['folder_name'] ?? 'Course material').toString(), subtitle: (x['description'] ?? '').toString(), accent: Theme.of(context).colorScheme.primary, onTap: () => _openExternal((x['folder_url'] ?? '').toString())),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SubjectContent {
  final List<Map<String, dynamic>> lectures, videos, materials;
  const _SubjectContent({required this.lectures, required this.videos, required this.materials});
  factory _SubjectContent.empty() => const _SubjectContent(lectures: [], videos: [], materials: []);
}

class _SubjectHero extends StatelessWidget {
  final String name;
  final int lectureCount, videoCount, fileCount;
  const _SubjectHero({required this.name, required this.lectureCount, required this.videoCount, required this.fileCount});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171B49), Color(0xFF5146C8), Color(0xFF7768F6)]),
      borderRadius: BorderRadius.circular(26),
      boxShadow: [BoxShadow(color: const Color(0xFF5146C8).withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 10))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [Icon(Icons.auto_stories_rounded, color: Colors.white, size: 17), SizedBox(width: 7), Text('YOUR COURSE SPACE', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4))]),
      const SizedBox(height: 14),
      Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7),
      const Text('كل ما تحتاجه للمذاكرة، مرتب حسب المحاضرة.', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.5)),
      const SizedBox(height: 18),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _HeroCount(icon: Icons.menu_book_rounded, value: lectureCount, label: 'Lectures'),
        _HeroCount(icon: Icons.play_circle_rounded, value: videoCount, label: 'Videos'),
        _HeroCount(icon: Icons.folder_rounded, value: fileCount, label: 'Files'),
      ]),
    ]),
  );
}

class _HeroCount extends StatelessWidget {
  final IconData icon; final int value; final String label;
  const _HeroCount({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withValues(alpha: .12))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white, size: 14), const SizedBox(width: 6),
      Text('$value $label', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
    ]),
  );
}

class _SectionHeading extends StatelessWidget {
  final String title, subtitle; final int? count;
  const _SectionHeading({required this.title, required this.subtitle, this.count});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant)),
      ])),
      if (count != null) Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(9)),
        child: Text('$count', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w900, fontSize: 11)),
      ),
    ]);
  }
}

class _LectureTile extends StatelessWidget {
  final Map<String, dynamic> lecture; final int index, videoCount, fileCount; final VoidCallback onTap;
  const _LectureTile({required this.lecture, required this.index, required this.videoCount, required this.fileCount, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final topic = (lecture['topic'] ?? '').toString().trim();
    final number = lecture['lecture_number'] ?? index;
    return Material(
      color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: colors.outlineVariant.withValues(alpha: .55))),
          child: Row(children: [
            Container(
              width: 48, height: 48, alignment: Alignment.center,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [colors.primary.withValues(alpha: .16), colors.tertiary.withValues(alpha: .10)]), borderRadius: BorderRadius.circular(15)),
              child: Text('$number', style: TextStyle(color: colors.primary, fontSize: 16, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text((lecture['title'] ?? 'Lecture').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
              if (topic.isNotEmpty) ...[const SizedBox(height: 4), Text(topic, style: TextStyle(color: colors.primary, fontSize: 10, fontWeight: FontWeight.w700))],
              const SizedBox(height: 7),
              Wrap(spacing: 10, children: [
                _MiniMeta(icon: Icons.play_circle_outline_rounded, label: '$videoCount videos'),
                _MiniMeta(icon: Icons.attach_file_rounded, label: '$fileCount files'),
              ]),
            ])),
            const SizedBox(width: 6), Icon(Icons.arrow_forward_ios_rounded, size: 15, color: colors.primary),
          ]),
        ),
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  final IconData icon; final String label;
  const _MiniMeta({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
    const SizedBox(width: 4),
    Text(label, style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
  ]);
}

class _LectureDetailsPage extends StatefulWidget {
  final String subjectName; final Map<String, dynamic> lecture; final Future<void> Function(String) onOpen;
  const _LectureDetailsPage({required this.subjectName, required this.lecture, required this.onOpen});
  @override
  State<_LectureDetailsPage> createState() => _LectureDetailsPageState();
}

class _LectureDetailsPageState extends State<_LectureDetailsPage> {
  late Future<_LectureResources> _future;
  @override
  void initState() { super.initState(); _future = _load(); }
  Future<_LectureResources> _load() async {
    final id = widget.lecture['id'];
    final result = await Future.wait([
      supabase.from('youtube_resources').select('id,title,youtube_url,description,channel').eq('lecture_id', id).eq('is_active', true).isFilter('deleted_at', null).order('display_order'),
      supabase.from('drive_folders').select('id,folder_name,folder_url,description').eq('lecture_id', id).eq('is_active', true).isFilter('deleted_at', null).order('display_order'),
    ]);
    return _LectureResources(videos: List<Map<String, dynamic>>.from(result[0]), materials: List<Map<String, dynamic>>.from(result[1]));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lecture = widget.lecture;
    final title = (lecture['title'] ?? 'Lecture').toString();
    final description = (lecture['description'] ?? '').toString().trim();
    final notes = (lecture['notes'] ?? '').toString().trim();
    final topic = (lecture['topic'] ?? '').toString().trim();
    return Scaffold(
      appBar: AppBar(title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: FutureBuilder<_LectureResources>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _EmptyState(icon: Icons.cloud_off_rounded, title: 'Unable to load lecture resources', subtitle: 'Check your connection and try again.', action: TextButton(onPressed: () => setState(() => _future = _load()), child: const Text('Retry')));
          final data = snapshot.data ?? _LectureResources.empty();
          return ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 30), children: [
            Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171B49), Color(0xFF5146C8)]), borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.subjectName.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                const SizedBox(height: 12),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                if (topic.isNotEmpty) ...[const SizedBox(height: 6), Text(topic, style: const TextStyle(color: Colors.white70, fontSize: 11))],
                const SizedBox(height: 13),
                Wrap(spacing: 8, children: [
                  _HeroCount(icon: Icons.play_circle_rounded, value: data.videos.length, label: 'Videos'),
                  _HeroCount(icon: Icons.folder_rounded, value: data.materials.length, label: 'Files'),
                ]),
              ]),
            ),
            if (description.isNotEmpty || notes.isNotEmpty) ...[
              const SizedBox(height: 22),
              const _SectionHeading(title: 'About this lecture', subtitle: 'الوصف والملاحظات الأساسية'),
              const SizedBox(height: 10),
              if (description.isNotEmpty) _TextPanel(text: description, icon: Icons.subject_rounded),
              if (notes.isNotEmpty) ...[const SizedBox(height: 9), _TextPanel(text: notes, icon: Icons.sticky_note_2_outlined)],
            ],
            const SizedBox(height: 22),
            _SectionHeading(title: 'Video explanation', subtitle: 'اضغط على الفيديو لفتحه على YouTube', count: data.videos.length),
            const SizedBox(height: 10),
            if (data.videos.isEmpty)
              const _EmptyState(icon: Icons.ondemand_video_rounded, title: 'No video added yet', subtitle: 'The explanation video will appear here when the owner adds it.')
            else
              ...data.videos.map((v) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _VideoCard(video: v, onTap: () => widget.onOpen((v['youtube_url'] ?? '').toString())))),
            const SizedBox(height: 14),
            _SectionHeading(title: 'Lecture materials', subtitle: 'كل الملفات والمراجع الخاصة بالمحاضرة', count: data.materials.length),
            const SizedBox(height: 10),
            if (data.materials.isEmpty)
              const _EmptyState(icon: Icons.folder_open_rounded, title: 'No files added yet', subtitle: 'Lecture PDFs, notes and Drive links will appear here.')
            else
              ...data.materials.map((x) => Padding(padding: const EdgeInsets.only(bottom: 9), child: _ResourceTile(icon: Icons.picture_as_pdf_rounded, title: (x['folder_name'] ?? 'Course file').toString(), subtitle: (x['description'] ?? '').toString(), accent: cs.primary, onTap: () => widget.onOpen((x['folder_url'] ?? '').toString())))),
          ]);
        },
      ),
    );
  }
}

class _LectureResources {
  final List<Map<String, dynamic>> videos, materials;
  const _LectureResources({required this.videos, required this.materials});
  factory _LectureResources.empty() => const _LectureResources(videos: [], materials: []);
}

class _VideoCard extends StatelessWidget {
  final Map<String, dynamic> video; final VoidCallback onTap;
  const _VideoCard({required this.video, required this.onTap});
  String? _id(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    if (uri.host.contains('youtu.be')) return uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
    if (uri.host.contains('youtube.com')) {
      if (uri.queryParameters['v'] != null) return uri.queryParameters['v'];
      if (uri.pathSegments.length >= 2 && ['embed', 'shorts', 'live'].contains(uri.pathSegments.first)) return uri.pathSegments[1];
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final url = (video['youtube_url'] ?? '').toString();
    final id = _id(url);
    final title = (video['title'] ?? 'YouTube video').toString();
    final description = (video['description'] ?? '').toString().trim();
    final channel = (video['channel'] ?? '').toString().trim();
    return Material(
      color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: cs.outlineVariant.withValues(alpha: .55))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(fit: StackFit.expand, children: [
                  if (id != null)
                    Image.network('https://img.youtube.com/vi/$id/hqdefault.jpg', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: cs.surfaceContainerHighest))
                  else Container(color: cs.surfaceContainerHighest),
                  Container(color: Colors.black.withValues(alpha: .22)),
                  const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 62)),
                  Positioned(right: 10, bottom: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.black.withValues(alpha: .65), borderRadius: BorderRadius.circular(8)), child: const Text('OPEN ON YOUTUBE', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .8)))),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
            if (description.isNotEmpty) ...[const SizedBox(height: 5), Text(description, style: TextStyle(fontSize: 10, height: 1.45, color: cs.onSurfaceVariant))],
            if (channel.isNotEmpty) ...[const SizedBox(height: 7), Row(children: [Icon(Icons.play_arrow_rounded, size: 14, color: cs.primary), const SizedBox(width: 4), Text(channel, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: cs.primary))])],
          ]),
        ),
      ),
    );
  }
}

class _TextPanel extends StatelessWidget {
  final String text; final IconData icon;
  const _TextPanel({required this.text, required this.icon});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17), border: Border.all(color: cs.outlineVariant.withValues(alpha: .55))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: cs.primary), const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12, height: 1.65))),
      ]),
    );
  }
}

class _ResourceTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap; final Color accent;
  const _ResourceTile({required this.icon, required this.title, required this.subtitle, required this.onTap, required this.accent});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: cs.outlineVariant.withValues(alpha: .5))),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: accent, size: 21)),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
              if (subtitle.trim().isNotEmpty) ...[const SizedBox(height: 4), Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant))],
            ])),
            const SizedBox(width: 7), Icon(Icons.open_in_new_rounded, size: 16, color: cs.primary),
          ]),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon; final String title, subtitle; final Widget? action;
  const _EmptyState({required this.icon, required this.title, required this.subtitle, this.action});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: .28), borderRadius: BorderRadius.circular(19), border: Border.all(color: cs.outlineVariant.withValues(alpha: .45))),
      child: Column(children: [
        Icon(icon, size: 34, color: cs.primary.withValues(alpha: .8)), const SizedBox(height: 9),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, height: 1.45, color: cs.onSurfaceVariant)),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ]),
    );
  }
}
