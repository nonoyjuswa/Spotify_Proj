import 'package:flutter/material.dart';
import 'add_account.dart';
import 'profile.dart';
import 'shared/bottom_bar.dart';
import 'shared/constants.dart';

const double _cardSize = 165;

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  final Set<String> _addedWorkouts = {};
  final Set<String> _mixedPlaylists = {};
  final Set<String> _downloadedMixes = {};

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _cleanText(String value) => value.replaceAll('\n', ' ');

  void _toggleWorkout(String title) {
    setState(() {
      if (_addedWorkouts.contains(title)) {
        _addedWorkouts.remove(title);
        _showSnackBar('Removed from Your Library');
      } else {
        _addedWorkouts.add(title);
        _showSnackBar('Added to Your Library');
      }
    });
  }

  void _toggleMix(String title) {
    final cleanTitle = _cleanText(title);
    setState(() {
      if (_mixedPlaylists.contains(title)) {
        _mixedPlaylists.remove(title);
        _showSnackBar('Mix turned off');
      } else {
        _mixedPlaylists.add(title);
        _showSnackBar('$cleanTitle mixed');
      }
    });
  }

  void _toggleDownload(String label) {
    final cleanLabel = _cleanText(label);
    setState(() {
      if (_downloadedMixes.contains(label)) {
        _downloadedMixes.remove(label);
        _showSnackBar('Removed download');
      } else {
        _downloadedMixes.add(label);
        _showSnackBar('Downloaded $cleanLabel');
      }
    });
  }

  void _showBenefitsSheet() {
    const benefits = [
      'Ad-free listening',
      'Download to listen offline',
      'Play songs in any order',
      'High quality audio',
      'Listen with friends in real time',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kPagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Premium benefits',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (final benefit in benefits)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF1DB954),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        benefit,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      bottomNavigationBar: BottomBar(),
      body: SafeArea(
        child: Column(
          children: [
            // STICKY HEADER
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: kPagePadding, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 26),
                  ),
                  const Expanded(
                    child: Text(
                      'Your Premium',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 26),
                ],
              ),
            ),

            // SCROLLING CONTENT
            Expanded(
              child: ValueListenableBuilder<ProfileDetails>(
                valueListenable: profileDetailsNotifier,
                builder: (context, profile, _) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPagePadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Premium',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Member since February 2024',
                                style:
                                    TextStyle(color: Colors.grey, fontSize: 14),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                        const _PlanCard(),
                        const SizedBox(height: 20),

                        // BENEFITS HEADER
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: kPagePadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Your benefits',
                                  style: TextStyle(
                                      color: Colors.green, fontSize: 12)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Ready for you, ${profile.name}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: _showBenefitsSheet,
                                    borderRadius: BorderRadius.circular(4),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 2),
                                      child: Text(
                                        'Show more',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // TRY FITNESS VIDEOS
                        const _SectionTitle('Try fitness videos'),
                        _HorizontalList(
                          children: [
                            _FitnessCard(
                              title: 'Browse Weighted\nWorkouts',
                              caption:
                                  'Grab your weights, choose your own adventure and dive into Pelo...',
                              color: const Color(0xFF5C6670),
                              isAdded: _addedWorkouts
                                  .contains('Browse Weighted\nWorkouts'),
                              onToggle: () =>
                                  _toggleWorkout('Browse Weighted\nWorkouts'),
                            ),
                            _FitnessCard(
                              title: 'Browse Yoga\nWorkouts',
                              caption:
                                  "Grab your mat and dive into Peloton's collection of yoga classe...",
                              color: const Color(0xFF6B6B6B),
                              isAdded: _addedWorkouts
                                  .contains('Browse Yoga\nWorkouts'),
                              onToggle: () =>
                                  _toggleWorkout('Browse Yoga\nWorkouts'),
                            ),
                            _FitnessCard(
                              title: 'Browse\nWorkouts',
                              caption: 'Floor cardio, no equipment needed',
                              color: const Color(0xFF4A5568),
                              isAdded:
                                  _addedWorkouts.contains('Browse\nWorkouts'),
                              onToggle: () =>
                                  _toggleWorkout('Browse\nWorkouts'),
                            ),
                          ],
                        ),

                        // MIX YOUR PLAYLISTS
                        const _SectionTitle('Mix your playlists'),
                        _HorizontalList(
                          children: [
                            _MixCard(
                              title: 'Ms. Independent',
                              ownerName: profile.name,
                              colors: const [
                                Color(0xFFB23A48),
                                Color(0xFFC9A66B),
                                Color(0xFF6B4F3A),
                                Color(0xFF3A3A3A),
                              ],
                              isMixed:
                                  _mixedPlaylists.contains('Ms. Independent'),
                              onToggle: () => _toggleMix('Ms. Independent'),
                            ),
                            _MixCard(
                              title: 'Safe Space Act',
                              ownerName: profile.name,
                              colors: const [
                                Color(0xFF7A6A55),
                                Color(0xFF2B2B33),
                                Color(0xFF4A3F36),
                                Color(0xFFD08A3C),
                              ],
                              isMixed:
                                  _mixedPlaylists.contains('Safe Space Act'),
                              onToggle: () => _toggleMix('Safe Space Act'),
                            ),
                            _MixCard(
                              title: '(ㅠ_ㅠ)',
                              ownerName: profile.name,
                              colors: const [
                                Color(0xFF3A4A5C),
                                Color(0xFF5C6670),
                                Color(0xFF2B3A4A),
                                Color(0xFF6B7A8A),
                              ],
                              isMixed: _mixedPlaylists.contains('(ㅠ_ㅠ)'),
                              onToggle: () => _toggleMix('(ㅠ_ㅠ)'),
                            ),
                          ],
                        ),

                        // SUGGESTED DOWNLOADS
                        const _SectionTitle('Suggested downloads'),
                        _HorizontalList(
                          children: [
                            _DownloadCard(
                              caption:
                                  'Olivia Dean, ADÉLA, Malcolm Todd, Dominic Fike, Holly Humber...',
                              color: const Color(0xFFD8B8A8),
                              label: 'Chillax\nKa Muna!',
                              isDownloaded: _downloadedMixes
                                  .contains('Chillax\nKa Muna!'),
                              onToggle: () =>
                                  _toggleDownload('Chillax\nKa Muna!'),
                            ),
                            _DownloadCard(
                              caption:
                                  'Laufey, beabadoobee, Conan Gray, kuala, STUTS',
                              color: const Color(0xFFF2A9A9),
                              label: 'tapioca',
                              isDownloaded:
                                  _downloadedMixes.contains('tapioca'),
                              onToggle: () => _toggleDownload('tapioca'),
                            ),
                            _DownloadCard(
                              caption: 'Teddy Swims, Mariah Carey',
                              color: const Color(0xFF3A4A6B),
                              label: 'mag',
                              isDownloaded: _downloadedMixes.contains('mag'),
                              onToggle: () => _toggleDownload('mag'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // EXPLORE MORE
                        Center(
                          child: InkWell(
                            onTap: _showBenefitsSheet,
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.grey.shade600),
                              ),
                              child: const Text(
                                'Explore more benefits',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Plan card
// ---------------------------------------------------------------------------

class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    const double r = 16;
    const double step = 22;

    return ListenableBuilder(
      listenable:
          Listenable.merge([PlanController.instance, profileDetailsNotifier]),
      builder: (context, _) {
        final controller = PlanController.instance;
        final profile = profileDetailsNotifier.value;
        final trimmed = profile.name.trim();
        final managerLetter =
            trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();

        final avatars = <_Avatar>[
          _Avatar(managerLetter, profile.avatarColor),
          for (final m in controller.members) _Avatar(m.letter, m.color),
        ];

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: kPagePadding),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF6A2F8F),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.graphic_eq, color: Color(0xFFD7B3F0), size: 18),
                  SizedBox(width: 6),
                  Text('Premium',
                      style: TextStyle(
                          color: Color(0xFFD7B3F0),
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 6),
              const Text('Family',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                '${controller.totalMembers} of ${PlanController.maxMembers} members',
                style: const TextStyle(
                  color: Color(0xFFD7B3F0),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  SizedBox(
                    width: step * (avatars.length - 1) + r * 2,
                    height: r * 2,
                    child: Stack(
                      children: [
                        for (int i = 0; i < avatars.length; i++)
                          Positioned(
                            left: i * step,
                            child: CircleAvatar(
                              radius: r,
                              backgroundColor: avatars[i].color,
                              child: Text(
                                avatars[i].letter,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: 'Manage plan',
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddAccountPage(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white),
                        ),
                        child: const Text('Manage',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Avatar {
  final String letter;
  final Color color;
  const _Avatar(this.letter, this.color);
}

// ---------------------------------------------------------------------------
// Section helpers
// ---------------------------------------------------------------------------

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kPagePadding, 32, kPagePadding, 12),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _HorizontalList extends StatelessWidget {
  final List<Widget> children;
  const _HorizontalList({required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: kPagePadding),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cards
// ---------------------------------------------------------------------------

class _FitnessCard extends StatelessWidget {
  final String title;
  final String caption;
  final Color color;
  final bool isAdded;
  final VoidCallback onToggle;

  const _FitnessCard({
    required this.title,
    required this.caption,
    required this.color,
    required this.isAdded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cleanTitle = title.replaceAll('\n', ' ');

    return SizedBox(
      width: _cardSize,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: _cardSize,
              height: _cardSize,
              color: color,
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text('PELOTON',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700)),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32, // fits 2 lines at fontSize 12
            child: Text(caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          const SizedBox(height: 12),
          IconButton(
            tooltip: isAdded ? 'Remove $cleanTitle' : 'Add $cleanTitle',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onToggle,
            icon: Icon(
              isAdded ? Icons.check_circle : Icons.add_circle_outline,
              color: isAdded ? const Color(0xFF1DB954) : Colors.grey,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _MixCard extends StatelessWidget {
  final String title;
  final String ownerName;
  final List<Color> colors; // 4 colors for the 2x2 cover
  final bool isMixed;
  final VoidCallback onToggle;

  const _MixCard({
    required this.title,
    required this.ownerName,
    required this.colors,
    required this.isMixed,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final pillTextColor = isMixed ? Colors.black : Colors.white;

    return SizedBox(
      width: _cardSize,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: _cardSize,
              height: _cardSize,
              child: GridView.count(
                crossAxisCount: 2,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [for (final c in colors) Container(color: c)],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(ownerName,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isMixed
                    ? const Color(0xFF1DB954)
                    : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune, color: pillTextColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    isMixed ? 'Mixed' : 'Mix',
                    style: TextStyle(
                      color: pillTextColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DownloadCard extends StatelessWidget {
  final String caption;
  final Color color;
  final String label;
  final bool isDownloaded;
  final VoidCallback onToggle;

  const _DownloadCard({
    required this.caption,
    required this.color,
    required this.label,
    required this.isDownloaded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cleanLabel = label.replaceAll('\n', ' ');

    return SizedBox(
      width: _cardSize,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              width: _cardSize,
              height: _cardSize,
              color: color,
              padding: const EdgeInsets.all(10),
              alignment: Alignment.bottomLeft,
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32, // fits 2 lines at fontSize 12
            child: Text(caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          const SizedBox(height: 12),
          IconButton(
            tooltip: isDownloaded ? 'Remove download' : 'Download $cleanLabel',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onToggle,
            icon: Icon(
              isDownloaded
                  ? Icons.arrow_circle_down
                  : Icons.arrow_circle_down_outlined,
              color: isDownloaded ? const Color(0xFF1DB954) : Colors.grey,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}
