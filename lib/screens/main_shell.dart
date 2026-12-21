import 'package:flutter/material.dart';

import '../language/ui_text.dart';
import '../navigation/app_destination.dart';
import '../services/auth_service.dart';
import '../services/session_store.dart';
import '../theme/app_motion.dart';
import '../theme/theme_settings.dart';
import 'appointments_screen.dart';
import 'consultation_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'messages_screen.dart';
import 'payment_screen.dart';
import 'profile_screen.dart';

/// Signed-in frame: app bar, one page, and the tab control.
///
/// Phones use a bottom bar. Windows at least [MainShell.railBreakpoint]
/// wide use a side rail, so the same pages work on a handset and on a
/// desktop browser.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.user,
    required this.authService,
    this.paymentReturn,
  });

  final SignedInUser user;
  final AuthService authService;
  final String? paymentReturn;

  static const railBreakpoint = 840.0;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = AppDestination.home.index;
  int _unreadMessages = 0;
  late SignedInUser _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    SessionStore.save(_user);
    final paymentReturn = widget.paymentReturn;
    if (paymentReturn != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPaymentReturn(paymentReturn));
    }
  }

  Future<void> _openPaymentReturn(String status) async {
    if (!mounted) {
      return;
    }
    final l10n = context.l10n;
    final message = switch (status) {
      'paid' => l10n.paymentReturnedPaid,
      'cancelled' => l10n.paymentReturnedCancelled,
      _ => l10n.paymentReturnedFailed,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentScreen(
          authService: widget.authService,
          user: _user,
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final easy = ThemeScope.of(context).easyMode;
    if (easy && _index == AppDestination.consultation.index) {
      _index = AppDestination.home.index;
    }
  }

  void _select(AppDestination destination) {
    final easy = ThemeScope.of(context).easyMode;
    if (easy && destination == AppDestination.consultation) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (routeContext) => Scaffold(
            appBar: AppBar(
              title: Text(routeContext.l10n.navConsultation),
            ),
            body: ConsultationScreen(
              user: _user,
              authService: widget.authService,
              active: true,
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _index = destination.index);
  }

  Future<void> _logout() async {
    await SessionStore.clear();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(authService: widget.authService),
      ),
    );
  }

  void _applyUser(SignedInUser user) {
    SessionStore.save(user);
    setState(() => _user = user);
  }

  void _setUnreadMessages(int count) {
    if (count == _unreadMessages) {
      return;
    }
    setState(() => _unreadMessages = count);
  }

  Widget _pageFor(AppDestination destination) {
    switch (destination) {
      case AppDestination.home:
        return HomeScreen(
          user: _user,
          authService: widget.authService,
          active: _index == AppDestination.home.index,
          onOpen: _select,
        );
      case AppDestination.appointments:
        return AppointmentsScreen(
          user: _user,
          authService: widget.authService,
        );
      case AppDestination.messages:
        return MessagesScreen(
          authService: widget.authService,
          token: _user.token,
          active: _index == AppDestination.messages.index,
          onUnreadChanged: _setUnreadMessages,
        );
      case AppDestination.consultation:
        return ConsultationScreen(
          user: _user,
          authService: widget.authService,
          active: _index == AppDestination.consultation.index,
        );
      case AppDestination.profile:
        return ProfileScreen(
          user: _user,
          authService: widget.authService,
          onLogout: _logout,
          onUserChanged: _applyUser,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= MainShell.railBreakpoint;
    final easy = ThemeScope.of(context).easyMode;
    final tabs = _visibleTabs(easy);
    final current = AppDestination.values[_index];
    final selectedTab = tabs.indexOf(current);
    final l10n = context.l10n;
    // Off-screen tabs stay built, so a later list can keep its scroll position.
    // Inactive tabs disable selection so drag-select and Ctrl+A stay on the visible tab.
    final pages = _TabMotion(
      index: _index,
      child: IndexedStack(
        index: _index,
        alignment: Alignment.topCenter,
        children: [
          for (final destination in AppDestination.values)
            destination.index == _index
                ? _pageFor(destination)
                : SelectionContainer.disabled(child: _pageFor(destination)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(current.localizedLabel(l10n))),
      body: wide
          ? Row(
              children: [
                _SideRail(
                  tabs: tabs,
                  selectedIndex: selectedTab < 0 ? 0 : selectedTab,
                  unreadMessages: _unreadMessages,
                  onSelect: _select,
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages),
              ],
            )
          : pages,
      bottomNavigationBar: wide
          ? null
          : _BottomBar(
              tabs: tabs,
              selectedIndex: selectedTab < 0 ? 0 : selectedTab,
              unreadMessages: _unreadMessages,
              onSelect: _select,
            ),
    );
  }
}

/// Fades the visible tab when the person changes tabs.
///
/// The first tab is already visible. Off-screen tabs stay in the stack.
class _TabMotion extends StatefulWidget {
  const _TabMotion({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabMotion> createState() => _TabMotionState();
}

class _TabMotionState extends State<_TabMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.duration,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _TabMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.curve,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: AppMotion.enterOffset,
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

List<AppDestination> _visibleTabs(bool easy) {
  if (!easy) {
    return AppDestination.values;
  }
  return const [
    AppDestination.home,
    AppDestination.appointments,
    AppDestination.messages,
    AppDestination.profile,
  ];
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.tabs,
    required this.selectedIndex,
    required this.unreadMessages,
    required this.onSelect,
  });

  final List<AppDestination> tabs;
  final int selectedIndex;
  final int unreadMessages;
  final ValueChanged<AppDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (index) {
        onSelect(tabs[index]);
      },
      destinations: [
        for (final destination in tabs)
          NavigationDestination(
            icon: _navIcon(destination, destination.icon, unreadMessages),
            selectedIcon: _navIcon(
              destination,
              destination.selectedIcon,
              unreadMessages,
            ),
            label: destination.localizedLabel(context.l10n),
          ),
      ],
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({
    required this.tabs,
    required this.selectedIndex,
    required this.unreadMessages,
    required this.onSelect,
  });

  final List<AppDestination> tabs;
  final int selectedIndex;
  final int unreadMessages;
  final ValueChanged<AppDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      backgroundColor: Theme.of(context).colorScheme.surface,
      labelType: NavigationRailLabelType.all,
      onDestinationSelected: (index) {
        onSelect(tabs[index]);
      },
      destinations: [
        for (final destination in tabs)
          NavigationRailDestination(
            icon: _navIcon(destination, destination.icon, unreadMessages),
            selectedIcon: _navIcon(
              destination,
              destination.selectedIcon,
              unreadMessages,
            ),
            label: Text(destination.localizedLabel(context.l10n)),
          ),
      ],
    );
  }
}

Widget _navIcon(AppDestination destination, IconData icon, int unreadMessages) {
  final child = Icon(icon);
  if (destination != AppDestination.messages || unreadMessages <= 0) {
    return child;
  }
  final label = unreadMessages > 99 ? '99+' : '$unreadMessages';
  return Badge(
    label: Text(label),
    backgroundColor: const Color(0xFFE53935),
    textColor: Colors.white,
    child: child,
  );
}
