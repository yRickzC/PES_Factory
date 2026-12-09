# Transporte voxel

`voxel_conveyor_network.gd` agrupa as esteiras carregadas por chunk, avança os itens ativos em arrays compactos e atualiza conexões em mudanças de topologia. Uma célula carrega até um item e aguarda se a saída estiver ocupada. Cargas descarregadas pelo streaming pausam e conservam o progresso. Os saves usam o ID estável do item e sua posição na esteira.

`voxel_conveyor_view.gd` apresenta as cargas em lotes MultiMesh por tipo de item.
