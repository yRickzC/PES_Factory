# Interface do jogo

`inventory.tscn` e `inventory_slot_button.gd` apresentam os slots. `demo_inventory.gd`, `demo_hotbar.gd` e `demo_crafting.gd` ligam o inventário, a barra e o registro de receitas à interface. `crafting_queue_view.gd` apresenta a fila. As configurações da UI ficam nos `.tres` desta pasta. Os ícones vêm do pacote, e a inicialização e o menu ficam em `Menu/`.

A barra rápida mostra os ícones e o slot selecionado. A quantidade aparece apenas para itens empilháveis, tanto na bolsa quanto na barra rápida. **I** abre ou fecha o inventário por padrão. O botão de fechar exibe o atalho configurado. Na bolsa, use **Tab**, **Shift + Tab** ou **setas** para navegar. Clique ou pressione **Enter** para selecionar um slot. `hotbar.tres` configura a apresentação da barra. Os atalhos ficam em `src/Settings/`.

`demo_inventory.gd` informa ao mundo quando o mouse está sobre a barra rápida ou no espaço logo abaixo dela.

`world_statistics_view.gd` exibe as coordenadas do bloco ocupado pelo jogador e a hora do dia no canto superior esquerdo. O painel fica oculto e para de consultar a sessão enquanto a bolsa ou a pausa estiver aberta ou a opção estiver desativada.

`player_status_view.tscn` e `player_status_view.gd` exibem vida e mana no canto superior direito. `player_status_meter.gd` desenha as barras segmentadas com a moldura dos slots do inventário e ícones em pixel art, um coração vermelho e uma chama azul. A sessão informa os valores atuais e máximos e oculta as barras enquanto a bolsa ou a pausa estiver aberta.

Para mover itens na bolsa ou na barra rápida, arraste e solte. Um slot vazio recebe a pilha inteira e itens diferentes trocam de slot com suas quantidades. Itens iguais empilham até o limite, e o excedente fica na origem. `inventory_drag.gd` compartilha a origem tipada do item entre os slots e os equipamentos.

Na aba **Crafting**, um clique ou o foco pelo teclado mostra os detalhes da receita. Dê um clique duplo ou pressione **Enter** na receita em foco para enfileirar um lote. Pressione **Enter** em um pedido em foco para cancelá-lo. As receitas de armadura, ferramentas e Bumbles ficam na categoria **Equipamentos** da fabricação.

As abas **Crafting** e **Equipamentos** ficam no cabeçalho, na mesma linha do título **Inventário**. Na aba **Equipamentos**, `equipment_view.gd` organiza os quatro slots de armadura e a grade Bumbles. Os slots vazios reaproveitam os ícones de armadura do pacote nativo e mostram o nome da categoria ao passar o mouse. `equipment_grid.gd` desenha as peças, mostra tamanho e bônus e destaca em verde ou vermelho as células durante a soltura. Arraste peças entre a bolsa, a Hotbar e o painel ou reorganize os módulos dentro da grade. O tamanho padrão de 6×6 pode ser alterado em `inventory_settings.tres`.

Solte sobre um equipamento para trocá-lo quando ambas as peças couberem nas novas posições. A troca com a bolsa ou a barra rápida requer uma única unidade no slot de armazenamento.
