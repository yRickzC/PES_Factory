# Inventário

Modelo de itens e armazenamento. `inventory_item.gd` define itens, `inventory_settings.gd` configura capacidade, `slot_inventory.gd` guarda e move pilhas e `slot_hotbar.gd` expõe uma faixa de acesso rápido do mesmo inventário.

As operações de inventário tratam IDs legados e canônicos como o mesmo item.

Um item pode referenciar um bloco para construção em `block_id` ou uma entidade decorativa em `entity_id`, como as flores plantáveis.

O campo opcional `equipment` associa o item a um equipamento de mão. A Hotbar fornece o item ativo para a sessão equipar no ator.

`SlotInventory` usa o mesmo critério para validar e aplicar a soltura. Itens iguais empilham até o limite, e itens diferentes trocam de slot com suas pilhas completas.

O campo `wearable` associa o item a uma armadura ou módulo Bumbles. `InventorySettings.bumbles_size` define a grade, com padrão de 6×6 e até 24 células por eixo. `SlotInventory` permite inserir a peça desequipada em um slot escolhido ou trocar a peça por um item compatível que ocupe o slot sozinho.

O catálogo **Inventário** do editor LDK lista as definições de itens registradas para o contexto de edição.

`SlotInventory` exporta as pilhas ocupadas com IDs estáveis e valida o snapshot antes de restaurar seus slots.

`InventoryItem.rotatable` habilita a rotação da prévia quando a definição do bloco também oferece o componente.
