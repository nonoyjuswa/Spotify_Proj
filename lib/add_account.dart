import 'package:flutter/material.dart';
import 'profile.dart';
import 'shared/bottom_bar.dart';
import 'shared/constants.dart';

/// Represents a non-manager member of the Family plan.
class PlanMember {
  final String name;
  final Color color;
  final bool isManager;

  const PlanMember({
    required this.name,
    required this.color,
    this.isManager = false,
  });

  /// First letter of the member's name, uppercased for the avatar badge.
  String get letter {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }
}

/// Holds local mock state for Family plan members and saved accounts.
class PlanController extends ChangeNotifier {
  PlanController._();

  static final PlanController instance = PlanController._();

  static const int maxMembers = 6;

  static const List<Color> _memberColors = [
    Color(0xFF9E9E9E),
    Color(0xFFF26B2C),
    Color(0xFF6B8E5A),
    Color(0xFFFF6B35),
    Color(0xFF5C5470),
  ];

  static const List<PlanMember> _initialMembers = [
    PlanMember(name: 'Member A', color: Color(0xFF9E9E9E)),
    PlanMember(name: 'Member B', color: Color(0xFFF26B2C)),
    PlanMember(name: 'Member C', color: Color(0xFF6B8E5A)),
    PlanMember(name: 'Member D', color: Color(0xFFFF6B35)),
    PlanMember(name: 'Member E', color: Color(0xFF5C5470)),
  ];

  List<PlanMember> members = List<PlanMember>.from(_initialMembers);
  List<String> otherAccounts = [];

  int get totalMembers => members.length + 1; // +1 for the plan manager
  bool get isFull => totalMembers >= maxMembers;

  void addMember(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || isFull) return;
    final color = _memberColors[members.length % _memberColors.length];
    members.add(PlanMember(name: trimmed, color: color));
    notifyListeners();
  }

  void removeMember(PlanMember m) {
    members.remove(m);
    notifyListeners();
  }

  void addOtherAccount(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (!otherAccounts.contains(trimmed)) {
      otherAccounts.add(trimmed);
    }
    notifyListeners();
  }

  void switchToAccount(String name) {
    final oldName = profileDetailsNotifier.value.name;
    final currentColor = profileDetailsNotifier.value.avatarColor;
    otherAccounts.remove(name);
    if (oldName.isNotEmpty &&
        oldName != name &&
        !otherAccounts.contains(oldName)) {
      otherAccounts.add(oldName);
    }
    profileDetailsNotifier.value = ProfileDetails(
      name: name,
      avatarColor: currentColor,
    );
    notifyListeners();
  }

  void reset() {
    members = List<PlanMember>.from(_initialMembers);
    otherAccounts = [];
    notifyListeners();
  }
}

class AddAccountPage extends StatelessWidget {
  const AddAccountPage({super.key});

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmRemoveMember(
      BuildContext context, PlanMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        title: Text(
          'Remove ${member.name}?',
          style: const TextStyle(color: Colors.white),
        ),
        content: const Text(
          'They will lose access to your Family plan.',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      PlanController.instance.removeMember(member);
      _showSnackBar(context, 'Removed ${member.name} from your plan');
    }
  }

  void _showMemberSheet(BuildContext context, PlanMember member) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kPagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: member.color,
                    child: Text(
                      member.letter,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Plan member',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _confirmRemoveMember(context, member);
                },
                child: const Text('Remove from plan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const _AddMemberDialog(),
    );
  }

  void _showEditPlanSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListenableBuilder(
          listenable: PlanController.instance,
          builder: (_, _) {
            final controller = PlanController.instance;
            return Padding(
              padding: const EdgeInsets.all(kPagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Edit your plan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${controller.totalMembers}/${PlanController.maxMembers} members',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final member in controller.members)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: member.color,
                        child: Text(
                          member.letter,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove ${member.name}',
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () {
                          controller.removeMember(member);
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DB954),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      if (controller.isFull) {
                        _showSnackBar(
                          context,
                          'Your Family plan is full (6/6)',
                        );
                      } else {
                        _showAddMemberDialog(context);
                      }
                    },
                    child: const Text(
                      'Add member',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showAddAccountDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const _AddAccountDialog(),
    );
  }

  Future<void> _confirmSwitchAccount(
      BuildContext context, String accountName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF282828),
        title: Text(
          'Switch to $accountName?',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Switch'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      PlanController.instance.switchToAccount(accountName);
      _showSnackBar(context, 'Switched to $accountName');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      bottomNavigationBar: BottomBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable:
              Listenable.merge([PlanController.instance, profileDetailsNotifier]),
          builder: (context, _) {
            final controller = PlanController.instance;
            final profile = profileDetailsNotifier.value;

            return Column(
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
                          'Add account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 26), // balances the back arrow
                    ],
                  ),
                ),

                // SCROLLING CONTENT
                Expanded(
                  child: ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: kPagePadding),
                    children: [
                      const _SectionLabel('Plan members'),
                      _ManagerRow(profile: profile),
                      ...controller.members.map(
                        (m) => _MemberRow(
                          member: m,
                          onTap: () => _showMemberSheet(context, m),
                        ),
                      ),
                      _ActionRow(
                        icon: Icons.groups_outlined,
                        title: 'Edit your plan',
                        subtitle: 'Add or remove members',
                        onTap: () => _showEditPlanSheet(context),
                      ),
                      const SizedBox(height: 16),
                      const _SectionLabel('Other accounts'),
                      ...controller.otherAccounts.map(
                        (name) => _OtherAccountRow(
                          name: name,
                          onTap: () => _confirmSwitchAccount(context, name),
                        ),
                      ),
                      _ActionRow(
                        icon: Icons.add,
                        title: 'Add a different account',
                        onTap: () => _showAddAccountDialog(context),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog();

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _nameController.text.trim().isNotEmpty;
    return AlertDialog(
      backgroundColor: const Color(0xFF282828),
      title: const Text(
        'Add member',
        style: TextStyle(color: Colors.white),
      ),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Member name',
          hintStyle: TextStyle(color: Colors.grey),
        ),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: canAdd
              ? () {
                  PlanController.instance.addMember(_nameController.text);
                  Navigator.pop(context);
                }
              : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _AddAccountDialog extends StatefulWidget {
  const _AddAccountDialog();

  @override
  State<_AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends State<_AddAccountDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF282828),
      title: const Text(
        'Add a different account',
        style: TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Name',
              labelStyle: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Email',
              labelStyle: TextStyle(color: Colors.grey),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorText!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final email = _emailController.text.trim();
            if (name.isEmpty || !email.contains('@')) {
              setState(() {
                _errorText = 'Enter a name and a valid email';
              });
              return;
            }
            PlanController.instance.addOtherAccount(name);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: const TextStyle(color: Colors.grey, fontSize: 15),
      ),
    );
  }
}

class _ManagerRow extends StatelessWidget {
  final ProfileDetails profile;
  const _ManagerRow({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ProfileDetailsAvatar(profile: profile, radius: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Added · Plan manager',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final PlanMember member;
  final VoidCallback onTap;
  const _MemberRow({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: member.color,
              child: Text(
                member.letter,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Plan member',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtherAccountRow extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _OtherAccountRow({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFF3E3E3E),
              child: Text(
                letter,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to switch',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  const _ActionRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: const Color(0xFF2A2A2A),
              child: Icon(icon, color: Colors.grey.shade300, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
