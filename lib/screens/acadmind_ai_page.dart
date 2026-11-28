import 'package:flutter/material.dart';
import 'notification_center.dart';
import 'study_library.dart';
import 'study_tools.dart';

class _AiToolItem {
  final String title, subtitle, category;
  final IconData icon;
  final Color color;
  const _AiToolItem(this.title, this.subtitle, this.category, this.icon, this.color);
}

const _aiTools = <_AiToolItem>[
  _AiToolItem('AI Study Assistant', 'Ask questions and get help from your course materials.', 'Assistant', Icons.forum_rounded, Color(0xFF7868F6)),
  _AiToolItem('PDF Analyzer', 'Understand lecture files and extract key information.', 'Documents', Icons.picture_as_pdf_rounded, Color(0xFFE36B78)),
  _AiToolItem('Smart Summarizer', 'Turn long lessons into clear, structured notes.', 'Documents', Icons.summarize_rounded, Color(0xFF299D91)),
  _AiToolItem('Quiz Generator', 'Create practice questions and check your understanding.', 'Practice', Icons.quiz_rounded, Color(0xFFE39A45)),
  _AiToolItem('Flashcards', 'Build quick revision cards from important concepts.', 'Practice', Icons.style_rounded, Color(0xFF4C8BD8)),
  _AiToolItem('AI Explainer', 'Break down difficult topics into simple steps.', 'Assistant', Icons.lightbulb_rounded, Color(0xFFB68A35)),
  _AiToolItem('Study Planner', 'Organize your study time into realistic sessions.', 'Planning', Icons.calendar_month_rounded, Color(0xFFB16BD4)),
  _AiToolItem('Progress Analytics', 'Review your progress and find what to improve next.', 'Planning', Icons.insights_rounded, Color(0xFF339C9A)),
];

class AcadMindAiPage extends StatefulWidget {
  const AcadMindAiPage({super.key});
  @override
  State<AcadMindAiPage> createState() => _AcadMindAiPageState();
}

class _AcadMindAiPageState extends State<AcadMindAiPage> {
  final _questionController = TextEditingController();
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  static const _categories = ['All', 'Assistant', 'Documents', 'Practice', 'Planning'];

  @override
  void dispose() {
    _questionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openAssistant() {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;
    openStudyTool(context, 'AI Study Assistant', initialPrompt: question);
  }

  void _openTool(_AiToolItem tool) => openStudyTool(context, tool.title);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 760 ? 3 : 2;
    final query = _searchController.text.trim().toLowerCase();
    final visibleTools = _aiTools.where((tool) {
      final categoryMatches = _selectedCategory == 'All' || tool.category == _selectedCategory;
      final queryMatches = query.isEmpty || tool.title.toLowerCase().contains(query) || tool.subtitle.toLowerCase().contains(query);
      return categoryMatches && queryMatches;
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [cs.primary, cs.tertiary], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('AcadMind AI', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                  Text('Your intelligent study space', style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
                ])),
                IconButton(
                  tooltip: 'Your AI Library',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyLibraryPage())),
                  icon: const Icon(Icons.bookmarks_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: 'Notifications',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationCenterPage())),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF101538), Color(0xFF342C85), Color(0xFF6A5BEA)]),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: const Color(0xFF6257D9).withValues(alpha: .22), blurRadius: 26, offset: const Offset(0, 12))],
                ),
                child: Stack(children: [
                  Positioned(right: -30, top: -40, child: Container(
                    width: 170, height: 170,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: .08), width: 24)),
                  )),
                  Positioned(right: 30, bottom: -66, child: Container(
                    width: 140, height: 140,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .045)),
                  )),
                  Padding(
                    padding: const EdgeInsets.all(21),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .13), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: .14))),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.auto_awesome_rounded, size: 12, color: Colors.white), SizedBox(width: 6),
                          Text('YOUR AI STUDY PARTNER', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                        ]),
                      ),
                      const SizedBox(height: 17),
                      const Text('Make every study\nsession count.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -.7)),
                      const SizedBox(height: 8),
                      Text('Understand lectures, explore ideas and prepare for exams with one focused AI workspace.', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 11, height: 1.55)),
                      const SizedBox(height: 19),
                      Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
                        child: TextField(
                          controller: _questionController,
                          minLines: 1, maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _openAssistant(),
                          decoration: InputDecoration(
                            hintText: 'Ask a question or paste a topic...',
                            hintStyle: TextStyle(color: Colors.blueGrey.shade400, fontSize: 11),
                            prefixIcon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF6358DA)),
                            suffixIcon: IconButton(onPressed: _openAssistant, tooltip: 'Start AI chat', icon: const Icon(Icons.arrow_upward_rounded, color: Color(0xFF6358DA))),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      const Wrap(spacing: 7, runSpacing: 7, children: [
                        _AiHeroTag(icon: Icons.menu_book_rounded, label: 'Course aware'),
                        _AiHeroTag(icon: Icons.picture_as_pdf_rounded, label: 'PDF tools'),
                        _AiHeroTag(icon: Icons.bolt_rounded, label: 'Fast revision'),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
            sliver: SliverToBoxAdapter(
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your toolkit', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  SizedBox(height: 3),
                  Text('Pick a tool and get straight to work', style: TextStyle(fontSize: 10.5)),
                ])),
                Text('08 TOOLS', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search tools',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)),
                  filled: true,
                  fillColor: cs.surfaceContainerHighest.withValues(alpha: .42),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    label: Text(category == 'All' ? 'All tools' : category),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = category),
                    showCheckmark: false,
                    labelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: selected ? cs.onPrimary : cs.onSurface),
                    selectedColor: cs.primary,
                    backgroundColor: cs.surfaceContainerHighest.withValues(alpha: .42),
                    side: BorderSide(color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: .6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  );
                },
              ),
            ),
          ),
          if (visibleTools.isEmpty)
            SliverPadding(padding: const EdgeInsets.all(24), sliver: SliverToBoxAdapter(
              child: Center(child: Text('No tools match your search.', style: TextStyle(color: cs.onSurfaceVariant))),
            ))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _AiToolCard(tool: visibleTools[index], onTap: () => _openTool(visibleTools[index])),
                  childCount: visibleTools.length,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: width >= 760 ? 1.25 : 1.04),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 34),
            sliver: SliverToBoxAdapter(
              child: Material(
                color: cs.primaryContainer.withValues(alpha: .34),
                borderRadius: BorderRadius.circular(23),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyLibraryPage())),
                  borderRadius: BorderRadius.circular(23),
                  child: Padding(
                    padding: const EdgeInsets.all(17),
                    child: Row(children: [
                      Container(width: 48, height: 48, decoration: BoxDecoration(color: cs.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.library_books_rounded, color: cs.primary, size: 23)),
                      const SizedBox(width: 12),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Your AI Library', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                        SizedBox(height: 4),
                        Text('Saved summaries, conversations, quizzes and notes in one place.', style: TextStyle(fontSize: 10, height: 1.45)),
                      ])),
                      Icon(Icons.arrow_forward_ios_rounded, size: 15, color: cs.primary),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiHeroTag extends StatelessWidget {
  final IconData icon; final String label;
  const _AiHeroTag({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 11, color: Colors.white), const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w800)),
    ]),
  );
}

class _AiToolCard extends StatelessWidget {
  final _AiToolItem tool; final VoidCallback onTap;
  const _AiToolCard({required this.tool, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(21),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(21),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(21), border: Border.all(color: cs.outlineVariant.withValues(alpha: .55))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 43, height: 43, decoration: BoxDecoration(color: tool.color.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)), child: Icon(tool.icon, color: tool.color, size: 22)),
              const Spacer(),
              Icon(Icons.north_east_rounded, color: cs.onSurfaceVariant.withValues(alpha: .65), size: 16),
            ]),
            const Spacer(),
            Text(tool.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(tool.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 9.5, height: 1.4)),
            const SizedBox(height: 9),
            Row(children: [
              Text('Open tool', style: TextStyle(color: cs.primary, fontSize: 9, fontWeight: FontWeight.w900)),
              const Spacer(), Icon(Icons.arrow_forward_rounded, size: 14, color: cs.primary),
            ]),
          ]),
        ),
      ),
    );
  }
}
