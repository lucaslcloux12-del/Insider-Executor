# Insider Executor — In-game Workbench

Workbench visual para usar dentro de uma experiência Roblox própria ou de teste autorizado. Inspirado no fluxo de trabalho de editores de scripts, mantendo marca e interface próprias do Insider.

## Recursos
- Editor Luau visual com abas múltiplas e numeração de linhas.
- Script Hub com pesquisa, exemplos integrados e abertura de snippets em novas abas.
- Console com histórico de mensagens e erros.
- OneClick Runner para enfileirar e executar snippets integrados em sequência.
- Configurações de tema, tamanho da fonte e atalhos.
- Janela arrastável, minimizável e alternável com RightShift.
- Créditos: **Made by @tiktoklucas._.01** — **LucaslcGamer12**.

## Instalação
1. Abra uma experiência sua no Roblox Studio.
2. No Explorer, abra **StarterPlayer > StarterPlayerScripts**.
3. Crie um **LocalScript**.
4. Copie o conteúdo de `Insider.lua` para ele.
5. Teste a experiência com **Play**.

## Limitação técnica importante
O editor é uma interface dentro da experiência, não um executor externo. Um LocalScript normal não consegue avaliar livremente qualquer texto Luau digitado, criar scripts de código arbitrário em runtime ou escrever arquivos no computador. Por isso, o botão Execute interpreta apenas os comandos documentados em `help()` e os snippets integrados. As abas e a fila OneClick permanecem na memória durante a sessão.

## Comandos disponíveis
- `help()` — lista os comandos.
- `print('texto')` — escreve no console.
- `warn('texto')` — escreve uma mensagem de aviso.
- `placeid()` — mostra o PlaceId atual.
- `players()` — lista os jogadores visíveis na sessão.
- `ping()` — mostra a latência disponível para o cliente.
- `fps()` — mostra uma estimativa local de FPS.
- `about()` — mostra os créditos.
- `clear()` — limpa o console.

## Segurança
- Sem injeção, loaders remotos, APIs privadas de executor ou execução arbitrária de código.
- Sem leitura de scripts privados de outros jogadores.
- Use somente em experiências próprias ou em testes autorizados.

## Arquivos
- `index.html` — painel web do projeto.
- `Insider.lua` — workbench para LocalScript.
- `assets/insider-logo.svg` — logotipo vetorial.
