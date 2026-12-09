# Core do LDK

`Content/` descobre e carrega pacotes e publica o banco de definições compartilhadas e tipos de componentes. `Crafting/` planeja e processa receitas. `Inventory/` mantém itens e slots. `Equipment/` contém equipamentos de mão, ações de ferramenta e arma, efeitos visuais e a máquina de estados de atores. `Settings/` aplica preferências e atalhos configuráveis. `UI/editor/` gerencia a visualização de Resources, a edição visual de blocos e as preferências por contexto. `Voxel/` implementa terreno, presets visuais e consultas físicas para interação e ataques. `World/` contém a configuração, a sessão e a persistência transacional por região.

`Wildlife/` ativa fauna temporária do registro de entidades em regiões carregadas e traduz seus estados em poses do componente de sprites de `World/`.

`HitFeedback/` compartilha os parâmetros de impacto, o empurrão e a apresentação de dano entre os atores.

`Equipment/` também define armaduras, posicionamento de módulos Bumbles em grade e bônus de atributos.

`Voxel/Transport/` simula e renderiza o transporte centralizado. `Content/` inclui a definição reutilizável de rotação para itens e blocos.
