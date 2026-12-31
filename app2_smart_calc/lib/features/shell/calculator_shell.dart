import 'package:material_ui/material_ui.dart';

import '../../design/calc_colors.dart';
import '../../design/smart_theme.dart';
import '../../widgets/brand_mark.dart';
import '../converter/converter_page.dart';
import '../gpa/gpa_page.dart';

/// Root navigation for SmartCalc.
///
/// * Below [railBreakpoint] a compact brand bar sits above the active tool and
///   a Material [NavigationBar] sits at the bottom.
/// * At [railBreakpoint] and wider a custom side panel replaces the bottom
///   navigation so both tools have room to breathe.
///
/// The active tool is kept in an [IndexedStack], so text, selected units,
/// courses and scroll position survive switching between Converter and CGPA.
class CalculatorShell extends StatefulWidget {
  const CalculatorShell({super.key});

  static const Key converterDestinationKey = Key('navConverter');
  static const Key gpaDestinationKey = Key('navGpa');
  static const Key pageStackKey = Key('pageStack');
  static const Key bottomNavKey = Key('bottomNav');
  static const Key sideNavKey = Key('sideNav');
  static const Key brandBarKey = Key('mobileBrandBar');
  static const double railBreakpoint = 1000;

  @override
  State<CalculatorShell> createState() => _CalculatorShellState();
}

class _CalculatorShellState extends State<CalculatorShell> {
  int _selectedIndex = 0;

  void _select(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= CalculatorShell.railBreakpoint;
    final pages = IndexedStack(
      key: CalculatorShell.pageStackKey,
      index: _selectedIndex,
      children: const [ConverterPage(), GpaPage()],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _SideNav(selectedIndex: _selectedIndex, onSelect: _select),
            Expanded(child: pages),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const _MobileBrandBar(),
          Expanded(child: pages),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: CalcColors.surface,
          border: Border(top: BorderSide(color: CalcColors.outline)),
        ),
        child: NavigationBar(
          key: CalculatorShell.bottomNavKey,
          selectedIndex: _selectedIndex,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              key: CalculatorShell.converterDestinationKey,
              icon: Icon(Icons.swap_horiz_rounded),
              label: 'Converter',
              tooltip: 'Unit Converter',
            ),
            NavigationDestination(
              key: CalculatorShell.gpaDestinationKey,
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(Icons.school_rounded),
              label: 'CGPA',
              tooltip: 'Quick CGPA Calculator',
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileBrandBar extends StatelessWidget {
  const _MobileBrandBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: CalculatorShell.brandBarKey,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      child: Row(
        children: [
          const BrandMark(size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'SmartCalc',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: CalcColors.ink,
                  ),
                ),
                Text(
                  'Unit & CGPA Calculator',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: CalcColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: CalcColors.goldSoft,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: CalcColors.gold.withValues(alpha: 0.4)),
            ),
            child: const Text(
              'TAU-CSC 307',
              style: TextStyle(
                fontFamily: CalcFonts.sans,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: CalcColors.emeraldDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: CalculatorShell.sideNavKey,
      width: 232,
      decoration: const BoxDecoration(
        color: CalcColors.surface,
        border: Border(right: BorderSide(color: CalcColors.outline)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 26, 22, 0),
              child: Row(
                children: [
                  BrandMark(size: 40),
                  SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SmartCalc',
                          style: TextStyle(
                            fontFamily: CalcFonts.sans,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: CalcColors.ink,
                          ),
                        ),
                        Text(
                          'Units & CGPA',
                          style: TextStyle(
                            fontFamily: CalcFonts.sans,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: CalcColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(0, 28, 0, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 26),
                      child: Text(
                        'WORKSPACE',
                        style: TextStyle(
                          fontFamily: CalcFonts.sans,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: CalcColors.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SideNavItem(
                      key: CalculatorShell.converterDestinationKey,
                      icon: Icons.swap_horiz_rounded,
                      label: 'Converter',
                      caption: 'Temperature · Length · Weight',
                      selected: selectedIndex == 0,
                      onTap: () => onSelect(0),
                    ),
                    const SizedBox(height: 8),
                    _SideNavItem(
                      key: CalculatorShell.gpaDestinationKey,
                      icon: Icons.school_outlined,
                      label: 'CGPA',
                      caption: 'Courses · GPA · 5.0 scale',
                      selected: selectedIndex == 1,
                      onTap: () => onSelect(1),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CalcColors.surfaceTint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CalcColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: CalcColors.goldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: CalcColors.emeraldDeep,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Quick tip',
                            style: TextStyle(
                              fontFamily: CalcFonts.sans,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: CalcColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your courses are kept while you switch between Converter '
                      'and CGPA.',
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 11.5,
                        height: 1.5,
                        color: CalcColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'TAU-CSC 307',
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: CalcColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label — $caption',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  gradient: selected ? CalcColors.emeraldGradient : null,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: CalcColors.emeraldDeep.withValues(
                              alpha: 0.22,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: selected
                            ? CalcColors.goldSoft
                            : CalcColors.emeraldTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        size: 19,
                        color: selected
                            ? CalcColors.emeraldDeep
                            : CalcColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: TextStyle(
                              fontFamily: CalcFonts.sans,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? CalcColors.onDark
                                  : CalcColors.ink,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            caption,
                            style: TextStyle(
                              fontFamily: CalcFonts.sans,
                              fontSize: 10.5,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? CalcColors.onDarkMuted
                                  : CalcColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
