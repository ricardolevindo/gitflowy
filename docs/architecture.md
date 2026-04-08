# GitFlowy — Documentação da Arquitetura v1.0.0

## Visão Geral

GitFlowy é um cliente Git desktop construído com Flutter, projetado para desenvolvedores com pouca experiência em Git. A aplicação abstrai a complexidade do Git, oferecendo uma interface limpa, segura e com mensagens amigáveis.

**Plataformas suportadas:** Windows, macOS e Linux.

---

## Arquitetura

O projeto segue uma arquitetura em camadas inspirada em Clean Architecture + DDD (Domain-Driven Design leve):

```
┌─────────────────────────────────────────────┐
│           Presentation Layer                │
│   Flutter UI · Riverpod · Widgets/Screens   │
├─────────────────────────────────────────────┤
│           Application Layer                 │
│         Use Cases (orquestração)            │
├─────────────────────────────────────────────┤
│             Domain Layer                    │
│   Entities · Value Objects · Services       │
│          (Dart puro — sem IO)               │
├─────────────────────────────────────────────┤
│          Infrastructure Layer               │
│     Git CLI · Parsers · Process.run         │
└─────────────────────────────────────────────┘
```

### Regra de Dependência

As camadas internas não conhecem as externas:

- **Domain** → não depende de nada externo
- **Application** → depende apenas do Domain
- **Infrastructure** → implementa interfaces do Domain
- **Presentation** → depende de Application e Domain (via Riverpod)

---

## Estrutura de Pastas

```
lib/
├── main.dart
├── shared/
│   └── result.dart                    # Result<T> + hierarquia de falhas
├── domain/
│   ├── entities/
│   │   ├── repository.dart
│   │   ├── branch.dart
│   │   ├── commit.dart
│   │   ├── file_change.dart
│   │   ├── git_status.dart
│   │   └── diff_result.dart
│   ├── value_objects/
│   │   ├── commit_hash.dart
│   │   └── branch_name.dart
│   ├── repositories/
│   │   └── git_repository.dart        # Interface abstrata
│   └── services/
│       └── git_safety_service.dart    # Regras de segurança
├── infrastructure/
│   ├── git_command_runner.dart         # Wrapper sobre Process.run
│   ├── git_cli_repository.dart         # Implementação concreta
│   └── parsers/
│       ├── status_parser.dart
│       ├── log_parser.dart
│       └── diff_parser.dart
├── application/
│   ├── get_repository_status.dart
│   ├── fetch_repository.dart
│   ├── pull_repository_safely.dart
│   ├── get_incoming_commits.dart
│   └── get_diff.dart
└── presentation/
    ├── app.dart
    ├── theme/
    │   └── app_theme.dart
    ├── providers/
    │   └── repository_providers.dart
    ├── screens/
    │   ├── dashboard_screen.dart
    │   ├── incoming_commits_screen.dart
    │   └── diff_viewer_screen.dart
    └── widgets/
        ├── status_card.dart
        ├── action_button.dart
        ├── commit_list_tile.dart
        ├── file_change_list_tile.dart
        └── diff_view.dart
```

---

## Camada de Domínio

### Entidades

| Entidade | Descrição |
|----------|-----------|
| `Repository` | Repositório Git no disco (caminho, nome, branch atual) |
| `Branch` | Branch com nome validado, tracking e flag de branch corrente |
| `Commit` | Hash, mensagem, autor e data |
| `FileChange` | Arquivo alterado com tipo (modified, added, deleted, etc.) e estágio (staged, unstaged, untracked) |
| `GitStatus` | Estado completo do repositório: branch, alterações, ahead/behind, mensagens legíveis |
| `DiffResult` | Resultado de diff com lista de `FileDiff`, cada um contendo `DiffHunk` e `DiffLine` |

### Value Objects

| Value Object | Validação |
|-------------|-----------|
| `CommitHash` | 7–40 caracteres hexadecimais |
| `BranchName` | Segue regras de nomenclatura do Git (sem espaços, `~`, `^`, `:`...) |

### Serviços de Domínio

**`GitSafetyService`** — Lógica pura que avalia se operações são seguras:

- Bloqueia pull com conflitos de merge
- Bloqueia pull com alterações não commitadas
- Permite pull com arquivos untracked (seguros)
- Conflitos têm prioridade sobre alterações não commitadas

---

## Camada de Infraestrutura

### `GitCommandRunner`

Wrapper único sobre `Process.run`. Responsabilidades:

- Executa comandos Git no diretório de trabalho
- Traduz erros de processo em falhas de domínio:
  - `ProcessException` → `GitNotInstalledFailure`
  - "not a git repository" → `NotAGitRepositoryFailure`
  - "could not resolve host" → `NetworkFailure`
  - "no such remote" → `NoRemoteConfiguredFailure`

### `GitCliRepository`

Implementação concreta de `GitRepository`. Comandos utilizados:

| Método | Comando Git |
|--------|-------------|
| `getStatus()` | `git status --porcelain=v2 --branch` |
| `fetch()` | `git fetch --prune` |
| `pull()` | `git pull --ff-only` |
| `getIncomingCommits()` | `git log --format=%H\|%an\|%at\|%s HEAD..{tracking}` |
| `getDiff()` | `git diff` |
| `getIncomingDiff()` | `git diff HEAD...{tracking}` |

### Parsers

| Parser | Formato de Entrada |
|--------|--------------------|
| `StatusParser` | `git status --porcelain=v2` (headers de branch + alterações) |
| `LogParser` | `%H\|%an\|%at\|%s` (hash, autor, timestamp, mensagem) |
| `DiffParser` | Unified diff (blocos `@@`, linhas `+`, `-`, contexto) |

---

## Camada de Aplicação (Use Cases)

| Use Case | Responsabilidade |
|----------|------------------|
| `GetRepositoryStatus` | Retorna o status completo do repositório |
| `FetchRepository` | Busca atualizações do remote (seguro, não altera arquivos locais) |
| `PullRepositorySafely` | Orquestra: status → verificação de segurança → pull |
| `GetIncomingCommits` | Lista commits do remote ainda não aplicados localmente |
| `GetDiff` | Retorna o diff do working tree vs HEAD |

### `PullRepositorySafely` — Fluxo

```
1. Obtém status atual
2. Executa verificação de segurança (GitSafetyService)
3. Se bloqueado → retorna PullOutcome(wasBlocked: true)
4. Se já atualizado → retorna PullOutcome(didPull: false)
5. Se seguro e atrás → executa pull → retorna PullOutcome(didPull: true)
```

---

## Camada de Apresentação

### Gerenciamento de Estado (Riverpod)

```
repositoryPathProvider (StateProvider<String>)
    └── gitRepositoryProvider (Provider<GitRepository>)
        ├── statusProvider (FutureProvider<GitStatus>)
        ├── incomingCommitsProvider (FutureProvider<List<Commit>>)
        ├── diffProvider (FutureProvider<DiffResult>)
        ├── fetchActionProvider → invalida status + incoming
        └── pullActionProvider → invalida status + incoming + diff
```

- **`FutureProvider`** para dados assíncronos com estados loading/error/data
- **`Provider`** para use cases e dependências
- **`StateProvider`** para o caminho do repositório (substituível)
- Ações (fetch/pull) invalidam providers dependentes para re-fetch automático

### Telas

| Tela | Funcionalidade |
|------|----------------|
| **Dashboard** | Status do repositório, branch atual, ahead/behind, lista de arquivos alterados, botões de ação |
| **Incoming Commits** | Lista de commits disponíveis no remote |
| **Diff Viewer** | Visualização de diff por arquivo com linhas adicionadas/removidas |

### UX — Linguagem Amigável

| Ação Git | Rótulo na UI |
|----------|-------------|
| `fetch` | "Check for Updates" |
| `pull` | "Sync Changes" |
| Commits remotos | "Incoming Updates" |
| Uncommitted changes | "unsaved changes" |
| Behind by N | "N update(s) available" |

---

## Tratamento de Erros

### Tipo `Result<T>`

Sealed class inspirada em programação funcional:

```dart
sealed class Result<T> {
  Success<T>(data)     // operação bem-sucedida
  Failure<T>(failure)  // falha tipada
}
```

### Hierarquia de Falhas (`AppFailure`)

| Falha | Mensagem para o Usuário |
|-------|------------------------|
| `GitFailure` | Mensagem genérica do Git |
| `GitNotInstalledFailure` | "Git is not installed on this computer..." |
| `NotAGitRepositoryFailure` | "This folder is not a Git project..." |
| `NoRemoteConfiguredFailure` | "This project is not connected to a remote server..." |
| `NetworkFailure` | "Could not connect to the remote server..." |
| `UncommittedChangesFailure` | "You have local changes that are not saved..." |
| `MergeConflictFailure` | "There are file conflicts that need to be resolved..." |

---

## Temas

A aplicação suporta tema claro e escuro (segue o sistema operacional):

- Cor seed: `#4A6FA5` (azul profissional)
- Material 3 habilitado
- Cores específicas para diff (verde/vermelho) em ambos os temas
- Cards com bordas sutis, botões arredondados

---

## Testes

**48 testes unitários** distribuídos em:

### Domínio (17 testes)
- `GitStatus`: propriedades (isClean, hasUncommittedChanges, hasConflicts, isBehind, isDiverged), mensagens de resumo
- `GitSafetyService`: 7 cenários de segurança para pull

### Aplicação (8 testes)
- `FetchRepository`: delegação e propagação de erros
- `GetRepositoryStatus`: retorno de status
- `PullRepositorySafely`: 5 cenários (bloqueio, já atualizado, pull bem-sucedido, falha de status, falha de pull)

### Infraestrutura (23 testes)
- `StatusParser`: branch, upstream, ahead/behind, arquivos modificados/staged/untracked/conflitados, cenários complexos
- `LogParser`: commit único, múltiplos, vazio, mensagem com separador, linhas malformadas, timestamps
- `DiffParser`: vazio, arquivo único, múltiplos, binário, tipos de linha, números de linha

Todos os testes usam um `MockGitRepository` que implementa a interface de domínio, garantindo zero dependência de processos reais.

---

## Dependências

| Pacote | Versão | Uso |
|--------|--------|-----|
| `flutter_riverpod` | ^2.6.1 | Gerenciamento de estado |
| `intl` | ^0.19.0 | Formatação de datas |
| `cupertino_icons` | ^1.0.8 | Ícones |

---

## Decisões Técnicas

1. **`git pull --ff-only`** — Evita merges automáticos que poderiam confundir usuários iniciantes
2. **`git status --porcelain=v2`** — Formato estável e parseável por máquina
3. **`git fetch --prune`** — Remove referências a branches deletados no remote
4. **Separador `|` no log** — Escolhido por ser raro em mensagens de commit; parser reconstrói mensagens com pipes
5. **Sem `libgit2`** — MVP usa CLI; a interface `GitRepository` permite substituição futura sem alterar camadas superiores

---

## Extensibilidade Futura

A arquitetura foi projetada para suportar:

- **Múltiplos repositórios** — `repositoryPathProvider` já é um `StateProvider` substituível
- **Troca de branch** — Novo use case + comando `git checkout`/`git switch`
- **UI de conflitos de merge** — Entidade `FileChange.conflicted` já existe
- **Sistema de plugins** — Camada de infraestrutura é substituível via interface
- **libgit2/API** — Nova implementação de `GitRepository` sem alterar domain/application/presentation
