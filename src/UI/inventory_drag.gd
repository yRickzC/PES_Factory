extends RefCounted
## Dados internos da transferência entre bolsa, barra rápida e equipamentos.

var item: InventoryItem
var inventory: SlotInventory
var slot := -1
var loadout: PlayerLoadout
var anchor := PlayerLoadout.NO_ANCHOR
var grab_offset := Vector2i.ZERO
