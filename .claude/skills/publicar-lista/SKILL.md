---
name: publicar-lista
description: Publica uma versão nova do Save List (/root/lista_app) fechando o ciclo inteiro — analyze + testes, versão no pubspec (+N maior), push, CI verde, scripts/release.sh (release com APK de nome fixo), docs (ATUALIZACOES + README + AGENTS §7) e entrega do link FIXO do APK. Usar ao terminar uma melhoria/bugfix aprovada ("publica", "manda o APK", "solta a versão", "pode executar") ou quando o ciclo do AGENTS §4 chegar na entrega. Não usar para mudança só de documentação (commit + push, sem versão) nem para subir na Play Store (upload é manual do usuário) nem para compilar Android local (só CI).
---

# Publicar versão — Save List

Fonte da verdade: `AGENTS.md` §1, §3 e §4, `PROTOCOLO_VPS.md` e `scripts/release.sh`. Se divergir do AGENTS, vale o AGENTS (e conserte esta skill).

## Portão
- O usuário **já autorizou fechar o ciclo sem perguntar** (reconfirmado em 2026-12-02): **nunca parar no meio** — se precisar interromper, diga em que
  etapa parou. Segurar só se ele pediu para esperar.
- Só documentação/skills? → commit + push, **sem** versão e sem `release.sh` (o CI nem builda: `paths: app/**`).
- **Nunca** `flutter build` local; **nunca** publicar na Play Store (o upload do AAB é do usuário).
- O working tree pode ter arquivos de outra sessão (ex.: `PLANO_IMPORTAR_PRECOS.md`, `IDEIAS.md`): **não** incluir no seu commit.

## Passos
1. **Pré-voo:** `cd /root/lista_app && git pull`; `git status --short` — só o que deve entrar; segredo (`google-services.json`, `firebase_options.dart`,
   `key.properties`, `*.jks`) no status = **parar**. Última versão: `gh release list -L 3` e `grep '^version:' app/pubspec.yaml`.
2. **Verificar** ([`PROTOCOLO_VPS.md`](../../../PROTOCOLO_VPS.md): `free -h`, um por vez), em `app/`:
   `/root/flutter/bin/flutter analyze lib/ test/` ("No issues found!") e `/root/flutter/bin/flutter test -j 1`.
3. **Versão:** `app/pubspec.yaml` → `version: X.Y.Z+N` (`+N` = `versionCode`, **sempre maior**; mudança visível = minor novo; correção = patch).
4. **Push:** `git add <só o que é seu> && git commit -m "…" && git push` (com a linha de atribuição do Claude). O CI compila APK+AAB e publica em `ci-latest`.
   `gh run list --repo viniciostristao1/lista_app --branch main --limit 1` → `gh run watch <id> --exit-status`. CI vermelho → `gh run view <id> --log-failed`, corrigir, nova versão.
5. **Cortar a release** (só com o CI verde): `scripts/release.sh vX.Y.Z "<nota de 1 linha>"`. O script valida o APK (zip + assinatura v2) e cria o release com os 4 assets.
6. **Docs (só depois de cortar a release):** 1 linha no topo de `ATUALIZACOES.md` (o que mudou / o que re-testar) · "Versão atual (A)" no `README.md`
   (`app/test/versao_doc_test.dart` trava a igualdade com o `pubspec`) · `AGENTS.md` §7 (versão, testes, commit sem versão) · gotcha técnico em `APRENDIZADOS.md`.
   Commit + push só de docs (não dispara build).

## Conferência
```bash
gh release view vX.Y.Z --repo viniciostristao1/lista_app --json tagName,assets --jq '.tagName, [.assets[].name]'
```
Os 4 assets (`lista-app-<num>-arm64.apk`, `lista-app-<num>.aab`, `lista-app.apk`, `lista-app.aab`). O repositório é **público** (conferido em 2026-12-02): testar o link fixo com `curl -sIL -o /dev/null -w '%{http_code}'` → 200 (se um dia
voltar a ser privado, o `curl` anônimo dá 404 e não é bug). `git status -sb` sincronizado; nada de `flutter`/`dart` rodando.

## Entrega
Mensagem ao usuário: versão, o link **FIXO** `https://github.com/viniciostristao1/lista_app/releases/latest/download/lista-app.apk` (nunca "versão X";
plano B: `…/releases/latest`), o **commit** e o link do **run** do Actions, e 1–3 itens do que re-testar. Se for para a Play: o link do AAB
`…/releases/latest/download/lista-app.aab` e lembrar que o `versionCode` precisa ser maior que o último enviado.

## Nunca
- Parar depois do push sem rodar o `release.sh` (incidente real: v0.42, link preso na v0.41 por 8 dias).
- Escrever a linha do changelog antes de cortar a release; mandar o link `ci-latest` como se fosse o do usuário.
- Sobrescrever a versão B (`v0.13.0-teste16`); subir o `playstore-pacote-1` antigo; usar o artefato do Actions (cota estourada).
- Mexer em `PLANO_IMPORTAR_PRECOS.md`/`IDEIAS.md` de outra sessão sem o usuário decidir.
