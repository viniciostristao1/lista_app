// Guarda de documentação: a "Versão atual (A)" do README (o que o usuário lê) tem que ser a
// versão do pubspec (AGENTS.md §4). Já aconteceu de cortar versão e deixar o README velho.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// '1.0.1' de "version: 1.0.1+2" no texto do pubspec.
String versaoDoPubspec(String yaml) {
  final m = RegExp(r'^version:\s*(\d+\.\d+\.\d+)\+\d+\s*$', multiLine: true).firstMatch(yaml);
  if (m == null) throw FormatException('pubspec sem "version: X.Y.Z+N"');
  return m.group(1)!;
}

/// '1.0.1' de "**Versão atual (A):** `v1.0.1` — ..." no texto do README.
String versaoDoReadme(String md) {
  final m = RegExp(r'\*\*Versão atual \(A\):\*\*\s*`v(\d+\.\d+\.\d+)').firstMatch(md);
  if (m == null) throw FormatException('README sem "**Versão atual (A):** `vX.Y.Z`"');
  return m.group(1)!;
}

void main() {
  test('README (Versão atual A) = versão do pubspec', () {
    final pub = versaoDoPubspec(File('pubspec.yaml').readAsStringSync());
    final doc = versaoDoReadme(File('../README.md').readAsStringSync());
    expect(doc, pub, reason: 'README diz v$doc mas o pubspec está em $pub — atualize o README (AGENTS.md §4)');
  });

  test('o guarda reprova README/pubspec fora do formato e versões diferentes', () {
    expect(() => versaoDoPubspec('name: x\nversion: 1.0\n'), throwsFormatException);
    expect(() => versaoDoReadme('Versão atual: 1.0.1'), throwsFormatException);
    expect(versaoDoPubspec('version: 1.0.2+3\n'), '1.0.2');
    expect(versaoDoReadme('**Versão atual (A):** `v1.0.1` — nota'), '1.0.1');
    expect(versaoDoReadme('**Versão atual (A):** `v1.0.1`') == versaoDoPubspec('version: 1.0.2+3\n'), isFalse);
  });
}
