# INSIDER EXECUTOR v3.0

Interface in-game inspirada no layout do Xeno, com identidade própria do Insider.

**Made by:** @tiktoklucas._.01  
**Creator:** LucaslcGamer12

## Recursos

- **Dashboard:** PlaceId, UniverseId, JobId, jogadores, ping e identificação do executor quando disponível.
- **Executor:** editor Luau, múltiplas abas, criar/fechar abas, Execute, Clear, Save e Open.
- **Script Hub:** busca dinâmica no catálogo público do ScriptBlox, ordenação por mais recentes/visualizações/curtidas e paginação.
- **Load to editor:** carrega o código retornado pelo ScriptBlox em uma aba para revisão antes da execução.
- **Client Manager:** lista os jogadores visíveis na sessão e permite copiar o username quando o executor oferece clipboard.
- **Settings:** temas, tecla RightShift para ocultar/mostrar a janela e informações de armazenamento.
- Janela arrastável, minimizável, expansível e fechável.
- Console de saída com logs e erros.

## Loadstring

Em um executor que ofereça suporte a HTTP e `loadstring`, use:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lucaslcloux12-del/Insider-Executor/main/Insider.lua"))()
```

O script cria a interface no cliente atual. Ele não injeta um processo externo nem substitui o mecanismo do executor que já está aberto.

## ScriptBlox

O Script Hub consulta o endpoint público de busca do ScriptBlox e carrega resultados por páginas. A lista não é uma coleção local de três exemplos: os resultados são consultados dinamicamente conforme a pesquisa e a ordenação.

A disponibilidade depende do próprio ScriptBlox, do endpoint público, dos limites de requisição e das funções HTTP oferecidas pelo executor. Não é possível exibir literalmente todo o catálogo de uma só vez; use a pesquisa e **Load more results** para percorrer os resultados retornados.

## Compatibilidade

O Insider usa a interface padrão do Roblox e detecta algumas funções opcionais do executor:
- HTTP: `request`, `http_request`, `syn.request` ou `game:HttpGet`.
- Execução: `loadstring`.
- Arquivos: `writefile`, `readfile`, `listfiles` e `makefolder`.
- Clipboard: `setclipboard` ou `toclipboard`.

A disponibilidade e os nomes dessas funções variam entre executores. Portanto, não é possível garantir que cada recurso funcione em absolutamente todos eles.

## Limitações visíveis

- **Attach:** o Insider já está rodando dentro do cliente; o botão identifica o executor quando essa informação está disponível. Não faz injeção.
- **Kill Roblox:** um script de interface dentro do cliente não tem permissão para encerrar o processo do Roblox. O botão informa essa limitação em vez de simular uma ação.
- Alguns scripts do ScriptBlox podem não expor o código pela API, estar indisponíveis, exigir chave ou depender de funções específicas de outro executor.

## Segurança

Scripts de terceiros podem conter código malicioso, solicitar permissões inesperadas ou tentar acessar funções privilegiadas do executor. Revise o código carregado no editor antes de clicar em **Execute**. O Insider não verifica nem certifica os scripts publicados por terceiros.
