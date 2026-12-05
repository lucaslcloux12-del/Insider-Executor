# Insider Executor — Authorized Local Toolkit

Central visual e conjunto de ferramentas locais para desenvolvimento e testes autorizados em experiências Roblox próprias.

## Recursos
- Interface preta e dourada, redimensionável e arrastável.
- Biblioteca local de módulos próprios.
- Game Analyzer com PlaceId, UniverseId, sessão, quantidade de jogadores e ping disponível.
- OneClick Studio para selecionar e executar vários módulos integrados de uma vez.
- Client Status, Server Diagnostics, Scene Overview e UI Preview.
- Créditos: **Made by @tiktoklucas._.01** — **LucaslcGamer12**.

## Como instalar o módulo Lua
1. Abra sua experiência no Roblox Studio.
2. No Explorer, localize **StarterPlayer > StarterPlayerScripts**.
3. Insira um **LocalScript**.
4. Copie o conteúdo de Insider.lua para esse LocalScript.
5. Inicie um teste com **Play** no Studio.

O arquivo foi escrito com APIs padrão do Roblox e não depende de APIs privadas de executores.

## Segurança e limitações
- Não usa loadstring, HttpGet, loaders remotos ou APIs de executor.
- Não baixa nem executa códigos de terceiros.
- Não injeta código, não altera scripts de outros criadores e não contorna controles da plataforma.
- O analisador só mostra informações que o cliente recebe normalmente; ele não lê código privado de outros jogadores.
- Use apenas em experiências próprias ou em testes para os quais você tenha autorização.

## Arquivos
- index.html — painel web do Insider.
- Insider.lua — LocalScript com a interface e os módulos integrados.
- assets/insider-logo.svg — marca vetorial.

## Painel web
Abra index.html em um navegador moderno. Os pacotes criados no painel web ficam salvos localmente no navegador.
