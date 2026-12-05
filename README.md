# INSIDER EXECUTOR v4.7

Central de scripts in-game inspirada no layout do Xeno, com marca própria Insider.

**Made by:** @tiktoklucas._.01  
**Creator:** LucaslcGamer12

## Interface

- **Dashboard:** links do projeto, versão, novidades e créditos.
- **Identidade visual:** símbolo original Insider em prata e dourado, usado no topbar, na barra lateral e no botão flutuante de reabertura.
- **Executor:** editor Luau com várias abas, numeração de linhas, Execute, Clear, Kill Roblox (limitação informativa), Save, Open e Attach (identificação da sessão atual).
- **Script Hub:** catálogo público ScriptBlox com busca, cards com imagens/metadados, paginação, filtro Verified, Universal, Patched, Key system, Script type, Game/PlaceId, Owner, ordenação e direção.
- **Client Manager:** lista de jogadores da sessão, avatar, nome, experiência atual e PlaceId. A lupa abre o Script Hub já filtrado pelo PlaceId da experiência atual.
- **Settings:** abas General, Integrations, Startup, Appearance e Window.
- **Renomear abas:** botão de lápis em cada aba, duplo clique no nome ou tecla F2 na aba ativa. Os nomes renomeados também são usados ao salvar os scripts.
- Animações suaves na troca de páginas, seleção/entrada/fechamento de abas, hover de botões, abertura de filtros, notificações e minimização/restauração/expansão da janela.
- Janela arrastável, minimizável, expansível e alternável com RightShift.
- Temas de destaque e console de saída.
- Controles com rótulos textuais limpos, sem pictogramas genéricos.

## Logo

O PNG aprovado está embutido em `Insider.lua` e também disponível em `assets/insider-logo.png`. O script grava o arquivo com `writefile` e executa `getcustomasset`/ `getsynasset` em uma tarefa separada, pois alguns executores sincronizam o sistema de arquivos virtual de forma assíncrona. Depois de obter a URI local, a imagem é aplicada ao topbar, à barra lateral e ao botão flutuante.

Se o executor não disponibilizar essas APIs, ou se o registro falhar, o Insider mostra uma mensagem de erro específica no Output e na interface.

## Loadstring

Em um executor compatível com \`loadstring\` e HTTP:

\`\`\`lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lucaslcloux12-del/Insider-Executor/main/Insider.lua"))()
\`\`\`

## ScriptBlox: integração real

O Script Hub usa os endpoints públicos oficiais documentados pelo ScriptBlox:

- Busca: \`/api/script/search\`
- Catálogo/fetch: \`/api/script/fetch\`
- Código raw de um script: \`/api/script/raw/:script\`

Parâmetros usados: \`q\`, \`page\`, \`max\`, \`mode\`, \`patched\`, \`key\`, \`universal\`, \`verified\`, \`sortBy\`, \`order\`, \`owner\` e \`placeId\`.

Documentação: https://docs.scriptblox.com/docs/scripts/search  
Filtros de catálogo: https://docs.scriptblox.com/docs/scripts/fetch  
Código individual: https://docs.scriptblox.com/docs/scripts/individual

O Script Hub pede no máximo 20 resultados por página, respeitando o limite documentado. Use **Load more scripts** para avançar.

## Lupa do Client Manager

Todos os jogadores listados pelo Client Manager estão na mesma sessão/servidor Roblox, portanto compartilham o PlaceId da experiência. Ao clicar na lupa de uma linha, o Insider:

1. Abre a seção Script Hub.
2. Aplica o PlaceId atual como filtro de jogo.
3. Busca os scripts publicados no ScriptBlox para essa experiência.

O cliente não consegue consultar scripts privados, códigos locais ou a atividade de executores de outros jogadores. A busca é pelo catálogo público do ScriptBlox para a experiência atual, não por arquivos privados de cada jogador.

## Compatibilidade e limitações

O Insider usa APIs padrão de interface do Roblox e detecta funções opcionais do executor quando presentes:

- HTTP: \`request\`, \`http_request\`, \`syn.request\` ou \`game:HttpGet\`.
- Execução: \`loadstring\`.
- Arquivos: \`writefile\`, \`readfile\`, \`listfiles\` e \`makefolder\`.
- Clipboard: \`setclipboard\` ou \`toclipboard\`.
- Identificação: \`identifyexecutor\` ou \`getexecutorname\`.

Essas funções variam entre executores. As miniaturas tentam carregar pela URL e, quando o executor oferece `writefile` + `getcustomasset`/`getsynasset`, são armazenadas em `Insider/cache` para exibição local. Se essas funções não existirem, a miniatura pode não aparecer, mas os dados textuais permanecem disponíveis.

**Attach** identifica o executor na sessão que já está rodando; não injeta outro processo. **Kill Roblox** não encerra o processo do sistema operacional, pois uma interface dentro do cliente não tem essa permissão. **Always on Top** no nível do desktop é controlado pelo aplicativo executor, não por um ScreenGui.

## Segurança

Scripts do catálogo são enviados por terceiros. Revise o código antes de executar. Scripts podem depender de APIs específicas do executor ou deixar de funcionar quando o jogo/serviço muda. A disponibilidade e os limites da API do ScriptBlox são controlados pelo próprio serviço.


## Renderização da marca

O símbolo Insider em prata e dourado é desenhado diretamente com elementos nativos da interface Roblox, no topbar, na barra lateral e no botão flutuante. A renderização não depende de download, `writefile`, `getcustomasset` ou `getsynasset`, então o desenho aparece mesmo em executores sem suporte a assets locais. O PNG de referência também está em `assets/insider-logo.png`.
