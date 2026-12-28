## 1. Navegação persistente ausente

- **Diagnóstico:** A ausência de uma barra de navegação global persistente obriga o organizador a depender do botão "Voltar" do navegador ou de atalhos isolados para trocar entre Painel (`/`), Cadastros, Financeiro e Planejamento (`/planejamento`). Sem pontos de referência fixos, perde-se a confirmação imediata de onde se está no sistema e para onde é possível ir em um clique.
- **Decisão de design:** Instituir uma **barra superior persistente (`app/views/shared/_navbar.html.erb`)** visível em todas as rotas no `application.html.erb`, acompanhada de **breadcrumbs** apenas nas telas de segundo/terceiro nível (como formulários e detalhes), sempre ancorados ao Painel (`/`).
- **Especificação visual:**
  - Barra horizontal fixa no topo (`bg-white border-b border-gray-200`), com marca em `text-secondary-600` (roxo) à esquerda e links de seção em `text-gray-700 hover:text-secondary-600`.
  - Item ativo: `bg-secondary-50 text-secondary-700 font-semibold border-b-2 border-secondary-600` (ou indicador lateral no menu mobile), garantindo diferenciação clara sem depender apenas de cor.
  - Breadcrumb abaixo do header da página (`text-xs text-gray-500`), com links em `text-blue-600 hover:underline`, separador `>` ou `/`, e página atual em `font-semibold text-gray-900` sem link.
- **Especificação de interação:**
  - Navegação via **Turbo Drive** padrão (sem recarregamento completo), preservando fluidez; `aria-current="page"` no item ativo.
  - Em subpáginas (`/atletas/new`, `/despesas/:id/edit`), o breadcrumb inicia obrigatoriamente em `Painel (/) > Seção > Página atual`, resolvendo a falta de retorno direto ao Painel.
- **Especificação mobile:** Abaixo de `768px`, os 5 destinos principais vão para uma **barra de navegação inferior fixa (`fixed bottom-0 inset-x-0 h-14 bg-white border-t`)** na zona do polegar, com alvos ≥ `44×44px`, evitando ocultar a navegação primária em menu hambúrguer.
- **Riscos e trade-offs:** A barra inferior no mobile ocupa `56px` verticais; exige `pb-20` no `<main>` para não cobrir o último item ou botão de rodapé das páginas.

---

## 2. Três camadas visuais dissonantes (painel / CRUD / planejamento)

- **Diagnóstico:** O sistema mistura três linguagens visuais incompatíveis: cartões com gradientes/sombras pesadas no Painel, cartões padrão de *scaffold* no CRUD e uma estética limpa e narrativa no Planejamento (`/planejamento`). A falta de unidade visual faz telas da mesma ferramenta parecerem sistemas distintos, aumentando o esforço cognitivo a cada troca de rota.
- **Decisão de design:** **O padrão visual do Planejamento vence e passa a ser o Design System único** da aplicação. Saem gradientes decorativos, sombras pesadas de *scaffold* e bordas duplicadas; entram superfícies limpas (`bg-white`), bordas sutis (`border-gray-200`), espaçamento generoso e tipografia consistente.
- **Especificação visual:**
  - **Superfície padrão (Card):** `bg-white rounded-xl border border-gray-200 shadow-xs p-5` (substitui `shadow-lg`, `shadow-md` e fundos com `bg-gradient-to-*`).
  - **Fundo da aplicação:** `bg-gray-50 text-gray-900`.
  - **Primário (marca):** `bg-secondary-600 hover:bg-secondary-700 text-white` (roxo) para ações principais; **Secundário:** `bg-white border border-gray-300 text-gray-700 hover:bg-gray-50`; **Terciário:** `text-gray-600 hover:text-gray-900 hover:bg-gray-100`; **Destrutivo:** `border border-red-300 text-red-700` na lista e `bg-red-600 text-white` apenas no modal de confirmação.
- **Especificação de interação:**
  - Padronização via *partials* e *helpers* (`card_container`, `page_header`), eliminando HTML de *scaffold* gerado automaticamente.
  - Remoção de efeitos de elevação exagerada no hover (`hover:shadow-xl`) em blocos estáticos; reservar destaque de hover apenas para elementos clicáveis reais.
- **Especificação mobile:** Grade responsiva única (`grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4`) com `p-4` nos cartões em `< 640px` para maximizar área útil de leitura.
- **Riscos e trade-offs:** Remover gradientes pode dar sensação inicial de "menos colorido" no Painel; compensa-se usando a cor semântica onde ela importa (dinheiro positivo/negativo, badges com texto e botões `secondary-600`).

---

## 3. Inconsistências de padrão (real, mensagens de sucesso, cor de link vs. botão)

- **Diagnóstico:** Valores monetários aparecem formatados de formas diferentes entre telas, mensagens de sucesso (`flash[:notice]`) variam em tom e visual, e links textuais competem com botões usando cores trocadas. Essa inconsistência obriga o organizador a reinterpretar o significado de cores e textos a cada tela.
- **Decisão de design:** Centralizar formatação monetária, feedbacks *flash*, links e botões em **helpers Rails únicos e parciais compartilhadas**, aplicando a regra estrita: **azul (`text-blue-600`) é exclusivo para links de navegação**, e **roxo (`secondary-600`) é exclusivo para ação primária**.
- **Especificação visual:**
  - **Dinheiro:** `number_to_currency_br` mantendo cor semântica (`text-emerald-700` para receitas/positivo, `text-red-700` para despesas/devedores, `text-gray-900` para neutro) com `tabular-nums`.
  - **Links:** `text-blue-600 hover:text-blue-800 underline-offset-2 hover:underline` (nunca estilizados como pílula sólida).
  - **Mensagens de sucesso/erro (`flash`):** Toast/banner único em `shared/_flash.html.erb` com `role="status"` (`bg-emerald-50 border-emerald-200 text-emerald-900` para sucesso; `bg-red-50 border-red-200 text-red-900` para erro), fechado via Stimulus ou auto-dismiss em 5s.
- **Especificação de interação:**
  - Todo `flash` exibido após criação/edição/exclusão via Turbo Stream ou redirecionamento usa o mesmo padrão verbal: `"[Entidade] [ação] com sucesso."` (ex.: `"Despesa registrada com sucesso."`).
  - Manter `Font Awesome via CDN` (sem nova dependência de rede) com largura fixa (`fa-fw`) e `aria-hidden="true"` ao lado de texto visível.
- **Especificação mobile:** Links dentro de tabelas ou listas recebem `min-h-[44px] inline-flex items-center` para garantir área de toque ≥ `44px`.
- **Riscos e trade-offs:** A troca global de cores de links para azul pode expor links que antes estavam disfarçados de botão; revisar caso a caso para promover ações reais (criar/salvar) a botões `secondary-600` ou secundários `outline`.

---

## 4. Listas sem busca, filtro, ordenação e paginação

- **Diagnóstico:** As listagens de atletas, pagamentos, receitas, despesas e devedores crescem ao longo da temporada sem mecanismos de busca, filtro, ordenação ou paginação. Sem esses controles, encontrar um devedor ou revisar lançamentos do mês exige varredura visual manual lenta em listas longas.
- **Decisão de design:** Adotar uma **barra de ferramentas padrão de lista (`shared/_list_toolbar.html.erb`)** combinada com **Turbo Frame** por tabela/lista e paginação leve (Pagy ou `limit`/`offset` nativo de 20 itens por página), mantendo a URL compartilhável com parâmetros de query (`?q=&status=&sort=&page=`).
- **Especificação visual:**
  - Barra acima da tabela/lista: campo de busca (`input[type="search"]`, `text-base` / `16px` no mobile), selects compactos de filtro (ex.: status/período) e ordenação, além de contagem de resultados (`"Exibindo 1–20 de 84"`).
  - Cabeçalhos de tabela em `text-xs font-semibold uppercase tracking-wider text-gray-500` e células em `text-sm` (`14px`) com listras sutis (`divide-y divide-gray-100`).
  - Paginação no rodapé com botões `Anterior` / `Próxima` e página atual destacada em `bg-secondary-600 text-white` (`min-h-[44px] min-w-[44px]`).
- **Especificação de interação:**
  - Um controller Stimulus (`filter_form_controller.js`) faz *debounce* de `300ms` na digitação da busca e submete o `<form>` diretamente para o `<turbo-frame id="lista_registros">`, atualizando apenas a lista sem perder o foco do campo.
  - Exibir chips/resumo quando houver filtro ativo, com link terciário `"Limpar filtros"` em azul.
- **Especificação mobile:** Abaixo de `768px`, a barra de filtros empilha em coluna única (`flex-col gap-2`), campos com `text-base` (`16px` evita zoom no iOS), e tabelas longas alternam para lista de cartões compactos (`md:hidden` / `hidden md:table`).
- **Riscos e trade-offs:** Paginação de 20 itens evita sobrecarga visual e lentidão; caso o organizador precise ver todos os devedores de uma vez, oferecer opção `"20 / 50 / Todos"` apenas quando necessário.

---

## 5. Hierarquia de ação invertida ("Novo" no fim; ações rápidas só com criar; receitas sem atalho)

- **Diagnóstico:** Colocar o botão **"Novo"** no rodapé das listagens empurra a ação primária para um ponto cego abaixo de tabelas longas. Além disso, as ações rápidas do Painel só oferecem criação parcial (deixando receitas sem atalho), obrigando o usuário a navegar por múltiplas telas para tarefas corriqueiras.
- **Decisão de design:** Mover **toda ação primária `"Novo [Recurso]"` para o cabeçalho superior direito (`page_header`)** e equilibrar o bloco de **Ações rápidas no Painel** com atalhos diretos para os 4 fluxos principais da pelada (Novo atleta, Registrar pagamento, Nova receita, Nova despesa), diferenciando criação (primário/secundário) de consulta (links azuis).
- **Especificação visual:**
  - **No `page_header`:** Título `h1` à esquerda e botão **Primário sólido** (`bg-secondary-600 text-white`) à direita (`+ Novo atleta`, `+ Nova receita`, etc.).
  - **Nas Ações rápidas do Painel:** Grupo de botões **Secundários outline** (`border-gray-300 bg-white text-gray-800 hover:border-secondary-600`) com ícone Font Awesome + rótulo claro, mantendo no máximo 1 **Primário sólido** dominante na tela.
- **Especificação de interação:**
  - Clicar em um atalho rápido do Painel abre diretamente o formulário de criação correspondente (com breadcrumb apontando de volta para `Painel > ...`).
  - Na tela de listagem, remover o botão `"Novo"` duplicado do rodapé para não fragmentar a atenção.
- **Especificação mobile:** No `< 640px`, o botão `+ Novo` no `page_header` ocupa largura total abaixo do título ou fica fixo com `min-h-[44px]`; os atalhos rápidos do Painel viram grade `grid-cols-2 gap-3`.
- **Riscos e trade-offs:** Ter 4 atalhos rápidos no Painel pode competir entre si se todos forem roxos sólidos; mantê-los como **Secundário outline** (ou apenas o mais frequente em sólido) preserva a hierarquia.

---

## 6. Cartão de cadastro não clicável

- **Diagnóstico:** Cartões de resumo/cadastro que apenas exibem texto ou exigem clicar em um link pequeno dentro deles desperdiçam área clicável e frustram a expectativa de interação direta (affordance de cartão).
- **Decisão de design:** Tornar o **cartão inteiro clicável (`stretched-link`)** quando representar um registro ou destino navegável, mantendo ações secundárias (como editar/apagar) explicitamente isoladas acima da camada do link principal.
- **Especificação visual:**
  - Cartão clicável recebe `group relative hover:border-secondary-300 hover:bg-secondary-50/30 transition-colors cursor-pointer`.
  - Título do cartão estilizado como link azul (`text-blue-600 group-hover:underline`) com `<a class="after:absolute after:inset-0">` (técnica *stretched link* do Tailwind) para expandir o clique para todo o cartão.
  - Botões internos independentes (ex.: `Editar`, `Excluir`) recebem `relative z-10` e área mínima de `44×44px`.
- **Especificação de interação:**
  - Clique ou toque em qualquer ponto neutro do cartão navega para o destino (`show` ou lista filtrada); navegação por teclado (`Tab` + `Enter`) foca no link principal do cartão com `focus-visible:ring-2 focus-visible:ring-secondary-600`.
- **Especificação mobile:** O cartão inteiro funciona como alvo de toque amplo (muito acima de `44px`), reduzindo erros de precisão no celular.
- **Riscos e trade-offs:** Pode dificultar selecionar texto dentro do cartão; aceitável porque cartões de resumo/cadastro são pontos de navegação, não blocos de cópia de texto.

---

## 7. Planejamento como referência a propagar

- **Diagnóstico:** A tela de Planejamento (`/planejamento`) já possui a melhor experiência do sistema: fluxo narrativo lógico, feedback reativo em tempo real (como o recálculo automático de desconto após `400ms` via Turbo Frame) e ausência de poluição visual. O restante do sistema ainda opera de forma fragmentada e estática.
- **Decisão de design:** Propagar os 4 pilares do Planejamento para todo o app: **ordem narrativa (resumo → entrada/ajuste → resultado)**, **superfícies limpas sem gradiente**, **feedback reativo via Turbo Frame/Stimulus sem recarregar a página** e **rótulos autoexplicativos com estado vazio útil**.
- **Especificação visual:**
  - Formulários longos passam a seguir blocos numerados/agrupados com título de seção (`Titled Sections`) e barra de total/prévia dinâmica quando aplicável.
  - Preservar integralmente o `<turbo-frame>` de desconto em `/planejamento` (recálculo após `400ms` via Stimulus).
- **Especificação de interação:**
  - Reutilizar o padrão de Stimulus *debounce* (`400ms` no desconto; `300ms` nas buscas) e Turbo Frames para atualizações parciais de totais e listas.
  - Estados vazios em qualquer lista seguem o formato: ícone discreto + frase explicativa + botão claro para a primeira ação.
- **Especificação mobile:** Manter a ordem narrativa vertical no mobile (sem reordenar colunas de forma que quebre a leitura lógica de cima para baixo) e garantir `16px` (`text-base`) em todos os inputs numéricos e de texto.
- **Riscos e trade-offs:** Atualizar totais via Turbo Frame exige atenção ao estado de carregamento (`aria-busy="true"` sutil) para que o organizador não clique em "Salvar" antes do recálculo de `400ms` concluir.

---

## Entregáveis adicionais

### 1. Sistema de navegação proposto e mapa de rotas

- **Decisão:** Navegação horizontal persistente no topo (desktop `≥ 768px`) + barra fixa inferior (mobile `< 768px`) + breadcrumb obrigatório em subpáginas, garantindo que nenhuma rota seja um beco sem saída.
- **Mapa de rotas visível em todas as telas (sem renomear rotas):**

| Destino na Barra | Rota | O que agrupa |
| :--- | :--- | :--- |
| **Painel** | `/` | Visão geral da pelada, atalhos rápidos, resumo financeiro e devedores |
| **Atletas** | `/atletas` | Lista de atletas, cadastro e status |
| **Financeiro** | `/pagamentos` (ou menu/sub-abas para Pagamentos, Receitas, Despesas, Devedores) | Fluxo de caixa, mensalidades/avulsos e cobrança |
| **Planejamento** | `/planejamento` | Simulador e planejamento financeiro da pelada (com Turbo Frame de desconto 400ms) |

- **Resolução do breadcrumb sem volta ao Painel:** Toda página de nível ≥ 2 renderiza `shared/_breadcrumb.html.erb` começando fixamente por `Painel (/) > [Seção] > [Página atual]`.

---

### 2. Tabela de padronização (formato único e onde vive)

| Elemento | Padrão único adotado | Onde vive no Rails |
| :--- | :--- | :--- |
| **Real (R\$)** | `R$ 1.250,00` (`tabular-nums`, verde `text-emerald-700` entrada, vermelho `text-red-700` saída/dívida, cinza neutro total) | `ApplicationHelper#format_brl(valor, tipo: :neutral)` |
| **Mensagens de sucesso/erro** | `"[Entidade] [ação] com sucesso."` em banner/toast único com `role="status"` | `app/views/shared/_flash.html.erb` + `config/locales/pt-BR.yml` |
| **Link vs. Botão** | **Link:** texto azul `text-blue-600 hover:underline` (navega). **Botão:** altura ≥ `44px`, borda/fundo (executa ação) | `ApplicationHelper#ui_link_to` e `UiButtonComponent` / CSS `@layer components` |
| **Título de página (`h1`)** | `text-2xl font-bold text-gray-900 tracking-tight` + subtítulo `text-sm text-gray-500` + ação primária à direita | `app/views/shared/_page_header.html.erb` |
| **Breadcrumb** | `Painel > Seção > Atual` (links em `text-blue-600`, separador `>`, atual em `font-semibold text-gray-700` sem link) | `app/views/shared/_breadcrumb.html.erb` |

---

### 3. Regra de lista reutilizável (atletas, pagamentos, receitas, despesas, devedores)

Todas as 5 listagens compartilham o mesmo contrato visual e técnico:
1. **Toolbar (`shared/_list_toolbar.html.erb`):** Busca por texto (`q`, *debounce* `300ms`), até 2 filtros relevantes (ex.: `status`, `mês/período`), seletor de ordenação (`sort`) e contador de itens.
2. **Turbo Frame (`turbo_frame_tag "#{resource}_list"`):** Envolve apenas resultados + paginação; mantém estado na URL via `data-turbo-action="advance"`.
3. **Responsividade:** Tabela `text-sm` (`14px`) no desktop (`≥ 768px`) e cartões empilhados clicáveis no mobile (`< 768px`), cada um com no máximo 3 linhas de informação + badge com texto.
4. **Paginação:** Fixa em `20` registros por página com botões `≥ 44×44px`.

```erb
<%# Snippet ERB pontual do padrão de lista reutilizável %>
<%= render "shared/list_toolbar", url: atletas_path, filters: [:status, :ordenacao] %>
<%= turbo_frame_tag "atletas_list", data: { turbo_action: "advance" } do %>
  <%= render "atletas/table", atletas: @atletas %>
  <%= render "shared/pagination", pagy: @pagy %>
<% end %>
```

---

### 4. Tabela consolidada de hierarquia de botões

| Nível | Classes Tailwind (tokens) | Regra de uso | Exemplo por tela |
| :--- | :--- | :--- | :--- |
| **Primário** | `bg-secondary-600 hover:bg-secondary-700 text-white font-medium min-h-[44px] px-4 rounded-lg` | Máximo **1 por contexto/tela**; ação principal | **Painel:** `Registrar pagamento`; **Listas:** `+ Novo [item]` no topo; **Forms:** `Salvar` |
| **Secundário** | `bg-white border border-gray-300 text-gray-700 hover:bg-gray-50 min-h-[44px] px-4 rounded-lg` | Ações alternativas ou atalhos múltiplos | **Painel:** `Novo atleta`, `Nova receita`, `Nova despesa`; **Modais/Forms:** `Cancelar` |
| **Terciário** | `bg-transparent text-gray-600 hover:text-gray-900 hover:bg-gray-100 min-h-[44px] px-3 rounded-lg` | Ações auxiliares e filtros | **Toolbars:** `Limpar filtros`; **Tabelas:** `Editar` discreto |
| **Destrutivo** | Tela: `border border-red-300 text-red-700 hover:bg-red-50` · Modal: `bg-red-600 hover:bg-red-700 text-white` | Nunca sólido na lista; sólido apenas após confirmação explícita | **Listas/Detalhes:** `Excluir`; **Modal de confirmação:** `Confirmar exclusão` |

---

### 5. Unificação visual das três camadas

- **Qual padrão vence:** **Planejamento (`/planejamento`)** — layout limpo em `bg-gray-50`, cartões `bg-white border border-gray-200 rounded-xl shadow-xs`, tipografia clara e fluxo orientado à tarefa.
- **O que sai:**
  - Gradientes de fundo em cartões de resumo do Painel (`bg-gradient-to-*`).
  - Sombras pesadas e bordas grossas herdadas de *scaffold* (`shadow-md`, `shadow-lg`).
  - Botões de ação primária no rodapé das tabelas e links disfarçados de botão roxo/verde.

---

### 6. Checklist de padrões do Planejamento a copiar para o sistema

- [ ] **Ordem narrativa:** Contexto/resumo no topo → controles de entrada/filtro no meio → lista/resultado atualizado logo abaixo.
- [ ] **Reatividade sem reload:** Uso de Stimulus com *debounce* (`300–400ms`) + `<turbo-frame>` para atualizar resultados/totais inline (mantendo intacto o frame de desconto de `400ms`).
- [ ] **Formulários acessíveis:** Todo campo com `<label>` explícito, mensagem de erro inline e `aria-invalid="true"` quando inválido.
- [ ] **Sem ruído visual:** Apenas dados acionáveis no cartão, usando badges com texto explícito (nunca só cor) e cores semânticas consistentes para dinheiro.

---

### 7. Checklist de validação testável (Desktop e Mobile)

- [ ] **Navegação e rotas:** A barra persistente aparece em `/`, `/atletas`, `/pagamentos`, `/receitas`, `/despesas`, `/devedores` e `/planejamento`; todas as URLs originais permanecem intactas.
- [ ] **Breadcrumb:** Toda subpágina (`/new`, `/edit`, `/:id`) exibe `Painel > Seção > Página` no topo, com link funcional para `/` e último item sem link em negrito.
- [ ] **Regras de cor:** Nenhum botão de ação usa azul de link; nenhum link de navegação usa `bg-secondary-600`; marca roxa `secondary-600` aplicada apenas na ação primária e indicador ativo.
- [ ] **Turbo Frame do desconto (`/planejamento`):** Alterar o campo de desconto dispara recálculo automático após `400ms` sem recarregar a página inteira e preserva o foco do input.
- [ ] **Listas unificadas:** Busca, filtro, ordenação e paginação funcionam dentro do `<turbo-frame>` nas 5 listas (atletas, pagamentos, receitas, despesas, devedores) sem perder foco na digitação.
- [ ] **Hierarquia e cartões:** `"Novo"` está no `page_header` (topo direito) em todas as listas; os 4 atalhos existem no Painel; cartões de cadastro navegam ao clicar em qualquer área neutra e preservam `Editar`/`Excluir` clicáveis separadamente.
- [ ] **Mobile (`375px` / iOS Safari):** Todos os botões, links de lista, paginação e itens da barra inferior medem ≥ `44×44px`; todos os inputs (`search`, `text`, `number`, `select`) têm `font-size: 16px` (`text-base`) sem provocar zoom automático.
- [ ] **Offline / sem novas CDNs:** Nenhuma nova dependência externa foi adicionada além do Font Awesome já existente via CDN.