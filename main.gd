extends Node2D

const MAX_CURRENCY := 999999999
const PLAYER_X := 105.0
const ENEMY_X := 855.0
const LANE_Y := 355.0
const UNIT_STATS := {
    "Knight": {"hp": 125.0, "damage": 22, "speed": 25.0, "range": 48.0, "cooldown": 0.95, "color": Color(0.22, 0.62, 1.0)},
    "Archer": {"hp": 82.0, "damage": 15, "speed": 19.0, "range": 205.0, "cooldown": 1.25, "color": Color(0.25, 0.9, 0.48)},
    "Mage": {"hp": 72.0, "damage": 31, "speed": 16.0, "range": 155.0, "cooldown": 1.65, "color": Color(0.72, 0.38, 1.0)},
    "Raider": {"hp": 105.0, "damage": 18, "speed": 25.0, "range": 48.0, "cooldown": 1.0, "color": Color(1.0, 0.32, 0.25)},
    "Brute": {"hp": 175.0, "damage": 28, "speed": 15.0, "range": 52.0, "cooldown": 1.25, "color": Color(0.8, 0.22, 0.18)},
    "Scout": {"hp": 78.0, "damage": 13, "speed": 34.0, "range": 44.0, "cooldown": 0.8, "color": Color(1.0, 0.58, 0.22)}
}


const HERO_CATALOG := {
    "Bram": {"grade": "COMMON", "hp": 1.05, "damage": 1.04, "color": Color("#9CA3AF"), "skill": "Rally Heal"},
    "Lina": {"grade": "COMMON", "hp": 1.02, "damage": 1.06, "color": Color("#9CA3AF"), "skill": "Rally Heal"},
    "Kael": {"grade": "RARE", "hp": 1.10, "damage": 1.12, "color": Color("#38A8FF"), "skill": "Swift Rally"},
    "Sylvi": {"grade": "RARE", "hp": 1.08, "damage": 1.14, "color": Color("#38A8FF"), "skill": "Swift Rally"},
    "Darius": {"grade": "EPIC", "hp": 1.16, "damage": 1.20, "color": Color("#A855F7"), "skill": "Arcane Blast"},
    "Nyra": {"grade": "EPIC", "hp": 1.13, "damage": 1.24, "color": Color("#A855F7"), "skill": "Arcane Blast"},
    "Aurex": {"grade": "MASTER", "hp": 1.23, "damage": 1.28, "color": Color("#F59E0B"), "skill": "Arcane Blast"},
    "Vesper": {"grade": "MASTER", "hp": 1.20, "damage": 1.32, "color": Color("#F59E0B"), "skill": "Arcane Blast"},
    "Solara": {"grade": "LEGEND", "hp": 1.30, "damage": 1.40, "color": Color("#F97316"), "skill": "Divine Strike"},
    "Draven": {"grade": "LEGEND", "hp": 1.36, "damage": 1.36, "color": Color("#F97316"), "skill": "Divine Strike"},
    "Aetherion": {"grade": "GOD", "hp": 1.48, "damage": 1.55, "color": Color("#EF4444"), "skill": "Divine Strike"},
    "Nyx": {"grade": "GOD", "hp": 1.42, "damage": 1.62, "color": Color("#EF4444"), "skill": "Divine Strike"}
}
const GRADE_ORDER := ["COMMON", "RARE", "EPIC", "MASTER", "LEGEND", "GOD"]
const GRADE_CHANCES := [
    {"grade": "COMMON", "weight": 50.0},
    {"grade": "RARE", "weight": 25.0},
    {"grade": "EPIC", "weight": 14.0},
    {"grade": "MASTER", "weight": 7.0},
    {"grade": "LEGEND", "weight": 3.5},
    {"grade": "GOD", "weight": 0.5}
]

var coins := MAX_CURRENCY
var gems := MAX_CURRENCY
var player_castle_hp := 100
var enemy_castle_hp := 100
var units: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var enemy_clock := 2.0
var game_over := false
var paused := false
var result_text := ""
var wave := 1
var hud: CanvasLayer
var status_label: Label
var coins_label: Label
var gems_label: Label
var wave_label: Label
var hero_panel: PanelContainer
var hero_rows: VBoxContainer
var hero_info: Label
var skill_button: Button
var skill_cooldown := 0.0
var hero_panel_open := false
var owned_heroes: Dictionary = {"Bram": 1}
var equipped_hero := "Bram"

func _ready() -> void:
    randomize()
    _build_hud()
    _load_progress()
    _refresh_hero_panel()
    queue_redraw()

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)

    var top := HBoxContainer.new()
    top.position = Vector2(18, 12)
    top.add_theme_constant_override("separation", 20)
    hud.add_child(top)
    coins_label = _make_label(20, Color(1.0, 0.84, 0.32))
    gems_label = _make_label(20, Color(0.48, 0.9, 1.0))
    wave_label = _make_label(20, Color.WHITE)
    top.add_child(coins_label)
    top.add_child(gems_label)
    top.add_child(wave_label)

    status_label = _make_label(20, Color.WHITE)
    status_label.position = Vector2(300, 48)
    status_label.size = Vector2(360, 32)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hud.add_child(status_label)

    var controls := HBoxContainer.new()
    controls.position = Vector2(18, 472)
    controls.add_theme_constant_override("separation", 5)
    hud.add_child(controls)
    _add_button(controls, "KNIGHT", func(): _spawn_unit("Knight"), Color(0.12, 0.36, 0.62))
    _add_button(controls, "ARCHER", func(): _spawn_unit("Archer"), Color(0.12, 0.42, 0.28))
    _add_button(controls, "MAGE", func(): _spawn_unit("Mage"), Color(0.38, 0.2, 0.58))
    _add_button(controls, "HERO SKILL", _use_hero_skill, Color(0.58, 0.34, 0.12))
    _add_button(controls, "HEROES", _toggle_hero_panel, Color(0.34, 0.25, 0.52))
    _add_button(controls, "PAUSE", _toggle_pause, Color(0.28, 0.31, 0.38))
    _add_button(controls, "RESTART", _restart, Color(0.55, 0.24, 0.18))
    _build_hero_panel()
    _refresh_hud()

func _build_hero_panel() -> void:
    hero_panel = PanelContainer.new()
    hero_panel.position = Vector2(270, 72)
    hero_panel.size = Vector2(420, 370)
    hero_panel.visible = false
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.045, 0.075, 0.97)
    style.border_color = Color("#D5A94B")
    style.set_border_width_all(2)
    style.set_corner_radius_all(12)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    hero_panel.add_theme_stylebox_override("panel", style)
    hud.add_child(hero_panel)

    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 7)
    hero_panel.add_child(col)

    var heading := _make_label(21, Color("#F7D98A"))
    heading.text = "HERO COLLECTION"
    col.add_child(heading)

    hero_info = _make_label(13, Color("#9FE6FF"))
    col.add_child(hero_info)

    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(390, 250)
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(scroll)

    hero_rows = VBoxContainer.new()
    hero_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(hero_rows)

    var summon := Button.new()
    summon.text = "SUMMON HERO  •  FREE (INFINITE GEMS)"
    summon.custom_minimum_size = Vector2(380, 38)
    summon.pressed.connect(_summon_hero)
    col.add_child(summon)

    var close := Button.new()
    close.text = "CLOSE"
    close.custom_minimum_size = Vector2(380, 34)
    close.pressed.connect(_toggle_hero_panel)
    col.add_child(close)
    _refresh_hero_panel()


func _toggle_hero_panel() -> void:
    hero_panel_open = not hero_panel_open
    hero_panel.visible = hero_panel_open
    if hero_panel_open:
        _refresh_hero_panel()


func _refresh_hero_panel() -> void:
    if not is_instance_valid(hero_rows):
        return
    for child in hero_rows.get_children():
        child.queue_free()

    var total_owned := 0
    for hero_name in owned_heroes:
        total_owned += 1

    hero_info.text = "Owned: %d / %d    Equipped: %s" % [total_owned, HERO_CATALOG.size(), equipped_hero]
    for grade in GRADE_ORDER:
        var grade_label := _make_label(15, _grade_color(grade))
        grade_label.text = "— %s —" % grade
        hero_rows.add_child(grade_label)

        for hero_name in HERO_CATALOG:
            var hero: Dictionary = HERO_CATALOG[hero_name]
            if str(hero.grade) != grade:
                continue

            var row := HBoxContainer.new()
            row.add_theme_constant_override("separation", 6)
            hero_rows.add_child(row)

            var owned := owned_heroes.has(hero_name)
            var level := int(owned_heroes.get(hero_name, 0))
            var evo := _evolution_name(level) if owned else "LOCKED"
            var name_label := _make_label(13, _grade_color(grade))
            name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            name_label.text = "%s  Lv.%d  %s" % [hero_name, level, evo] if owned else "%s  •  LOCKED" % hero_name
            row.add_child(name_label)

            if owned:
                var equip_btn := Button.new()
                equip_btn.text = "EQUIPPED" if equipped_hero == hero_name else "EQUIP"
                equip_btn.custom_minimum_size = Vector2(82, 28)
                equip_btn.disabled = equipped_hero == hero_name
                equip_btn.pressed.connect(_equip_hero.bind(hero_name))
                row.add_child(equip_btn)


func _grade_color(grade: String) -> Color:
    for hero_name in HERO_CATALOG:
        var hero: Dictionary = HERO_CATALOG[hero_name]
        if str(hero.grade) == grade:
            return hero.color
    return Color.WHITE


func _evolution_name(level: int) -> String:
    if level >= 50:
        return "ASCENDED"
    if level >= 40:
        return "MYTHIC"
    if level >= 30:
        return "AWAKENED"
    if level >= 20:
        return "EVOLVED"
    if level >= 10:
        return "ASCEND I"
    return "BASE"


func _equip_hero(hero_name: String) -> void:
    if owned_heroes.has(hero_name):
        equipped_hero = hero_name
        _refresh_hero_panel()
        _refresh_hud()
        _save_progress()


func _summon_hero() -> void:
    var roll := randf() * 100.0
    var cumulative := 0.0
    var selected_grade := "COMMON"
    for chance in GRADE_CHANCES:
        cumulative += float(chance.weight)
        if roll <= cumulative:
            selected_grade = str(chance.grade)
            break

    var candidates: Array[String] = []
    for hero_name in HERO_CATALOG:
        var hero: Dictionary = HERO_CATALOG[hero_name]
        if str(hero.grade) == selected_grade:
            candidates.append(hero_name)

    if candidates.is_empty():
        return

    var picked: String = candidates[randi_range(0, candidates.size() - 1)]
    var old_level := int(owned_heroes.get(picked, 0))
    if old_level == 0:
        owned_heroes[picked] = 1
    else:
        owned_heroes[picked] = min(50, old_level + 1)

    hero_info.text = "SUMMONED: %s  •  %s" % [picked, selected_grade]
    _save_progress()
    _refresh_hero_panel()


func _use_hero_skill() -> void:
    if game_over or paused or skill_cooldown > 0.0:
        return

    var hero: Dictionary = HERO_CATALOG.get(equipped_hero, HERO_CATALOG["Bram"])
    var grade := str(hero.grade)
    var level := int(owned_heroes.get(equipped_hero, 1))
    var power := 1.0 + float(level - 1) * 0.025
    var skill_damage := int(22.0 * float(hero.damage) * power)
    var skill_heal := int(16.0 * float(hero.hp) * power)

    # The equipped hero's grade determines the signature battle effect.
    if grade == "COMMON" or grade == "RARE":
        for i in range(units.size()):
            if int(units[i].team) == 0:
                units[i].hp = min(float(units[i].max_hp), float(units[i].hp) + skill_heal)
        effects.append({"from": Vector2(PLAYER_X + 30, LANE_Y - 40), "to": Vector2(PLAYER_X + 150, LANE_Y - 40), "color": _grade_color(grade), "life": 0.45})
        status_label.text = "%s: RALLY HEAL!" % equipped_hero
    elif grade == "EPIC" or grade == "MASTER":
        var hit_count := 0
        for i in range(units.size()):
            if int(units[i].team) == 1:
                units[i].hp = float(units[i].hp) - skill_damage
                hit_count += 1
        enemy_castle_hp = max(0, enemy_castle_hp - int(skill_damage * 0.5))
        effects.append({"from": Vector2(PLAYER_X + 80, LANE_Y - 70), "to": Vector2(ENEMY_X - 40, LANE_Y - 70), "color": _grade_color(grade), "life": 0.5})
        status_label.text = "%s: ARCANE BLAST! (%d hits)" % [equipped_hero, hit_count]
    else:
        for i in range(units.size()):
            if int(units[i].team) == 1:
                units[i].hp = float(units[i].hp) - int(skill_damage * 1.6)
        enemy_castle_hp = max(0, enemy_castle_hp - int(skill_damage * 1.8))
        effects.append({"from": Vector2(PLAYER_X + 100, LANE_Y - 90), "to": Vector2(ENEMY_X - 20, LANE_Y - 90), "color": _grade_color(grade), "life": 0.75})
        status_label.text = "%s: DIVINE STRIKE!" % equipped_hero

    skill_cooldown = 12.0 if grade in ["COMMON", "RARE"] else 16.0 if grade in ["EPIC", "MASTER"] else 20.0
    _refresh_hud()
    queue_redraw()


func _make_label(font_size: int, tint: Color) -> Label:
    var label := Label.new()
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", tint)
    return label

func _add_button(parent: HBoxContainer, caption: String, action: Callable, tint: Color) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(122, 44)
    button.add_theme_font_size_override("font_size", 16)
    button.add_theme_color_override("font_color", Color.WHITE)
    button.add_theme_stylebox_override("normal", _button_style(tint))
    button.add_theme_stylebox_override("hover", _button_style(tint.lightened(0.18)))
    button.add_theme_stylebox_override("pressed", _button_style(tint.darkened(0.18)))
    button.pressed.connect(action)
    parent.add_child(button)
    if caption == "HERO SKILL":
        skill_button = button

func _button_style(tint: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = tint
    style.corner_radius_top_left = 9
    style.corner_radius_top_right = 9
    style.corner_radius_bottom_left = 9
    style.corner_radius_bottom_right = 9
    style.border_width_bottom = 3
    style.border_color = tint.darkened(0.35)
    return style

func _refresh_hud() -> void:
    if is_instance_valid(coins_label):
        coins_label.text = "COINS: ∞"
        gems_label.text = "GEMS: ∞"
        wave_label.text = "WAVE: %d" % wave
        status_label.text = "YOUR CASTLE %d%%     ENEMY %d%%" % [player_castle_hp, enemy_castle_hp]

func _spawn_unit(kind: String) -> void:
    if game_over or paused:
        return
    var s: Dictionary = UNIT_STATS[kind]
    var hero: Dictionary = HERO_CATALOG.get(equipped_hero, HERO_CATALOG["Bram"])
    var hero_level := int(owned_heroes.get(equipped_hero, 1))
    var level_bonus := 1.0 + float(hero_level - 1) * 0.015 + float(hero_level / 10) * 0.025
    var boosted_hp := float(s.hp) * float(hero.hp) * level_bonus
    var boosted_damage := int(float(s.damage) * float(hero.damage) * level_bonus)
    units.append({"team": 0, "kind": kind, "x": 170.0, "hp": boosted_hp, "max_hp": boosted_hp, "damage": boosted_damage, "speed": s.speed, "range": s.range, "cooldown": 0.25, "attack_delay": s.cooldown, "color": s.color})
    queue_redraw()

func _spawn_enemy() -> void:
    var kind := ["Raider", "Brute", "Scout"][randi_range(0, 2)]
    var s: Dictionary = UNIT_STATS[kind]
    var scale := 1.0 + float(wave - 1) * 0.09
    units.append({"team": 1, "kind": kind, "x": 790.0, "hp": s.hp * scale, "max_hp": s.hp * scale, "damage": int(float(s.damage) * scale), "speed": s.speed, "range": s.range, "cooldown": 0.4, "attack_delay": s.cooldown, "color": s.color})

func _process(delta: float) -> void:
    if paused or game_over:
        return
    skill_cooldown = max(0.0, skill_cooldown - delta)
    if is_instance_valid(skill_button):
        skill_button.text = "HERO SKILL" if skill_cooldown <= 0.0 else "SKILL %.0fs" % skill_cooldown
    enemy_clock -= delta
    if enemy_clock <= 0.0:
        _spawn_enemy()
        enemy_clock = max(1.15, 3.8 - float(wave) * 0.13)

    for i in range(units.size() - 1, -1, -1):
        var unit: Dictionary = units[i]
        unit.cooldown = float(unit.cooldown) - delta
        var team := int(unit.team)
        var direction := 1.0 if team == 0 else -1.0
        var castle_x := ENEMY_X if team == 0 else PLAYER_X
        var nearest_index := -1
        var nearest_distance := 99999.0
        for j in range(units.size()):
            if j == i or int(units[j].team) == team:
                continue
            var distance := abs(float(units[j].x) - float(unit.x))
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_index = j

        var attack_range := float(unit.range)
        if nearest_index >= 0 and nearest_distance <= attack_range:
            if float(unit.cooldown) <= 0.0:
                units[nearest_index].hp = float(units[nearest_index].hp) - float(unit.damage)
                effects.append({"from": Vector2(float(unit.x), LANE_Y - 12.0), "to": Vector2(float(units[nearest_index].x), LANE_Y - 12.0), "color": unit.color, "life": 0.16})
                unit.cooldown = float(unit.attack_delay)
        elif abs(castle_x - float(unit.x)) <= attack_range:
            if float(unit.cooldown) <= 0.0:
                if team == 0:
                    enemy_castle_hp = max(0, enemy_castle_hp - int(unit.damage))
                else:
                    player_castle_hp = max(0, player_castle_hp - int(unit.damage))
                effects.append({"from": Vector2(float(unit.x), LANE_Y - 10.0), "to": Vector2(castle_x, LANE_Y - 10.0), "color": unit.color, "life": 0.2})
                unit.cooldown = float(unit.attack_delay)
        else:
            unit.x = float(unit.x) + direction * float(unit.speed) * delta
        units[i] = unit

    for i in range(units.size() - 1, -1, -1):
        if float(units[i].hp) <= 0.0:
            units.remove_at(i)
    for i in range(effects.size() - 1, -1, -1):
        effects[i].life = float(effects[i].life) - delta
        if float(effects[i].life) <= 0.0:
            effects.remove_at(i)

    if enemy_castle_hp <= 0:
        game_over = true
        result_text = "VICTORY!  CASTLE CAPTURED"
        wave += 1
        _save_progress()
    elif player_castle_hp <= 0:
        game_over = true
        result_text = "DEFEAT!  TRY AGAIN"
    _refresh_hud()
    queue_redraw()

func _toggle_pause() -> void:
    if not game_over:
        paused = not paused
        status_label.text = "BATTLE PAUSED" if paused else "YOUR CASTLE %d%%     ENEMY %d%%" % [player_castle_hp, enemy_castle_hp]

func _restart() -> void:
    player_castle_hp = 100
    enemy_castle_hp = 100
    units.clear()
    effects.clear()
    enemy_clock = 2.0
    game_over = false
    paused = false
    result_text = ""
    _refresh_hud()
    queue_redraw()

func _save_progress() -> void:
    var file := FileAccess.open("user://progress.save", FileAccess.WRITE)
    if file:
        file.store_var({"wave": wave, "coins": MAX_CURRENCY, "gems": MAX_CURRENCY, "owned_heroes": owned_heroes, "equipped_hero": equipped_hero})

func _load_progress() -> void:
    if not FileAccess.file_exists("user://progress.save"):
        return
    var file := FileAccess.open("user://progress.save", FileAccess.READ)
    if file == null:
        return
    var data = file.get_var()
    if data is Dictionary:
        wave = max(1, int(data.get("wave", 1)))
        var saved_heroes = data.get("owned_heroes", {"Bram": 1})
        if saved_heroes is Dictionary:
            owned_heroes = saved_heroes
        equipped_hero = str(data.get("equipped_hero", "Bram"))
        if not owned_heroes.has(equipped_hero):
            equipped_hero = "Bram"

func _draw() -> void:
    # Sky, distant hills and a warm sunset
    draw_rect(Rect2(0, 0, 960, 540), Color(0.055, 0.09, 0.16))
    draw_rect(Rect2(0, 0, 960, 270), Color(0.12, 0.2, 0.31))
    draw_circle(Vector2(755, 88), 48, Color(1.0, 0.72, 0.38, 0.95))
    draw_circle(Vector2(755, 88), 62, Color(1.0, 0.68, 0.32, 0.10))
    for x in range(0, 1000, 120):
        var hill_height := 35.0 + float((x * 7) % 55)
        draw_colored_polygon(PackedVector2Array([Vector2(x - 50, 300), Vector2(x + 55, 300 - hill_height), Vector2(x + 150, 300)]), Color(0.12, 0.27, 0.27))
    draw_rect(Rect2(0, 300, 960, 92), Color(0.2, 0.34, 0.23))
    draw_rect(Rect2(0, 385, 960, 155), Color(0.19, 0.13, 0.12))
    draw_rect(Rect2(0, 385, 960, 8), Color(0.58, 0.39, 0.23))
    for x in range(0, 960, 48):
        draw_line(Vector2(x, 394), Vector2(x + 24, 540), Color(0.27, 0.19, 0.16), 1.0)
    _draw_castle(PLAYER_X, true, player_castle_hp)
    _draw_castle(ENEMY_X, false, enemy_castle_hp)
    for effect in effects:
        draw_line(effect.from, effect.to, effect.color, 4.0, true)
    for unit in units:
        _draw_unit(unit)
    if game_over:
        draw_rect(Rect2(170, 175, 620, 130), Color(0.015, 0.025, 0.045, 0.94))
        draw_rect(Rect2(170, 175, 620, 4), Color(1.0, 0.75, 0.3))
        draw_string(ThemeDB.fallback_font, Vector2(245, 250), result_text, HORIZONTAL_ALIGNMENT_LEFT, 520, 28, Color(1.0, 0.85, 0.42))

func _draw_castle(x: float, friendly: bool, hp: int) -> void:
    var main_color := Color(0.2, 0.48, 0.75) if friendly else Color(0.68, 0.2, 0.18)
    var light_color := main_color.lightened(0.22)
    draw_rect(Rect2(x - 47, 270, 94, 120), main_color)
    draw_rect(Rect2(x - 60, 246, 34, 54), light_color)
    draw_rect(Rect2(x + 26, 246, 34, 54), light_color)
    draw_rect(Rect2(x - 18, 230, 36, 54), main_color)
    for offset in [-54, -35, -16, 3, 22, 41]:
        draw_rect(Rect2(x + float(offset), 236, 11, 12), light_color)
    draw_rect(Rect2(x - 13, 330, 26, 60), Color(0.1, 0.07, 0.07))
    draw_circle(Vector2(x, 315), 8, Color(0.95, 0.75, 0.32))
    draw_rect(Rect2(x - 48, 218, 96, 9), Color(0.08, 0.07, 0.08))
    draw_rect(Rect2(x - 48, 218, 96.0 * float(hp) / 100.0, 9), Color(0.28, 0.95, 0.38))

func _draw_unit(unit: Dictionary) -> void:
    var p := Vector2(float(unit.x), LANE_Y)
    var tint: Color = unit.color
    draw_circle(p + Vector2(0, 13), 17, Color(0.02, 0.03, 0.03, 0.35))
    draw_circle(p, 17, tint.darkened(0.25))
    draw_circle(p + Vector2(0, -19), 10, Color(0.94, 0.77, 0.61))
    draw_arc(p + Vector2(0, -20), 11, PI, TAU, 12, tint.lightened(0.3), 4.0)
    if unit.kind == "Archer" or unit.kind == "Scout":
        draw_line(p + Vector2(12, -5), p + Vector2(22, -24), Color(0.78, 0.56, 0.3), 3.0)
    elif unit.kind == "Mage":
        draw_line(p + Vector2(14, -4), p + Vector2(23, -29), Color(0.72, 0.4, 1.0), 4.0)
        draw_circle(p + Vector2(23, -30), 4, Color(0.8, 0.65, 1.0))
    else:
        draw_line(p + Vector2(12, -5), p + Vector2(23, -20), Color(0.78, 0.82, 0.9), 4.0)
    draw_rect(Rect2(p.x - 18, p.y - 38, 36, 5), Color(0.12, 0.06, 0.06))
    draw_rect(Rect2(p.x - 18, p.y - 38, 36.0 * clampf(float(unit.hp) / float(unit.max_hp), 0.0, 1.0), 5), Color(0.25, 0.95, 0.38))
    draw_string(ThemeDB.fallback_font, p + Vector2(-23, 32), str(unit.kind), HORIZONTAL_ALIGNMENT_LEFT, 70, 11, Color.WHITE)
