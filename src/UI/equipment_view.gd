extends HBoxContainer

const Grid = preload("res://src/UI/equipment_grid.gd")
const Category = LoadoutEquipment.Category

const ARMOR_SLOTS := {
	Category.HELMET: {"label": "Capacete", "icon_id": &"core:stone_helmet"},
	Category.CHEST: {"label": "Peitoral", "icon_id": &"core:stone_chest"},
	Category.LEGS: {"label": "Calças", "icon_id": &"core:stone_leggings"},
	Category.BOOTS: {"label": "Botas", "icon_id": &"core:stone_boots"},
}


func configure(loadout: PlayerLoadout, inventory: SlotInventory, texture: Callable) -> void:
	for category: int in ARMOR_SLOTS:
		var appearance: Dictionary = ARMOR_SLOTS[category]
		var slot := Grid.new()
		slot.tooltip_text = appearance.label
		slot.empty_icon = texture.call(appearance.icon_id) as Texture2D
		%Armor.add_child(slot)
		slot.configure(loadout, inventory, texture, category)
	var grid := Grid.new()
	%GridScroll.add_child(grid)
	grid.configure(loadout, inventory, texture)
