// Spindle - Starter Weapon
KinkyDungeonWeapons["DLSP_Spindle"] = {
    name: "DLSP_Spindle", damage: 1.5, chance: 1.5, staminacost: 1.5, type: "pierce", unarmed: false, rarity: 3, shop: true, sfx: "Miss",
    tags: ["sword"],
    crit: 2.0,
    events: [
        {type: "ChangeDamageVulnerable", trigger: "beforePlayerAttack", power: 2.5, damage: "pierce"},
    ],
}