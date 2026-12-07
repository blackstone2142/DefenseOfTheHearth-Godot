"""Build DefenseoftheHearthCards.json for Godot from the master sheet "DotH - Data Sheet".

Input:  an .xlsx export of the master sheet (tabs: Player Cards, Creature Cards, Hero Cards).
Output: DefenseoftheHearthCards.json, one entry per card, keyed by card ID.

Rules (decided Dec 2026):
- Export the PARTS, never the derived columns (Combined Effects, Card Info, style/icon columns).
- Effect text keeps its {Tag:Text} markup; Godot turns it into styled text later.
- "type" is the card's side (Supply, Breacher, Keep, Leader, Breach). "isToken" is its own field.
- The shared "Augment/AtkRange" column is split by card kind: augment cards -> "augment",
  everything else -> "attackRange".
- Blank cells become null. Number-like cells become ints; other text (like "X") stays text.

Usage: python3 build_cards.py MASTER.xlsx OUTPUT.json
"""
import json
import re
import sys

import openpyxl

# Which sets get exported. Match on the part of the card ID before the dash (HTL-001 -> "HTL").
INCLUDE_SETS = ["HTL"]


def clean_text(value):
    """Blank -> None. Otherwise a trimmed string."""
    if value is None:
        return None
    text = str(value).strip()
    return text if text else None


def clean_name(value):
    """Names sometimes contain line breaks for the printed layout ("Balista\n(Sniper)")."""
    text = clean_text(value)
    if text is None:
        return None
    return re.sub(r"\s+", " ", text)


def clean_number(value):
    """1.0 or "1" -> 1. "X" stays "X". Blank -> None."""
    if value is None:
        return None
    if isinstance(value, bool):
        return value
    if isinstance(value, (int, float)):
        return int(value) if float(value).is_integer() else value
    text = str(value).strip()
    if text == "":
        return None
    try:
        number = float(text)
        return int(number) if number.is_integer() else number
    except ValueError:
        return text


def clean_bool(value):
    if isinstance(value, bool):
        return value
    return str(value).strip().upper() == "TRUE"


def read_tab(workbook, name):
    rows = list(workbook[name].iter_rows(values_only=True))
    header = [str(h).strip() if h is not None else "" for h in rows[0]]
    result = []
    for row in rows[1:]:
        if not row or not row[0]:
            continue
        record = dict(zip(header, row))
        set_code = str(record["Card ID"]).split("-")[0]
        if set_code in INCLUDE_SETS:
            result.append(record)
    return result


def common_fields(row, type_column):
    return {
        "id": str(row["Card ID"]).strip(),
        "name": clean_name(row.get("Name")),
        "set": clean_text(row.get("Set")),
        "type": clean_text(row.get(type_column)),
        "superType": clean_text(row.get("SuperType")),
        "subType": clean_text(row.get("SubType")),
        "faction": clean_text(row.get("Faction Name")),
        "rarity": clean_text(row.get("Rarity")),
        "isToken": clean_bool(row.get("IsToken")),
        "doubleSided": clean_bool(row.get("Double-Sided", row.get("Double-sided"))),
    }


def keyword_list(row):
    words = [clean_text(row.get(f"Keyword {n}")) for n in (1, 2, 3)]
    return [w for w in words if w]


def build_player_card(row):
    card = common_fields(row, "CardType")
    shared = clean_number(row.get("Augment/AtkRange"))
    is_augment = card["subType"] == "Augment"
    card.update({
        "class": clean_text(row.get("Class")),
        "level": clean_number(row.get("Level")),
        "cost": clean_number(row.get("Cost")),
        "rounds": clean_number(row.get("Rounds")),
        "power": clean_number(row.get("Power")),
        "range": clean_number(row.get("Range")),
        "augment": shared if is_augment else None,
        "attackRange": None if is_augment else shared,
        "keywords": keyword_list(row),
        "effect": clean_text(row.get("Effect")),
    })
    return card


def build_creature_card(row):
    card = common_fields(row, "Card Type")
    card.update({
        "class": clean_text(row.get("Class")),
        "power": clean_number(row.get("Power")),
        "health": clean_number(row.get("Health")),
        "speed": clean_number(row.get("Speed")),
        "range": clean_number(row.get("Range")),
        "keywords": keyword_list(row),
        "effect": clean_text(row.get("Effect")),
    })
    return card


def build_hero_card(row):
    card = common_fields(row, "Card Type")
    abilities = []
    for number, letter in ((1, "A"), (2, "B"), (3, "C")):
        name = clean_text(row.get(f"Effect {number} Name"))
        effect = clean_text(row.get(f"Effect {number}"))
        if name is None and effect is None:
            continue
        abilities.append({
            "name": name,
            "cost": clean_number(row.get(f"Cost {letter}")),
            "effect": effect,
        })
    card.update({
        "level": clean_number(row.get("Level")),
        "abilities": abilities,
    })
    return card


def main(master_path, output_path):
    workbook = openpyxl.load_workbook(master_path, read_only=True, data_only=True)
    cards = {}
    for tab, builder in (("Player Cards", build_player_card),
                         ("Creature Cards", build_creature_card),
                         ("Hero Cards", build_hero_card)):
        rows = read_tab(workbook, tab)
        for row in rows:
            card = builder(row)
            if card["id"] in cards:
                raise ValueError(f"Duplicate card ID: {card['id']}")
            cards[card["id"]] = card
        print(f"{tab}: {len(rows)} cards")
    cards = dict(sorted(cards.items()))
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(cards, f, indent=2, ensure_ascii=False)
    print(f"Wrote {output_path} with {len(cards)} cards (sets: {', '.join(INCLUDE_SETS)})")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
