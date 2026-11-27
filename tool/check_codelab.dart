// Checks that CODELAB.md matches the step branches exactly:
//
//  1. Every ```dart block in "## Step N" is in the code on branch step-N.
//  2. Every line that step N adds (git diff step-(N-1) step-N) appears in one
//     of that step's ```dart blocks, so the instructions aren't missing code.
//
//   dart run tool/check_codelab.dart
//
// Needs the branches locally (or as origin/step-N, e.g. in a fresh clone).
import 'dart:io';

const _steps = 4;

void main() {
  final codelab = File('CODELAB.md').readAsStringSync();
  var problems = 0;

  for (var step = 1; step <= _steps; step++) {
    final blocks = _dartBlocks(_section(codelab, step));
    final branch = _ref('step-$step');
    final previous = _ref(step == 1 ? 'start' : 'step-${step - 1}');
    final changedFiles = _git([
      'diff',
      '--name-only',
      previous,
      branch,
    ]).split('\n').where((f) => f.endsWith('.dart')).toList();
    final code = [
      for (final file in changedFiles) _git(['show', '$branch:$file']),
    ].join('\n');

    for (final block in blocks) {
      if (!code.contains(block)) {
        problems++;
        stderr.writeln(
          'Step $step: this CODELAB block is not in $branch:\n$block\n',
        );
      }
    }

    final added = _git(['diff', '-U0', previous, branch, '--', ...changedFiles])
        .split('\n')
        .where((l) => l.startsWith('+') && !l.startsWith('+++'))
        .map((l) => l.substring(1))
        .where((l) => l.trim().isNotEmpty);
    final allBlocks = blocks.join('\n');
    for (final line in added) {
      if (!allBlocks.contains(line)) {
        problems++;
        stderr.writeln(
          'Step $step: CODELAB never shows this added line:\n$line\n',
        );
      }
    }
    stdout.writeln('Step $step: ${blocks.length} code blocks checked.');
  }

  if (problems > 0) {
    stderr.writeln('$problems problem(s): CODELAB.md and the branches differ.');
    exit(1);
  }
  stdout.writeln('CODELAB.md matches the step branches.');
}

/// The text from "## Step N" up to the next "## " heading.
String _section(String markdown, int step) {
  final start = markdown.indexOf('\n## Step $step:');
  if (start < 0) throw StateError('No "## Step $step:" heading in CODELAB.md');
  final end = markdown.indexOf('\n## ', start + 1);
  return markdown.substring(start, end < 0 ? markdown.length : end);
}

List<String> _dartBlocks(String markdown) => RegExp(
  r'```dart\n([\s\S]*?)\n```',
).allMatches(markdown).map((m) => m.group(1)!).toList();

/// Uses the local branch if there is one, otherwise `origin/<branch>`.
String _ref(String branch) {
  final local = Process.runSync('git', ['rev-parse', '--verify', '-q', branch]);
  return local.exitCode == 0 ? branch : 'origin/$branch';
}

String _git(List<String> args) {
  final result = Process.runSync('git', args);
  if (result.exitCode != 0) {
    throw ProcessException('git', args, '${result.stderr}', result.exitCode);
  }
  return result.stdout as String;
}
