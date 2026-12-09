# Mira, construção e combate

`voxel_targeting.gd` localiza blocos e mantém a face atingida separada da face de colocação. No modo cursor usado pela demo, o centro do topo seleciona a célula de cima e suas bordas apontam para as laterais conforme `side_edge_width`. Se o raio atingir diretamente uma lateral, a colocação segue essa face, com uma faixa inferior configurável para selecionar a base. As faixas usam coordenadas locais da célula. Enquanto o atalho de construção por camada estiver pressionado (F por padrão), a demo projeta o cursor na camada dos pés.

Quando `side_edge_width` está ativo, mirar na borda do topo com um vizinho sólido na lateral pode selecionar a célula acima desse vizinho. A prévia e a colocação usam esse mesmo destino e passam pelas validações normais de alcance, ocupação e colisão. A opção `place_over_side_neighbor` controla esse comportamento.

`voxel_targeting_config.gd` configura alcance, faixas das bordas, prioridade dos cantos, estabilidade da seleção e aparência da prévia. `voxel_construction_config.gd` configura o modo por camada. `voxel_target_view.gd` apresenta o alvo e reutiliza a geometria da prévia. `voxel_placement_ghost.gdshader` desenha a peça com suas texturas, e `voxel_placement_outline.gdshader` marca a base da célula de destino mesmo através de paredes.

A mira usa o comprimento do raio da câmera para detectar o alvo visível e mede o alcance de interação a partir do jogador. A View projeta um contorno reutilizável na interface quando o alvo está fora do alcance ou uma colisão impede a interação, inclusive através do recorte de paredes. A cor é configurada em `out_of_range_color`.

Na mineração, a mira alcança os vizinhos em todas as direções. Para um bloco recortado pelo shader ou um obstáculo junto ao jogador, o raio de interação confirma o primeiro colisor do terreno, respeitando o alcance. A View desenha o contorno da face mesmo quando ela está recortada.

A seleção usa a mesma projeção do cursor dentro e fora de valas. O alcance continua a definir a cor do contorno.

A View carrega os dois shaders desta pasta do addon.

Na demo, o modo por camada preserva a visibilidade normal do terreno.

A seleção de objetos mineráveis consulta o componente `Breakable` da definição compartilhada. A mira aceita os pixels visíveis do sprite ou o topo da célula de apoio, dando prioridade ao objeto sobre esse topo. Ambos passam pela mesma verificação de alcance e obstrução. As laterais da célula continuam selecionáveis.

A checagem de colocação aceita uma máscara física adicional para bloquear células ocupadas por atores móveis. A demonstração inclui a camada da fauna nessa checagem.

Para armas corpo a corpo, `VoxelTargeting` projeta o cursor no plano do golpe e orienta o arco para a forma atingível sob a mira, quando visível. Durante a janela ativa, amostra uma caixa orientada no arco, respeita altura, alcance e colisões do terreno e dos objetos, e devolve contatos de corpos que implementam `take_damage(amount, source_position) -> bool`. O chamador mantém os alvos já atingidos no golpe.

`voxel_rotation_control.gd` resolve a orientação da prévia e a rotação de um bloco do tipo equipado, respeitando o alcance da mira e o intervalo do componente.

`voxel_conveyor_drag.gd` estende uma linha horizontal por células adjacentes e orienta cada peça para a próxima. O chamador fornece a validação e a colocação de cada peça. A projeção do raio na camada inicial mantém o destino estável durante o arraste. A View reaproveita o contorno de tela para indicar a célula de destino, em vermelho quando ela está indisponível.
