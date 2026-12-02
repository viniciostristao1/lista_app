# CLAUDE.md — Save List (lista_app)

Carregado automaticamente em toda sessão do Claude Code neste repo. Curto de propósito: as regras vivem em `AGENTS.md`
(não duplique aqui).

1. **Ler o `AGENTS.md` inteiro (§0 a §8) antes de agir** — único arquivo de entrada (regras, fluxo de release §4, estado atual §7).
2. **Ao abrir a sessão:** `git pull` e o topo do `APRENDIZADOS.md` (ler antes de mexer em login/build/assinatura).
3. **Use a skill do projeto** (`.claude/skills/`): `publicar-lista`.
4. **SEMPRE fechar o ciclo, sem perguntar:** push → CI verde → `scripts/release.sh` → docs → link FIXO. Nunca parar no meio.
5. **Verificação = `PROTOCOLO_VPS.md`:** `analyze lib/ test/` + `test -j 1`, um por vez; Android **só na nuvem** (CI).
6. Não há `versao.dart`: a versão é o `pubspec` (+N sempre maior) e o README tem que dizer o mesmo (`versao_doc_test`).
7. Sem segredo no git (`google-services.json`, `firebase_options.dart`, `key.properties`, `*.jks`); uma IA não publica na Play Store.
