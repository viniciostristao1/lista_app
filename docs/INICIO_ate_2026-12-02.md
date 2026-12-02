> 📦 **ARQUIVADO em 2026-12-02.** Versão antiga do `INICIO.md` (estado de 2026-09-29), fundida no
> [`AGENTS.md`](../AGENTS.md) na padronização. Só consulta histórica: partes dele estão **velhas**
> ("Fase 1 atual", abas "placeholders", release "testável v0.1.2-teste3", APK debug de 149 MB). O que vale hoje está no `AGENTS.md`.

# Lista App — INÍCIO (ler primeiro em toda tarefa)

App **Flutter** de lista de compras de supermercado. Simples, rápido, design escuro
moderno (referência visual: "ADI Predict Street" — cards arredondados, tipografia clean).
Meta: publicar na **Play Store**.

> ⚠️ Projeto isolado. Vive **só** em `/root/lista_app/`.
> NUNCA tocar em `/root/trading/`, `/root/trading_acoes/`, `/root/trading_opcoes/`.

> 📓 **Fluxo fixo:** ao fim de cada bloco significativo, atualizar
> [`APRENDIZADOS.md`](APRENDIZADOS.md) (diário técnico + lições) e dar **commit/push**.
> Ler `APRENDIZADOS.md` antes de mexer em login/build/assinatura (gotchas conhecidos).
> **⚠️ Toda melhoria visível ao usuário / release novo → UMA LINHA (resumo + data) em
> [`ATUALIZACOES.md`](ATUALIZACOES.md)** — é o "o que mudou / o que re-testar" pro usuário
> (topo = mais recente). Planos futuros → [`IDEIAS.md`](IDEIAS.md). Os três arquivos têm
> papéis distintos: técnico (`APRENDIZADOS`) · changelog do usuário (`ATUALIZACOES`) · futuro (`IDEIAS`).

## 🔁 Fluxo de mudança (harness)

Receita fixa pra transformar um pedido do usuário em release. **Seguir sempre** — evita
retrabalho e mantém o link fixo do APK funcionando.

1. **Código** — editar em `app/lib/…`. Regra do repo: **não editar estratégia/arquivo já
   aprovado**; derivar. Preferências locais (fonte, ordem de categoria) → `services/prefs.dart`
   (SharedPreferences). Modelos → `models/`. Telas → `features/<feature>/`.
2. **Conferir** — `cd app && /root/flutter/bin/flutter analyze lib/` (rodar como root avisa,
   mas funciona). **Uma vez, sem empilhar** — a VPS é fraca e compartilhada. **Não** compilar
   Android localmente (só analyze).
3. **Publicar** — `git commit` + `git push`. Push que mexe em `app/**` dispara o **CI**
   (`.github/workflows/build-apk.yml`) → compila APK arm64 + AAB na nuvem → publica no release
   rolling **`ci-latest`**. Acompanhar: `gh run watch <id> --exit-status`.
4. **Cortar release** — com o CI verde: `scripts/release.sh <versao> "<nota 1 linha>"`
   (ex.: `scripts/release.sh v0.33.0-teste38 "rótulos curtos + categoria colada"`). O script
   baixa de `ci-latest`, valida o APK (zip+assinatura v2) e cria o release com o APK de **nome
   fixo** `lista-app.apk` → o link `/releases/latest/download/lista-app.apk` passa a servir essa versão.
5. **Documentar** — 1 linha (resumo + data) no topo de [`ATUALIZACOES.md`](ATUALIZACOES.md);
   atualizar a **versão A** no `README.md` e no ESTADO ATUAL aqui; se houver gotcha técnico,
   anexar em [`APRENDIZADOS.md`](APRENDIZADOS.md).
6. **Entregar** — mandar pro usuário o **link fixo** (não um link "versão X"). O changelog vive
   no `ATUALIZACOES.md`/`README.md` que ele atualiza no navegador.

> ⚠️ **SEMPRE FECHAR O CICLO — nunca parar no meio.** Um pedido só está "pronto" quando
> **todas** as 6 etapas acima foram feitas: código → analyze → push → **CI verde** →
> **`release.sh` cortado** → **docs (ATUALIZACOES + README + INICIO) bumpados** → link entregue.
> Não escreva a linha do changelog antes de cortar a release, e não deixe a sessão acabar
> após o push sem rodar o `release.sh`. **Incidente real:** a `v0.42.0-teste47` (Espanhol,
> 16/08) foi codada, pushada e buildada com sucesso, mas o `release.sh` nunca rodou e o
> README/INICIO não foram bumpados → o link fixo ficou preso na `v0.41` por 8 dias, e o ES só
> chegou ao usuário na `v0.43` (24/08). Se precisar interromper, avise explicitamente em que
> etapa parou.

**Convenção de versão:** `vMAJOR.MINOR.PATCH-testeN` (N = contador de teste sequencial).
Toda mudança visível ganha um `MINOR` novo. `B` (fallback testado) **nunca** é sobrescrita.

**Cota de artefato (Actions) NÃO se usa** — foi abandonada (estourou 500 MB); tudo vai por
release (assets não contam cota). Ver `APRENDIZADOS.md`.

## ⭐ ESTADO ATUAL (2026-09-29) — ler primeiro pós-/clear

**O app está COMPLETO e funcional** (em Português). Fase atual = **LANÇAMENTO na Play Store — envio em andamento (teste fechado)**.

> **2026-09-29 · `v1.0.1` (versionCode 2):** primeiro envio ao Play Console barrou na declaração
> de *alarme exato*. Como o app é lista de compras (não despertador/agenda), a `USE_EXACT_ALARM`
> não se qualifica → removidas as DUAS permissões (`SCHEDULE/USE_EXACT_ALARM`) do manifesto e o
> agendamento de lembretes trocado p/ `inexactAllowWhileIdle` (some a declaração e o risco de
> reprovação; lembretes podem atrasar minutos). **AAB p/ upload:** link fixo
> `releases/latest/download/lista-app.aab`. ⚠️ **Próximo risco provável:** a permissão
> `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` também é sensível — pode pedir declaração/reprovar; avaliar
> remover (feature "pedir ignorar bateria") se o Google reclamar.

**O que existe e funciona:**
- 3 abas completas: **Listas** (compra atual, busca no catálogo, economia, quantidade,
  fixar, filtro/exportar), **Itens** (catálogo + comparador de preço por mercado +
  frescor/data + calculadora), **Pedidos** (histórico separado por mercado + filtro
  ano/mês + resumo do mês + desfazer/excluir pedido).
- **Login Google NATIVO** (`google_sign_in`, desde `v0.9.1`) funcionando. Firebase `lista-app-e08e2`.
  *(o fluxo antigo por browser `signInWithProvider` está descrito lá embaixo como HISTÓRICO.)*
- **Ícone/logo:** carrinho + lupa com "$", âmbar degradê (extraído do desenho do usuário). Fonte em `design/`.
- Distribuição de teste: **releases no GitHub** (APK arm64). **Duas versões:**
  **B = `v0.13.0-teste16`** (commit `05b09b6`) — **testada pelo usuário ✅**, fallback seguro;
  **A = `v0.44.0-teste49`** — candidata a lançamento (**"Save List"** = nome novo + **logo no título** da aba Listas ·
  **Nota rápida/recados** — botão 📝 entre ⚙️ e compartilhar, caixinha que cresce + barra Copiar/Limpar/Fechar/To-do,
  o To-do vira uma **checklist por linha** (enter cria item via `onEditingComplete`, backspace-em-vazio junta linhas),
  marcado por linha salvo em SharedPreferences via `notaRapidaProvider` (`feitos: List<bool>`) ·
  app **abre no mercado favorito ⭐** e ordem dos filtros = ⭐ → Todos → Sem mercado → demais ·
  estilo Flat + mercado dedicado +
  até **8 mercados** com **⭐ principal** + filtro **"Sem mercado"** + categoria
  **Utilidades** + botão **"Categorias"** p/ reordenar + **⚙️ Configurações (Tema + Idioma + fonte)** + **12 cores** de mercado +
  preço em **"$"** bem estreito que revela **preço ou nome do mercado** ao toque + **"Por unidade"**
  na calculadora + botões da aba Itens alinhados com a busca + **i18n PT/EN/ES** + **4 temas**). Histórico em [`ATUALIZACOES.md`](ATUALIZACOES.md).

  > **i18n (desde v0.37):** textos do app em `app/lib/l10n/strings.dart` (`AppStrings`, campo `en`).
  > Providers em `services/prefs.dart`: `idiomaEnProvider` + `stringsProvider`. Nas telas:
  > `final t = ref.watch(stringsProvider)` e `t.xxx`. **Texto de UI novo → chave PT+EN no catálogo.**
  >
  > **Temas (desde v0.39):** cores em `app/lib/theme/palette.dart` (`Palette` + enum `Tema` + 4 paletas).
  > `AppColors` deixou de ser `const` — agora são getters da `AppColors.palette` ativa (por isso o app
  > tem MUITO menos `const` nas telas). `temaProvider` (persistido) em prefs; `main.dart` seta
  > `AppColors.palette` no build e usa `KeyedSubtree(ValueKey(tema))` p/ repintar ao trocar. **Cor nova de
  > UI → adicionar campo na `Palette` (todas as paletas) + getter em `AppColors`, nunca `Color(0x..)` solto.**
- **Link fixo do APK (sempre a última):**
  `https://github.com/viniciostristao1/lista_app/releases/latest/download/lista-app.apk`
  — o usuário guarda esse link; cada release novo já responde nele (ver `README.md` + fluxo abaixo).
  ⚠️ **Repo é PRIVADO** → o download só funciona **logado no GitHub** (curl anônimo dá 404; não é
  bug). Plano B: página `…/releases/latest`. Se um dia quiser download sem login/compartilhável,
  aí sim avaliar tornar o repo público (decisão do usuário — não há segredo no repo, só nos secrets).
  ⚠️ NÃO subir o `playstore-pacote-1` antigo.

**Lançamento — onde paramos (2026-09-16):**
- Conta de desenvolvedor Google Play **paga + APROVADA** (verificação de identidade OK). ✅
- **Pacote de material PRONTO e ATUALIZADO p/ "Save List"** (tudo colável em `LANCAMENTO.md`):
  - **AAB** = `ci-latest/app-release.aab` (v0.44 / `1.0.0+1`, assinado c/ upload key,
    entregue ao usuário como `SaveList-v1.0.0.aab`). ✅
  - **Ícone 512** + **feature graphic 1024×500** em `store/`. ✅
  - **Política de privacidade** + **Termos de uso** no ar, já com nome "Save List":
    …/lista-privacidade/ e …/lista-privacidade/termos.html. ✅
  - Textos da ficha (nome `Save List: lista de compras`, descrições), **Data Safety** e
    **classificação de conteúdo** = respostas prontas em `LANCAMENTO.md`. ✅
  - **Keystore de upload** entregue ao usuário como backup (SHA-1 `FB:02:95:…:C0:F0`,
    senha no `key.properties`; existe local em `app/android/app/upload-keystore.jks`). ✅
  - **Screenshots NOVOS (16/09)** em `store/screenshots/` (01-listas, 02-comparador,
    03-precos-por-mercado, 04-pedidos), formatados p/ loja (1,98:1, RGB); crus em
    `store/screenshots/originais/` p/ artes caprichadas futuras. ✅
- **Decisão:** lançar em **PT agora**; EN/ES (já no app) como fichas traduzidas depois.
- **Monetização:** grátis, sem anúncios (decisão do usuário).

**O que falta (Marco ② — só o usuário faz, logado no Play Console; roteiro em `LANCAMENTO.md`):**
1. Criar o app no Console + colar a ficha + subir AAB, gráficos e **screenshots novos**.
2. App content: política/termos, Data Safety, classificação, público-alvo.
3. **Teste fechado: ≥12 testadores por 14 dias seguidos** (regra p/ conta nova) → só então
   libera "Solicitar acesso à produção". 4. Produção (subir AAB + notas → revisão).

**Ideias & planos futuros → [`IDEIAS.md`](IDEIAS.md)** (fila pós-lançamento, datada e com
status). Hoje lá: **mercado dedicado a um item** (Q1+Q2, `[EM DISCUSSÃO]` — formato a
travar), **alternativas de login/recuperação** (Q3: hoje Google-only, sem senha por
design), i18n (inglês), monetização, molduras nos screenshots, rede social + preços por bairro.

**Dados do usuário ficam na NUVEM (Firebase), ligados ao login** — trocar do APK do
GitHub para a versão da Play Store NÃO perde nada (loga e tudo volta).

## O que o app faz (MVP)
Três abas:
- **📋 Listas** — cria listas, adiciona itens (autocomplete do histórico), marca como
  comprado, total ao vivo. No topo: **legenda dos mercados** (cor→nome); tocar abre o
  editor **"Meus mercados"** (nome + cor, até **8 mercados**, com **⭐ principal**).
- **🏷️ Itens** — catálogo pessoal: cada produto com o **preço em cada mercado**
  (comparador entre mercados) + evolução do preço no tempo.
- **📊 Pedidos** — histórico de compras finalizadas + **resumo do mês** (gasto,
  top itens, evolução de preço).

## Princípios (não violar)
1. **Sem catálogo pronto** — o catálogo nasce vazio e cresce com o que o usuário digita.
2. **Sem dependência externa** — nada de scraping/API de mercado. 100% dados do usuário.
3. **Cadastro leve** — nome obrigatório; preço/mercado/categoria opcionais.
4. **Privacidade** — cada usuário vê só os seus dados.
5. **Simples** — mais rápido que abrir o WhatsApp e digitar.

## Técnico
- Flutter (Android primeiro, iOS depois)
- Firebase: Firestore (dados + sync offline) + Auth (login Google)
- Estado: **Riverpod**
- Arquitetura: feature-based (`lib/features/<feature>/`)
- **Build de release: na nuvem (GitHub Actions)** — a VPS é fraca p/ compilar Android.

## Firestore (modelo)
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

## Fases
- **Fase 1 (atual):** lista pessoal + preço manual + 3 mercados + total ao vivo +
  login Google + sync + design escuro.
- **Fase 2:** histórico, comparador, resumo mensal, templates.
- **Fase 3:** compartilhar lista (família).
- **Fase 4:** preços anônimos por bairro.

## Como VER/testar (leigo em apps)
1. **Maquete HTML** — visual clicável (só design, não é o app).
2. **Flutter web** — o app real como página, p/ iterar telas.
3. **APK no Android** — construído na nuvem, instalado no celular. É o que vai pra loja.

## Ambiente
VPS: 1 vCPU, 3.8 GB RAM (sem swap), ~34 GB livres. OK p/ codar; build de release
sai na nuvem. Flutter **3.44.7** / Dart **3.12.2** em `/root/flutter`.

## Estado do Firebase (conectado em 2026-07-24)
- Projeto: **lista-app-e08e2** (dono: viniciostristao@gmail.com).
- App Android registrado: pacote **com.vinyapps.lista_app**.
- **Auth Google** ativado. **Firestore** criado em `southamerica-east1` (modo produção).
- Config LOCAL, fora do Git: `app/android/app/google-services.json` +
  `app/lib/firebase_options.dart` (**só Android** por ora; Web quando formos ao preview).
- Plugin `com.google.gms.google-services` no Gradle; `minSdk >= 23`.
- ⚠️ `firebase login --no-localhost` está **bugado** ("Unable to verify client") →
  configuramos via **console manual**, não via flutterfire CLI. Deploy de regras =
  colar `firestore.rules` na aba **Regras** do console. Se precisar de CLI no futuro:
  usar service account.

### Login Google — FUNCIONANDO (resolvido 2026-07-25)
Método: `FirebaseAuth.signInWithProvider(GoogleAuthProvider())` (fluxo browser, sem
google_sign_in nativo). 3 causas que travaram o login (todas resolvidas):
1. **Auth não estava provisionada** — apesar do "liguei o Google" inicial, o provedor
   não salvou. Sintoma: `CONFIGURATION_NOT_FOUND`. Fix: Authentication → Get Started →
   Google → Ativar + **e-mail de suporte** → Salvar. **Verificar daqui** (sem app):
   `curl -X POST 'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=<APIKEY>'`
   → `CONFIGURATION_NOT_FOUND` = não provisionada; `ADMIN_ONLY_OPERATION` = OK.
2. **cert-hash** (`invalid-cert-hash`) — o app precisa ser assinado com um keystore cujo
   **SHA-1 esteja registrado** no Firebase (Configs do app Android → impressões SHA).
   SHA-1 da chave de upload: `FB:02:95:85:16:45:D3:05:16:BA:58:08:38:EB:FD:2F:9E:23:C0:F0`.
   Conferir assinatura de um APK: `apksigner verify --print-certs <apk>`.
3. **Assinatura instável do CI** — resolvido com keystore fixo (secrets), acima.
Release atual testável: **v0.1.2-teste3**. `google-services.json` ainda com oauth_client
vazio (não importa p/ signInWithProvider; atualizar só se migrar p/ google_sign_in nativo).

## Estado do build / CI (APK funcionando desde 2026-07-24)
- **Fase 1 = FUNCIONAL e testável.** Aba Listas completa (criar/abrir listas,
  add item c/ autocomplete, marcar, total ao vivo, editor de mercados, finalizar).
  Abas Itens/Pedidos = placeholders (são a Fase 2).
- **CI:** `.github/workflows/build-apk.yml` gera `app-debug.apk` na nuvem. Config do
  Firebase injetada via **secrets** `GOOGLE_SERVICES_JSON` + `FIREBASE_OPTIONS_DART`
  (base64), porque os arquivos são gitignored.
- ⚠️ Push de workflow exigiu escopo **`workflow`** no token gh (adicionado via
  `gh auth refresh -s workflow`, device flow).
- **Cortar um APK de teste:** ver a receita completa em **"🔁 Fluxo de mudança (harness)"** no
  topo deste arquivo. Resumo: push em `app/**` → CI builda arm64 + AAB → publica no **release
  rolling `ci-latest`** (artefato do Actions foi abandonado: a cota estourou; ver `APRENDIZADOS`)
  → `scripts/release.sh <tag> "<nota>"` cria o release com o APK de nome fixo `lista-app.apk`.
- **Login em runtime:** `signInWithProvider` (browser). Ainda **sem SHA-1** — trocar
  pelo google_sign_in nativo + SHA-1 ao preparar o release assinado pro Play Store.
- APK debug é grande (~149 MB, todas as ABIs). Release final será bem menor.
- Só Android no Firebase → preview web exige registrar um app Web depois.
