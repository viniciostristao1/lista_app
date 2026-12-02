# AGENTS.md — Save List (lista_app) — porta de entrada: regras + estado + referência

**Este é o ÚNICO arquivo de entrada do projeto** (o antigo `INICIO.md` foi fundido aqui em 2026-12-02; o texto antigo
está em [`docs/INICIO_ate_2026-12-02.md`](docs/INICIO_ate_2026-12-02.md), só consulta — entradas do `APRENDIZADOS.md` e do
`IDEIAS.md` que citam `INICIO.md` falam deste arquivo). O `CLAUDE.md` da raiz só aponta para cá.

App **Flutter** de lista de compras de supermercado com comparador de preço por mercado (nome visível "Save List"; pasta/repo
`lista_app`). Meta: Play Store. Mapa deste arquivo: §0 ordem de leitura · §1 regras de ouro · §2 convenções · §3 verificação ·
§4 versão/release · §5 Definition of Done · §6 canal externo · **§7 estado atual** · **§8 o app (referência)**.

## 0. Ordem de leitura (sempre)
1. **Este `AGENTS.md` inteiro** (§0–§8) — regras, estado atual (§7) e o que é o app (§8).
2. `git pull` e o topo do [`APRENDIZADOS.md`](APRENDIZADOS.md) (diário técnico + gotchas de login/build/assinatura — **ler
   antes de mexer nesses**).
3. [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) — antes de rodar `analyze`/`test`: a VPS é fraca, um comando por vez, Android só na nuvem.
4. [`.claude/skills/`](.claude/skills/) — **ler a descrição da skill antes de agir** (tabela abaixo).
5. Conforme o assunto: [`ATUALIZACOES.md`](ATUALIZACOES.md) (changelog do usuário), [`IDEIAS.md`](IDEIAS.md) (futuro),
   [`LANCAMENTO.md`](LANCAMENTO.md) (Play Store), [`README.md`](README.md) (cartão do usuário: link fixo e versão A).

**Papéis dos docs:** `AGENTS.md` (regras + estado + referência) · `APRENDIZADOS` (técnico/gotchas) · `ATUALIZACOES` (changelog
do usuário: o que mudou / o que re-testar, 1 linha + data, topo = mais recente) · `IDEIAS` (futuro, com status) · `LANCAMENTO`
(pacote da Play Store) · `README` (usuário: link fixo + versão A) · `PROTOCOLO_VPS` (como rodar na VPS).

**Skills do projeto** (use-as — não refaça à mão; se uma skill divergir deste arquivo, **vale este arquivo** e a skill deve ser
corrigida na hora; a fonte fica no repo e `/root/.claude/skills/` aponta para ela por atalho):

| Skill | Por que existe | Quando usar | Como operar (resumo) | Fonte da verdade |
|---|---|---|---|---|
| [`publicar-lista`](.claude/skills/publicar-lista/SKILL.md) | Ordem fixa e já houve incidente: a v0.42 foi buildada mas o `release.sh` nunca rodou → link preso 8 dias | Mudança no app pronta ("publica", "manda o APK", "solta a versão") | 1) analyze 2) versão no `pubspec` 3) push → CI verde 4) `scripts/release.sh` 5) docs (ATUALIZACOES + README + §7) 6) link fixo | §4, `scripts/release.sh` |

## 1. Regras de ouro (NÃO violar)
- **Projeto isolado** em `/root/lista_app/`. **Nunca** tocar em `/root/trading*` (inclui `trading_acoes`, `trading_opcoes`) nem em outro app.
- **SEMPRE fechar o ciclo, sem perguntar** (autorizado pelo usuário, reconfirmado em 2026-12-02): código → analyze → push → **CI
  verde** → **`release.sh` cortado** → docs bumpados → link entregue. **Nunca parar no meio**; se precisar interromper, avisar em
  que etapa parou. Só segurar se o usuário pediu para esperar. **Uma IA não publica na Play Store** (o upload do AAB é manual do usuário).
- **VPS fraca:** sem sub-agentes; `analyze`/`test` um de cada vez conforme o [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md); **Android só na
  nuvem (CI)** — nunca `flutter build apk`/`appbundle` aqui.
- **Sem segredo no git:** `google-services.json`, `firebase_options.dart`, `key.properties`, `*.jks` são gitignorados (o CI os
  restaura de *secrets*). Repo **PRIVADO** (só o repo `lista-privacidade`, da política, é público de propósito). Mesmo assim, sem
  dados pessoais em texto novo.
- **Versão `B` (fallback testado, `v0.13.0-teste16`) nunca é sobrescrita**; o link fixo é sempre o da última (`A`).
- **Não subir o `playstore-pacote-1` antigo.**
- **Não editar estratégia/arquivo já aprovado — derivar.**
- **Link ao usuário = o fixo** (nunca "versão X"): ver §4. **Documentar:** 1 linha em `ATUALIZACOES.md` por mudança visível.
- **Usar a skill** da tabela do §0.

## 2. Convenções de código
- **Flutter/Dart** em `app/`, **Riverpod**, arquitetura por feature (`lib/features/<feature>/`); modelos em `models/`, serviços/repositórios em
  `services/`, preferências locais (fonte, ordem de categoria, tema, idioma) em `services/prefs.dart` (SharedPreferences).
- **i18n PT/EN/ES:** texto de UI em `lib/l10n/strings.dart` (`AppStrings`); nas telas `final t = ref.watch(stringsProvider)` e `t.xxx`.
  **Texto de UI novo → chave no catálogo** (PT + EN; ES como o resto do catálogo), nunca string solta.
- **Cores só via `AppColors`:** `theme/palette.dart` (`Palette` + enum `Tema` + 4 paletas); `AppColors` são getters da paleta ativa (por isso as telas
  têm pouco `const`). **Cor nova → campo na `Palette` (todas as paletas) + getter em `AppColors`, nunca `Color(0x..)` solto.** `main.dart` usa
  `KeyedSubtree(ValueKey(tema))` para repintar ao trocar o tema.
- **Firestore:** tudo sob `users/{uid}` (regra: só o dono lê/grava — `firestore.rules`); acesso por `services/*_repository.dart` e `firestore_refs.dart`.
- **Lembretes:** agendamento `inexactAllowWhileIdle` (sem `USE_EXACT_ALARM`/`SCHEDULE_EXACT_ALARM` — foram removidas na v1.0.1 para a Play).
  Risco aberto: `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` também é sensível (ver §7).

## 3. Verificação local (obrigatória — ver [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md))
Um de cada vez:
```bash
free -h                                                   # ~2 GB livres antes de começar
cd /root/lista_app/app
/root/flutter/bin/flutter analyze lib/ test/              # esperado: "No issues found!"
/root/flutter/bin/flutter test -j 1                       # suíte inteira (rápida: poucos testes)
```
- Rodar como root avisa, mas funciona. **Uma vez, sem empilhar.** Não compilar Android localmente.
- O CI (`.github/workflows/build-apk.yml`) **só compila** (APK por ABI + AAB) — **não roda analyze nem testes**; a verificação é a daqui.
- Falta de memória/OOM: **parar e relatar**, não tentar de novo.

## 4. Fluxo de versão/release
- **Versão:** `app/pubspec.yaml` (`X.Y.Z+N`); `+N` = `versionCode` — **sempre maior** (a Play exige). Não há `versao.dart` (o app não mostra a versão).
  Toda mudança visível ganha um `MINOR` novo; correção = patch. Convenção das tags: `vX.Y.Z` (antes de 1.0: `vX.Y.Z-testeN`).
- **README e `pubspec` com a mesma versão:** `app/test/versao_doc_test.dart` compara a "Versão atual (A)" do `README.md` com o `pubspec`.
- **Ordem** (skill `publicar-lista`): 1) editar `app/lib/…` 2) `analyze lib/ test/` + `test -j 1` 3) bump no `pubspec` 4) `git commit` + `git push`
  (push em `app/**` dispara o CI → APK arm64 + AAB → release rolling **`ci-latest`**; acompanhar `gh run watch <id> --exit-status`) 5) com o CI
  verde: **`scripts/release.sh <versao> "<nota de 1 linha>"`** — baixa de `ci-latest`, valida o APK (zip + assinatura v2) e cria o release com 4 assets
  (`lista-app-<num>-arm64.apk`, `lista-app-<num>.aab`, e os de **nome fixo** `lista-app.apk`/`lista-app.aab`) 6) docs: linha no topo de
  `ATUALIZACOES.md`, "Versão atual (A)" no `README.md`, **§7 deste arquivo**; gotcha técnico → `APRENDIZADOS.md` 7) entregar.
  **Não escrever a linha do changelog antes de cortar a release.**
- **Entrega ao usuário = link FIXO** (o APK de nome fixo da última release):
  `https://github.com/viniciostristao1/lista_app/releases/latest/download/lista-app.apk` (AAB p/ Play: `…/latest/download/lista-app.aab`).
  ⚠️ Repo **privado** → o download só funciona **logado no GitHub** (curl anônimo dá 404; não é bug); plano B: `…/releases/latest`.
  O link `ci-latest` (`…/releases/download/ci-latest/app-arm64-v8a-release.apk`) é só o build intermediário do CI — **não** é o link do usuário.
  Informar também o commit e o link do run do Actions.
- **Cota de artefato do Actions NÃO se usa** (estourou 500 MB): tudo vai por release (assets não contam cota).
- **Play Store:** o CI já compila o AAB a cada push (`ci-latest/app-release.aab`); o upload no Console é **manual do usuário** (cada upload exige
  `versionCode` maior). Pacote de loja em `LANCAMENTO.md`.

## 5. Definition of Done (checklist)
- [ ] Pedido atendido; mudança grande de layout foi mostrada antes.
- [ ] `analyze lib/ test/` sem problema; `test -j 1` verde (§3).
- [ ] `pubspec` com `+N` maior; push feito; **CI verde**; **`release.sh` cortado**; asset `lista-app.apk` no release.
- [ ] `ATUALIZACOES.md` (1 linha) + `README.md` (versão A, o teste `versao_doc_test` verde) + **§7 deste arquivo** atualizados; gotcha em `APRENDIZADOS.md`.
- [ ] Link FIXO entregue ao usuário (+ commit e run).
- [ ] Nenhum segredo no diff (`google-services.json`, `firebase_options.dart`, `key.properties`, `*.jks` fora do git).
- [ ] `git status` limpo (exceto arquivos de outra pessoa que você não tocou); nada de `flutter`/`dart` rodando.

## 6. Canal externo / ponte
**Não se aplica.** O projeto não usa ponte com a Muse nem outro canal; a "memória" entre sessões é o `git log` + `APRENDIZADOS.md`.

## 7. Estado atual (atualizar a cada versão — item do §5)
_Só fatos conferidos._
- **Data:** 2026-12-02.
- **Versão publicada:** v1.0.1 (`pubspec` 1.0.1+2 = README "Versão atual (A)" = Release *latest*, conferido). Fallback B = `v0.13.0-teste16`.
- **Commit sem versão:** `0c0a81d` (19/11/2026, "modo Mostrar preços + config sem frases de apoio") é **posterior** à v1.0.1: está no `ci-latest`, mas **não tem
  versão nem Release** e o `pubspec` segue em 1.0.1+2. Decidir com o usuário se vira v1.1.0 (cortar com a skill `publicar-lista`).
- **Testes:** 3 (`widget_test.dart` + 2 do `versao_doc_test.dart`), `analyze lib/ test/` = "No issues found!" (2026-12-02). O CI não roda testes.
- **Fase:** **Play Store — envio em andamento (teste fechado)** em 2026-09-29, último registro; **não conferi** o estado atual no Console. Teste fechado: ≥12
  testadores por 14 dias seguidos (regra de conta nova) → só então libera "Solicitar acesso à produção"; roteiro em `LANCAMENTO.md`.
- **Riscos abertos:** permissão `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` pode pedir declaração/reprovar (avaliar remover a feature "pedir ignorar bateria"
  se o Google reclamar); o CI não roda analyze/test (mudar o workflow é decisão do usuário).
- **Arquivos soltos de outra sessão (não são meus):** `PLANO_IMPORTAR_PRECOS.md` (ABORTADO em 2026-09-22 — fonte não cobre Lajeado) e uma seção nova em
  `IDEIAS.md` seguem **sem commit**; não tocar sem o usuário decidir.
- **Pendências e ideias:** [`IDEIAS.md`](IDEIAS.md) (fila pós-lançamento, com status).

## 8. O app — referência
### 8.1 O que o app faz
Três abas:
- **📋 Listas** — cria listas, adiciona itens (autocomplete do histórico), marca como
  comprado, total ao vivo. No topo: **legenda dos mercados** (cor→nome); tocar abre o
  editor **"Meus mercados"** (nome + cor, até **8 mercados**, com **⭐ principal**).
- **🏷️ Itens** — catálogo pessoal: cada produto com o **preço em cada mercado**
  (comparador entre mercados) + evolução do preço no tempo.
- **📊 Pedidos** — histórico de compras finalizadas + **resumo do mês** (gasto,
  top itens, evolução de preço).

### 8.2 Princípios (não violar)
1. **Sem catálogo pronto** — o catálogo nasce vazio e cresce com o que o usuário digita.
2. **Sem dependência externa** — nada de scraping/API de mercado. 100% dados do usuário.
3. **Cadastro leve** — nome obrigatório; preço/mercado/categoria opcionais.
4. **Privacidade** — cada usuário vê só os seus dados.
5. **Simples** — mais rápido que abrir o WhatsApp e digitar.

### 8.3 Técnico
- Flutter (Android primeiro, iOS depois), **Flutter 3.44.7 / Dart 3.12.2** em `/root/flutter`; Firebase (Firestore + Auth Google); Riverpod; `minSdk` ≥ 23
  (`maxOf(flutter.minSdkVersion, 23)`); `applicationId = com.vinyapps.lista_app`; **login Google nativo** (`google_sign_in`, desde v0.9.1).
- **Dados do usuário ficam na NUVEM (Firebase), ligados ao login** — trocar do APK do GitHub para a versão da Play **não perde nada** (loga e tudo volta).
- **Estrutura:** `app/lib/` = `features/` (auth, home, itens, lembretes, listas, pedidos) · `models/` · `services/` · `theme/` · `l10n/` · `widgets/` · `util/`;
  `design/` = logos-fonte; `store/` = ícone/gráficos/screenshots da loja; `scripts/release.sh`; `.github/workflows/build-apk.yml`; `firestore.rules`.
- **Ambiente:** VPS 1 vCPU, 3,8 GB RAM, sem tela; build de release só na nuvem.

### 8.4 Firestore (modelo)
Tudo aninhado sob o usuário (regra de segurança: `users/{uid}` só pro dono):
- `users/{uid}` — perfil
- `users/{uid}/mercados/{id}` — mercados (máx 8): `nome, cor, preferencia`
- `users/{uid}/produtos/{id}` — catálogo pessoal (vira sugestão): `nome, nomeLower,
  categoria, ultimoPreco, ultimoMercadoId, vezesComprado`
- `users/{uid}/listas/{id}` — `nome, status(ativa|finalizada), createdAt,
  finalizadaAt, mercadoPredominanteId, totalGasto, qtdItens`
- `users/{uid}/listas/{id}/itens/{id}` — `produtoId?, nome, categoria, quantidade,
  preco?, mercadoId?, comprado`
- `users/{uid}/precos/{id}` — observações p/ gráfico/comparador: `produtoId, nome,
  preco, mercadoId, data, listaId`
- Também existem no código as coleções `lembretes` e `backups` (campos: ver `models/lembrete.dart` e `services/backup_service.dart`).

### 8.5 Firebase / login / CI (resumo)
- Projeto Firebase **`lista-app-e08e2`**; app Android `com.vinyapps.lista_app`; Auth Google ativado; Firestore em `southamerica-east1` (modo produção).
  Config **local, fora do git**: `app/android/app/google-services.json` + `app/lib/firebase_options.dart` (só Android). Deploy de regras = colar
  `firestore.rules` na aba **Regras** do console (o `firebase login --no-localhost` está bugado; se precisar de CLI, usar *service account*).
- **Login:** o app precisa ser assinado com keystore cujo **SHA-1 esteja no Firebase** (chave de upload: `FB:02:95:85:16:45:D3:05:16:BA:58:08:38:EB:FD:2F:9E:23:C0:F0`);
  conferir um APK: `apksigner verify --print-certs <apk>`. Keystore de upload: `app/android/app/upload-keystore.jks` (gitignorado; **backup já entregue ao
  usuário**; senha no `key.properties`). Sintomas e causas históricas (`CONFIGURATION_NOT_FOUND`, `invalid-cert-hash`, assinatura instável do CI) → `APRENDIZADOS.md`.
- **CI:** `build-apk.yml` (push em `app/**`) restaura o Firebase dos *secrets* `GOOGLE_SERVICES_JSON` + `FIREBASE_OPTIONS_DART` (base64) e a assinatura,
  compila APK por ABI + AAB e publica no release rolling `ci-latest`. Push de workflow exige escopo `workflow` no token do `gh`.
