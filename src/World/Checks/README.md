# Verificações do mundo

`voxel_check.gd` reúne verificações do terreno, inventário, crafting e interação, incluindo as seis faces de construção, a estabilidade nas bordas e a seleção por camada. `landmark_blocks.gd`, `landmark_generator.gd` e `landmark_placement.gd` preparam terreno fixo e marcos para os cenários de integração. O cabeçalho do script indica o comando de execução manual.

A verificação da mira em terreno plano cobre o centro, as quatro bordas com vizinhos sólidos e uma lateral livre na mesma altura. A verificação de faces também cobre impactos diretos próximos à borda vertical de uma lateral.

As verificações da mira cobrem o alvo visível fora do alcance ou com o caminho de interação bloqueado, o retorno ao destaque normal, o raio sem impacto e o destino distante na construção por camada.

As verificações de recorte cobrem o contato com paredes de dois blocos, o corredor de cinco células na direção da câmera, a mineração dos quatro lados e do piso. A verificação da vala confirma que a mira segue o cursor e mantém o contorno fora de alcance.

A verificação do inventário abre a bolsa pelo atalho, confirma que cliques preservam a pilha na origem e exercita a soltura com os dados tipados do arraste. Ela também cobre a troca de pilhas diferentes e confere as quantidades após trocar, transferir e consumir itens.

A verificação de mineração da árvore confere a recompensa de quatro a oito troncos e a preservação do bloco de suporte mesmo após manter o golpe. As verificações de flores cobrem o vínculo entre a entidade e o item de cada cor, o replantio na mesma célula, a retenção após descarregar o chunk e a rejeição de ações duplicadas.

A verificação da picareta cobre equipar pela Hotbar, interromper o balanço ao trocar de slot, aplicar dano uma vez no impacto e retornar a Walk e Idle.

As verificações integram os módulos do LDK com a cena da demonstração. Os PCKs temporários exercitam dependências, conflito, versão, escopo de montagem, compatibilidade de IDs e o compartilhamento de biomas, receitas e componentes.

`save_check.gd` valida mineração, construção, plantio, inventário, Hotbar, equipamento, HP, posição e retomada do crafting em processos separados. Também cobre a gravação ao descarregar um chunk, o autosave, a ausência de fauna temporária no save, estados esparsos de componentes, recuperação de uma revisão interrompida e migração de `state.dat`. O horário é conferido na reabertura após o fechamento da janela, na recuperação do autosave e após sair pelo menu.

A verificação instala um capacete pelo slot tipado de armadura e um módulo Bumbles pela célula da grade, rejeita sobreposição e posições fora da grade e move o módulo antes de salvar. Ao reabrir, confere as posições, a vida e a mana, depois devolve o módulo à bolsa e verifica a remoção de seus bônus.

Execute na raiz com Godot disponível no PATH. O teste usa uma pasta separada em `.godot/`.

```powershell
$env:APPDATA = Join-Path $PWD '.godot/save-check-home'
New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
foreach ($phase in @('write', 'read', 'recover', 'legacy')) {
    godot --headless --path . --max-fps 120 --script res://src/World/Checks/save_check.gd -- $phase
    if ($LASTEXITCODE -ne 0) { break }
}
```
