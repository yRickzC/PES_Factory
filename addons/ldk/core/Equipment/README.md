# Equipamentos

## Armadura e Bumbles

`LoadoutEquipment` define categoria, descrição, dimensões e componentes `EquipmentAttributeBonus` de um `InventoryItem.wearable`. Capacete, peitoral, calças e botas ocupam seus slots próprios. Os Bumbles usam dimensões retangulares e uma posição na grade. Os bônus `max_hp` e `max_mana` são somados aos atributos base enquanto a peça está instalada.

`PlayerLoadout` indexa as peças instaladas por `Vector2i`. A armadura usa a coluna reservada −1 e os Bumbles usam a célula superior esquerda na grade. O sistema valida categoria, limites e sobreposição, transfere uma unidade por operação e sinaliza mudanças. O save mantém pares de categoria ou célula e ID estável do item, resolvidos pelo catálogo na restauração.

No arraste, uma peça instalada pode ser trocada por outra compatível quando o slot de armazenamento contém uma única unidade. Na grade, os dois módulos precisam caber nas posições resultantes, livres de sobreposição.

## Equipamento de mão

`HandEquipment` reúne os Resources `EquipmentAction` e `HandEquipmentVisual`. A ação configura duração, ponto de impacto, intervalo entre ataques, movimento e repetição. A aparência configura a textura, o ponto de empunhadura e a pose da mão. `VoxelMiningTool` define o trabalho de mineração por impacto. `MeleeWeapon` define dano, alcance, arco, janela ativa, tolerância a cliques antecipados e máscara física dos alvos.

`ActorStateMachine` mantém o estado e o tempo por ator. No jogador, Idle, Walk e Run são escolhidos pela movimentação e pelo comando de corrida. Attack continua registrando a locomoção solicitada para retomá-la na saída. `impacted` sinaliza o primeiro impacto e `impact_window` informa o trecho ativo percorrido no tick. A fauna reutiliza o relógio e as transições para Idle, Wander, Forage, Flee e Dead. O hitstop suspende localmente o avanço do estado e do cooldown.

`MeleeEffects` configura as texturas, cores, dimensões e duração dos efeitos. `MeleeEffectView` usa o relógio do ataque para desenhar o rastro e mantém o tempo das faíscas durante o hitstop. `MeleeWeapon.hit_feedback` configura a pausa, o recuo e o tremor do atacante em contatos confirmados.

Para cadastrar outro equipamento, associe um `HandEquipment` a um `InventoryItem` e registre o item no manifesto. Outra arma corpo a corpo pode usar `MeleeWeapon` com seus próprios valores e aparência.
