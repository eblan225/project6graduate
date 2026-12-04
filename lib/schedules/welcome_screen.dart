import 'package:material_ui/material_ui.dart';

import '../ui/app_theme.dart';
import '../models/degree_timeline.dart';

/// Planning preferences live here; semester schedules have their own screen.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onContinue});
  final ValueChanged<DegreeTimeline> onContinue;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final form = GlobalKey<FormState>();
  final major = TextEditingController();
  int programYears = 4;
  int currentSemester = 1;
  bool startsInFall = true;
  final startYear = TextEditingController();

  DegreeTimeline? get timeline {
    final year = int.tryParse(startYear.text.trim());
    if (year == null || year < 1900 || year > 2200) return null;
    return DegreeTimeline(
      programYears: programYears,
      startYear: year,
      startsInFall: startsInFall,
      currentSemester: currentSemester,
    );
  }

  @override
  void dispose() {
    major.dispose();
    startYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Form(
        key: form,
        child: AppPage(
          children: [
            const SizedBox(height: 18),
            const GraduateWordmark(height: 48),
            const SizedBox(height: 12),
            Text(
              'Plan your path to graduation',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Set your major, program length, and starting term to estimate your final semester.',
              style: TextStyle(
                height: 1.6,
                color: AppStyle.secondaryText,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            _TimelineSummary(
              current: currentSemester,
              total: programYears * 2,
              timeline: timeline,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: major,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'What is your major?',
                hintText: 'e.g. Computer Science or Undecided',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your major, or type Undecided'
                  : null,
            ),
            const SizedBox(height: 24),
            Text(
              'How long is your degree program?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: programYears,
              decoration: const InputDecoration(labelText: 'Degree program'),
              items: const [2, 4, 5]
                  .map(
                    (years) => DropdownMenuItem(
                      value: years,
                      child: Text('$years-year program'),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() {
                programYears = value!;
                if (currentSemester > programYears * 2) {
                  currentSemester = programYears * 2;
                }
              }),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<bool>(
              initialValue: startsInFall,
              decoration: const InputDecoration(
                labelText: 'First semester term',
              ),
              items: const [
                DropdownMenuItem(value: true, child: Text('Fall')),
                DropdownMenuItem(value: false, child: Text('Spring')),
              ],
              onChanged: (value) => setState(() => startsInFall = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('firstSemesterYearField'),
              controller: startYear,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'First semester year',
                hintText: 'e.g. 2027',
              ),
              onChanged: (_) => setState(() {}),
              validator: (_) =>
                  timeline == null ? 'Enter a year from 1900 to 2200' : null,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              key: ValueKey(programYears),
              initialValue: currentSemester,
              decoration: const InputDecoration(
                labelText: 'Current semester in your degree',
              ),
              isExpanded: true,
              items: List.generate(
                programYears * 2,
                (i) => DropdownMenuItem(
                  value: i + 1,
                  child: Text(
                    'Semester ${i + 1}${timeline == null ? '' : ' · ${timeline!.semesterLabel(i + 1)}'}',
                  ),
                ),
              ),
              onChanged: (value) => setState(() => currentSemester = value!),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () {
                if (form.currentState!.validate()) {
                  FocusScope.of(context).unfocus();
                  widget.onContinue(timeline!);
                }
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Continue to schedules'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Save changes with Continue to schedules. Dates and remaining semesters guide your timeline; required courses still need degree requirements and completed-course information.',
              style: TextStyle(height: 1.5, color: AppStyle.secondaryText),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );
}

class _TimelineSummary extends StatelessWidget {
  const _TimelineSummary({
    required this.current,
    required this.total,
    required this.timeline,
  });

  final int current;
  final int total;
  final DegreeTimeline? timeline;

  @override
  Widget build(BuildContext context) {
    final plan = timeline;
    final detail = plan == null
        ? 'Enter your first semester year to see your estimated final term.'
        : 'Final term · ${plan.semesterLabel(total)} · '
              '${plan.semestersAfterCurrent} semesters after your current term.';
    return Semantics(
      container: true,
      label: 'Degree timeline',
      value: 'Semester $current of $total. $detail',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppStyle.plum,
          borderRadius: BorderRadius.circular(AppStyle.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Semester $current of $total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var term = 1; term <= total; term++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: term < total ? 4 : 0),
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: term == current
                                ? AppStyle.coral
                                : term < current
                                ? AppStyle.lilac
                                : const Color(0xFF655B89),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              detail,
              style: const TextStyle(color: Colors.white, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
