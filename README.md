# 🚀 Script Delta Hub

Repositório dedicado a scripts em Lua otimizados para uso no executor Delta em dispositivos móveis. **Atenção:** Todos os scripts abaixo funcionam de forma universal em **todos os jogos do Roblox**!

💡 Ideias e Reporte de Bugs
​Tem alguma sugestão de melhoria, quer dar uma ideia para um novo script ou encontrou algum bug/problema?

​Abra uma Issue aqui mesmo no repositório do GitHub relatando o que aconteceu ou o que gostaria de ver nos próximosupdates!



loadstring(game:HttpGet("https://raw.githubusercontent.com/LORDths123/script-delta/refs/heads/main/SilentAim%20HK.lua"))()

Como funciona o SilentAim HK.lua
​Serviços e ambiente (Players, Workspace, RunService, UserInputService, CoreGui): pega os serviços principais do jogo e resolve onde colocar a interface (getUiParent() tenta gethui() ou CoreGui, com fallback para PlayerGui).
​Estado central (state): guarda as opções ativas (silentEnabled, fovEnabled, espEnabled, wallCheck, ignoreTeam, fovRadius, fovMin, fovMax, fovStep, prediction, maxRange, targetPart, colorIndex, panelOpen) para você ligar/desligar ou ajustar sem recarregar tudo.
​Interface e círculo de FOV (screenGui, toggleBtn, cfgBtn, panel, fovCircle): cria o botão principal arrastável (que liga e desliga FOV + HK juntos), o botão AJUSTES que abre o painel, e o círculo de FOV centralizado com IgnoreGuiInset = true e escala pela altura da tela (ViewportSize.Y / 720).
​ESP por Highlight (espFolder, espMap, syncEspPlayer, refreshAllEsp): cria destaques visuais nos personagens dos jogadores quando o espEnabled está ligado, respeitando time (ignoreTeam) e cor escolhida, e atualiza ao entrar, renascer ou sair do jogo.
​Checagem de alvo e parede (scanTarget, isClearShot): a cada 0.05s (fora do hook, para não travar), procura o jogador vivo dentro do alcance e dentro do raio de FOV na tela, aplica prediction na velocidade do alvo e, se wallCheck estiver ativo, faz um workspace:Raycast da câmera até o alvo ignorando seu personagem.
​Hook no __namecall (installHKHook): intercepta chamadas de Raycast e FindPartOnRay* no Workspace feitas pelo jogo (not checkCallerFn()) e aponta a direção do raio para o alvo em cache, usando a trava inHook para evitar loop infinito e queda do jogo.
​Painel com - e + e cores (makeRowButton, makeStepRow, syncLabels): permite ajustar o FOV Raio para mais e para menos (- / +), trocar prediction, alternar Head / HumanoidRootPart, WallCheck, Ignorar Time, ESP e ciclar entre as 6 cores de FOV e ESP.
​Como colar sem erro
​1. Abra o arquivo SilentAim HK.lua no seu editor ou direto no GitHub (LORDths123/script-delta).
​2. Selecione o conteúdo antigo inteiro (Ctrl + A) e cole (Ctrl + V) o código completo com --!strict na linha 1, sem deixar sobras de texto solto no final.
​3. Salve e faça commit no branch main para o link raw ([https://raw.githubusercontent.com/LORDths123/script-delta/refs/heads/main/SilentAim%20HK.lua](https://raw.githubusercontent.com/LORDths123/script-delta/refs/heads/main/SilentAim%20HK.lua)) já puxar a versão atualizada.
​Auditoria técnica
​Contagem de linhas e integridade: Explicação estruturada cobrindo todos os módulos do SilentAim HK.lua (UI, FOV, ESP, varredura com wallCheck, hook __namecall e controles -/+), sem trechos omitidos ou placeholders.
​Estabilidade e limpeza de recursos: Destaca as proteções já presentes no script (inHook, cache em 0.05s, RaycastParams reutilizado, IgnoreGuiInset = true e sincronização de Highlight em CharacterAdded / PlayerRemoving).
​Riscos de borda e próximos passos: Se ao colar no editor ficar alguma linha fora do lugar ou faltar um end, o Luau aponta erro de sintaxe logo na compilação; o próximo passo é colar, salvar no Git e testar com o seu executável.
