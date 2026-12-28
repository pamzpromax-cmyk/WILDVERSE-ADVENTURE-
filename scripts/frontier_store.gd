extends Control

const CREDIT_ITEMS := [
	{"key": "Picnic baskets", "title": "PICNIC BASKET", "cost": 25, "quantity": 1, "description": "Take a picnic to the town viewpoint with Mira."},
	{"key": "Medkits", "title": "FIRST AID KIT", "cost": 30, "quantity": 1, "description": "Restore health during long expeditions."},
	{"key": "Arrows", "title": "ARROW BUNDLE", "cost": 12, "quantity": 10, "description": "Ten arrows for the field bow."},
	{"key": "Stun Rifle Cells", "title": "ENERGY CELL CRATE", "cost": 20, "quantity": 10, "description": "Ten cells for the stun rifle and sidearm."}
]

const PREMIUM_ITEMS := [
	{"title": "HORSE BREED COLLECTION", "price": "$2.99", "description": "Chestnut, black, grey and palomino horse variations."},
	{"title": "WESTERN SADDLE & TACK PACK", "price": "$1.99", "description": "Premium saddles, bridles, blankets and stable decorations."},
	{"title": "SAFARI 4X4 VEHICLE PACK", "price": "$3.99", "description": "Additional off-road utility vehicles and paint finishes."},
	{"title": "RALLY CAR GARAGE", "price": "$3.99", "description": "Rally cars, gravel tyres, liveries and racing garage props."},
	{"title": "CLASSIC MOTOR COLLECTION", "price": "$3.99", "description": "Classic touring cars, vintage coupes and retro paint finishes."},
	{"title": "SPORTS & SUPERCAR COLLECTION", "price": "$4.99", "description": "Performance road cars, sports coupes and premium paint styles."},
	{"title": "FRONTIER TRUCK & PICKUP PACK", "price": "$3.49", "description": "Utility trucks, pickups, cargo bodies and off-road variants."},
	{"title": "RIVERCRAFT COLLECTION", "price": "$2.99", "description": "Rescue boats, speedboats and personal watercraft."},
	{"title": "AIRCRAFT HANGAR PACK", "price": "$4.99", "description": "Light aircraft, helicopters and utility aircraft."},
	{"title": "FRONTIER HOME COLLECTION", "price": "$2.99", "description": "Cabins, ranch homes, interiors and furniture styles."},
	{"title": "TOWNHOUSE & ESTATE PACK", "price": "$3.99", "description": "Townhomes, larger estate homes, gardens and gates."},
	{"title": "SALOON & NIGHTLIFE INTERIORS", "price": "$2.49", "description": "Saloon, cafe, dance hall and social venue interiors."},
	{"title": "EXPLORER WARDROBE", "price": "$1.99", "description": "Field outfits, jackets, boots and accessories."},
	{"title": "FRONTIER SOCIAL STORIES", "price": "$2.99", "description": "Additional friendship, picnic and non-explicit adult date storylines."}
]

@onready var wallet_label: Label = $Page/Content/Wallet
@onready var status_label: Label = $Page/Content/Status
@onready var credit_list: VBoxContainer = $Page/Content/SupplyScroll/SupplyList
@onready var premium_list: VBoxContainer = $Page/Content/PremiumScroll/PremiumList

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/BackButton.pressed.connect(_go_back)
	_build_credit_items()
	_build_premium_items()
	_refresh_wallet()

func _build_credit_items() -> void:
	for item in CREDIT_ITEMS:
		var row := PanelContainer.new()
		var layout := HBoxContainer.new()
		layout.add_theme_constant_override("separation", 12)
		row.add_child(layout)
		var description := Label.new()
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.text = str(item.title) + " — " + str(item.description) + "\nPRICE: " + str(item.cost) + " CR  |  QTY: " + str(item.quantity)
		layout.add_child(description)
		var button := Button.new()
		button.custom_minimum_size = Vector2(170, 48)
		button.text = "BUY " + str(item.cost) + " CR"
		layout.add_child(button)
		var item_key := str(item.key)
		var cost := int(item.cost)
		var quantity := int(item.quantity)
		button.pressed.connect(func(): _buy_credit_item(item_key, cost, quantity))
		credit_list.add_child(row)

func _build_premium_items() -> void:
	for item in PREMIUM_ITEMS:
		var row := PanelContainer.new()
		var layout := HBoxContainer.new()
		layout.add_theme_constant_override("separation", 12)
		row.add_child(layout)
		var description := Label.new()
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.text = str(item.title) + "  |  " + str(item.price) + "\n" + str(item.description) + "\nPROPOSED USD PRICE — NOT YET FOR SALE"
		layout.add_child(description)
		var button := Button.new()
		button.custom_minimum_size = Vector2(190, 48)
		button.text = "COMING SOON"
		button.disabled = true
		layout.add_child(button)
		premium_list.add_child(row)

func _buy_credit_item(item_key: String, cost: int, quantity: int) -> void:
	if GameState.purchase_with_credits(item_key, cost, quantity):
		status_label.text = "PURCHASED: " + item_key + " x" + str(quantity) + "."
	else:
		status_label.text = "NOT ENOUGH CREDITS. COMPLETE MISSIONS AND FIELD CONTRACTS."
	_refresh_wallet()

func _refresh_wallet() -> void:
	wallet_label.text = "YOUR WALLET: " + str(GameState.credits) + " CR"

func _go_back() -> void:
	var destination := GameState.return_scene_path
	if destination.is_empty():
		destination = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file(destination)
