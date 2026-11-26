# Página do Colorbitz na Google Play

Textos e imagens para copiar no Play Console (*Presença na loja → Página principal da loja*).
As imagens desta pasta são geradas por `tools/store_assets.gd` (telas reais do jogo).

| Campo | Limite | Arquivo / texto |
|---|---|---|
| Ícone | 512×512 | `assets/icon/play_store_512.png` |
| Gráfico de recursos | 1024×500 | `store/<idioma>/feature_graphic.png` |
| Capturas de celular | 2 a 8, 9:16 | `store/<idioma>/screenshot_1.png` … `screenshot_8.png` (1080×1920) |
| Nome do app | 30 caracteres | Colorbitz |
| Categoria | — | Jogo → Quebra-cabeça (Puzzle) |
| Política de privacidade | URL | https://github.com/matheusmontagner8/colorbitz/blob/main/PRIVACY.md |

## Português (pt-BR) — idioma padrão

**Descrição curta** (máx. 80):

> Estoure grupos de blocos neon, vença chefes e encare o modo infinito!

**Descrição completa** (máx. 4000):

```
Colorbitz é um quebra-cabeça neon de estourar blocos: toque em grupos de 2 ou mais blocos da mesma cor e veja o tabuleiro desabar. Quanto maior o grupo, mais pontos — e um grupo bem grande vira uma BOMBA!

★ 60 FASES COM DESAFIOS DIFERENTES
Alcance a meta de pontos, estoure blocos de uma cor, limpe o tabuleiro ou leve as joias até o fundo. Pedras, gelo, coringas e tabuleiros com formatos diferentes aparecem aos poucos, e cada novidade é explicada com um cartão simples.

★ MODO INFINITO
Terminou a campanha? As fases continuam para sempre, com fases chefe a cada 10, patentes de Bronze a Neon, baú de estrelas e sequência de vitórias com prêmios.

★ PODERES
Use o Martelo para destruir qualquer bloco e a Troca para trocar dois blocos de lugar — sem gastar jogada. Ganhe mais em conquistas, chefes, baús e na fase diária.

★ TODO DIA TEM NOVIDADE
Uma fase diária nova, igual para todos, e recompensa por voltar 7 dias seguidos. São 16 conquistas para liberar.

★ FEITO PARA TODOS
• Modo para daltônicos: paleta especial e um símbolo em cada cor
• Opção de efeitos reduzidos (sem tremor de tela)
• Letras grandes e explicações passo a passo
• Português e inglês
• Jogue offline, sem cadastro
• Anúncios só quando você quiser: assista um para ganhar prêmios

Visual neon, sons e músicas próprios e partidas rápidas: perfeito para alguns minutos ou para uma tarde inteira.
```

## English (en-US)

**Short description** (max. 80):

> Pop neon block groups, beat bosses and take on the infinite mode!

**Full description** (max. 4000):

```
Colorbitz is a neon block-popping puzzle: tap groups of 2 or more blocks of the same color and watch the board collapse. The bigger the group, the more points — and a really big group turns into a BOMB!

★ 60 LEVELS WITH DIFFERENT CHALLENGES
Reach the score goal, pop blocks of a color, clear the board or bring the gems down to the bottom. Stones, ice, wild blocks and boards with different shapes show up little by little, and every new thing is explained with a simple card.

★ INFINITE MODE
Finished the campaign? The levels go on forever, with a boss level every 10, ranks from Bronze to Neon, a star chest and win streaks with prizes.

★ POWERS
Use the Hammer to destroy any block and the Swap to switch two blocks — without spending a move. Earn more from achievements, bosses, chests and the daily level.

★ SOMETHING NEW EVERY DAY
A new daily level, the same for everyone, and a reward for coming back 7 days in a row. 16 achievements to unlock.

★ MADE FOR EVERYONE
• Colorblind mode: a special palette and a symbol on every color
• Reduced effects option (no screen shake)
• Big text and step-by-step explanations
• Portuguese and English
• Play offline, no sign-up
• Ads only when you want: watch one to earn prizes

Neon visuals, original sounds and music, and quick rounds: perfect for a few minutes or a whole afternoon.
```

## Respostas para os formulários do Play Console

Valem para a versão com anúncios com recompensa do AdMob (0.6.0 em diante).
Os dados abaixo são os que o **SDK do AdMob** coleta (guia do Google:
<https://developers.google.com/admob/android/privacy/play-data-disclosure>);
o jogo em si não coleta nada. Se o Google mudar o guia, siga o guia.

- **Anúncios**: "Sim, o app contém anúncios".
- **ID de publicidade** (*Conteúdo do app → ID de publicidade*): "Sim", finalidade
  **Publicidade ou marketing**.
- **Segurança dos dados**:
  - Coleta ou compartilha dados? **Sim**.
  - Criptografados em trânsito? **Sim**.
  - Os usuários podem pedir a exclusão? **Não** (o app não tem conta; os dados
    do Google são geridos nas ferramentas do Google).
  - Tipos de dados (todos **coletados e compartilhados**, finalidades
    **Publicidade ou marketing**, **Análise** e **Prevenção de fraudes, segurança
    e conformidade**; coleta **obrigatória**, sem tratamento efêmero):
    - **Local → Local aproximado** (estimado pelo IP)
    - **Atividade no app → Interações com o app** (exibições e toques nos anúncios)
    - **Informações e desempenho do app → Registros de falhas** e **Diagnóstico**
    - **Dispositivo ou outros IDs → Dispositivo ou outros IDs** (ID de publicidade)
  - O backup do Android é do próprio sistema e o "Relatar problema" só abre o
    navegador; nenhum dos dois entra no formulário.
- **Classificação de conteúdo (IARC)**: jogo de quebra-cabeça, sem violência,
  sem conteúdo sexual, sem linguagem imprópria, sem apostas, sem interação entre
  usuários e sem compras. Na pergunta sobre anúncios, responder que **há anúncios**.
  Deve sair "Livre" / PEGI 3. Os anúncios estão limitados a conteúdo "G"
  (todas as idades) no código (`max_ad_content_rating` do plugin).

### No painel do AdMob (antes de publicar)

1. **Privacidade e mensagens → GDPR**: criar a mensagem de consentimento
   (Europa) para o app Colorbitz e publicar. Sem ela, o formulário de
   consentimento não aparece para quem está na Europa.
2. **Apps → Colorbitz → Configurações**: depois que o app estiver na Play,
   **vincular** à loja (o app foi criado como "não publicado").
3. **app-ads.txt**: o AdMob pede um site de desenvolvedor com o arquivo
   `app-ads.txt`. Dá para usar o GitHub Pages do repositório; o mesmo endereço
   vai no campo "Site" da página da loja.
- **Público-alvo**: escolher "13 anos ou mais" evita as regras extras de apps
  para crianças (política Famílias), que limitam bastante os anúncios. Incluir
  menores de 13 é possível, mas aí os anúncios precisam ser certificados para famílias.
- **Acesso ao app**: todo o conteúdo é liberado sem login.
